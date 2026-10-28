from dataclasses import dataclass

import numpy as np
from scipy.optimize import linear_sum_assignment

from vision_engine.types import Detection, TrackOutput


def xyxy_to_z(box: np.ndarray) -> np.ndarray:
    x1, y1, x2, y2 = box
    w, h = x2 - x1, y2 - y1
    return np.array([x1 + w / 2, y1 + h / 2, w * h, w / max(h, 1e-6)])


def z_to_xyxy(state: np.ndarray) -> np.ndarray:
    cx, cy, area, ratio = state[:4]
    w = np.sqrt(max(area * ratio, 0.0))
    h = area / max(w, 1e-6)
    return np.array([cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2])


def iou_matrix(a: np.ndarray, b: np.ndarray) -> np.ndarray:
    if len(a) == 0 or len(b) == 0:
        return np.zeros((len(a), len(b)))
    x1 = np.maximum(a[:, None, 0], b[None, :, 0])
    y1 = np.maximum(a[:, None, 1], b[None, :, 1])
    x2 = np.minimum(a[:, None, 2], b[None, :, 2])
    y2 = np.minimum(a[:, None, 3], b[None, :, 3])
    inter = np.clip(x2 - x1, 0, None) * np.clip(y2 - y1, 0, None)
    area_a = (a[:, 2] - a[:, 0]) * (a[:, 3] - a[:, 1])
    area_b = (b[:, 2] - b[:, 0]) * (b[:, 3] - b[:, 1])
    return inter / (area_a[:, None] + area_b[None, :] - inter + 1e-9)


class _ConstantVelocityKalman:
    def __init__(self, box: np.ndarray, frame_idx: int):
        self.x = np.zeros(7)
        self.x[:4] = xyxy_to_z(box)
        self.P = np.diag([10.0, 10.0, 10.0, 10.0, 1e4, 1e4, 1e4])
        self.frame_idx = frame_idx

    def predict(self, frame_idx: int) -> np.ndarray:
        dt = max(frame_idx - self.frame_idx, 1)
        F = np.eye(7)
        F[0, 4] = F[1, 5] = F[2, 6] = dt
        Q = np.diag([1.0, 1.0, 1e-2, 1e-2, 1e-2, 1e-2, 1e-4]) * dt
        self.x = F @ self.x
        self.P = F @ self.P @ F.T + Q
        self.frame_idx = frame_idx
        return z_to_xyxy(self.x)

    def update(self, box: np.ndarray, frame_idx: int) -> np.ndarray:
        H = np.eye(4, 7)
        R = np.diag([1.0, 1.0, 10.0, 10.0])
        y = xyxy_to_z(box) - H @ self.x
        S = H @ self.P @ H.T + R
        K = self.P @ H.T @ np.linalg.inv(S)
        self.x = self.x + K @ y
        self.P = (np.eye(7) - K @ H) @ self.P
        self.frame_idx = frame_idx
        return z_to_xyxy(self.x)


@dataclass
class _Track:
    track_id: int
    kf: _ConstantVelocityKalman
    box: np.ndarray
    score: float
    last_frame: int


def _associate(tracks: list[_Track], dets: list[Detection], thresh: float):
    if not tracks or not dets:
        return [], list(range(len(tracks))), list(range(len(dets)))
    iou = iou_matrix(np.array([t.box for t in tracks]), np.array([d.box for d in dets]))
    rows, cols = linear_sum_assignment(1.0 - iou)
    matches = [(r, c) for r, c in zip(rows, cols) if iou[r, c] >= thresh]
    matched_t = {r for r, _ in matches}
    matched_d = {c for _, c in matches}
    return matches, [i for i in range(len(tracks)) if i not in matched_t], [j for j in range(len(dets)) if j not in matched_d]


class ByteTrackStyleTracker:
    name = "bytetrack_style"

    def __init__(
        self,
        *,
        high_thresh: float = 0.5,
        low_thresh: float = 0.1,
        match_thresh: float = 0.3,
        low_match_thresh: float = 0.5,
        max_age: int = 30,
    ):
        self.high_thresh = high_thresh
        self.low_thresh = low_thresh
        self.match_thresh = match_thresh
        self.low_match_thresh = low_match_thresh
        self.max_age = max_age
        self._tracks: list[_Track] = []
        self._next_id = 1

    def update(self, detections: list[Detection], frame_idx: int) -> list[TrackOutput]:
        for t in self._tracks:
            t.box = t.kf.predict(frame_idx)
        high = [d for d in detections if d.score >= self.high_thresh]
        low = [d for d in detections if self.low_thresh <= d.score < self.high_thresh]

        matches, unmatched_tracks, unmatched_high = _associate(self._tracks, high, self.match_thresh)
        for ti, di in matches:
            self._refresh(self._tracks[ti], high[di], frame_idx)

        remaining = [self._tracks[i] for i in unmatched_tracks]
        low_matches, _, _ = _associate(remaining, low, self.low_match_thresh)
        for ti, di in low_matches:
            self._refresh(remaining[ti], low[di], frame_idx)

        for di in unmatched_high:
            self._spawn(high[di], frame_idx)

        self._tracks = [t for t in self._tracks if frame_idx - t.last_frame <= self.max_age]
        return [TrackOutput(t.track_id, t.box.copy(), t.score) for t in self._tracks if t.last_frame == frame_idx]

    def _refresh(self, track: _Track, det: Detection, frame_idx: int) -> None:
        track.box = track.kf.update(det.box, frame_idx)
        track.score = det.score
        track.last_frame = frame_idx

    def _spawn(self, det: Detection, frame_idx: int) -> None:
        self._tracks.append(_Track(self._next_id, _ConstantVelocityKalman(det.box, frame_idx), det.box.copy(), det.score, frame_idx))
        self._next_id += 1
