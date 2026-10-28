from dataclasses import dataclass
from pathlib import Path
from typing import Iterator

import cv2
import numpy as np

from vision_engine.types import TrackOutput, VisionError

PALETTE = [(46, 163, 106), (232, 163, 61), (229, 72, 77), (255, 255, 255), (80, 180, 255), (200, 120, 255)]


@dataclass(frozen=True)
class VideoInfo:
    width: int
    height: int
    fps: float
    frame_count: int


def probe(path: str | Path) -> VideoInfo:
    cap = cv2.VideoCapture(str(path))
    try:
        if not cap.isOpened():
            raise VisionError(f"Impossibile aprire il video: {path}")
        info = VideoInfo(
            width=int(cap.get(cv2.CAP_PROP_FRAME_WIDTH)),
            height=int(cap.get(cv2.CAP_PROP_FRAME_HEIGHT)),
            fps=float(cap.get(cv2.CAP_PROP_FPS)),
            frame_count=int(cap.get(cv2.CAP_PROP_FRAME_COUNT)),
        )
    finally:
        cap.release()
    if info.fps <= 0 or info.width <= 0 or info.height <= 0:
        raise VisionError(f"Metadati video non validi: {path}")
    return info


def frame_range(info: VideoInfo, start_s: float, duration_s: float | None) -> tuple[int, int]:
    start = int(round(start_s * info.fps))
    end = info.frame_count if duration_s is None else start + int(round(duration_s * info.fps))
    if info.frame_count:
        end = min(end, info.frame_count)
    return start, end


def iter_frames(path: str | Path, start_s: float = 0.0, duration_s: float | None = None) -> Iterator[tuple[int, np.ndarray]]:
    info = probe(path)
    start, end = frame_range(info, start_s, duration_s)
    cap = cv2.VideoCapture(str(path))
    try:
        if start:
            cap.set(cv2.CAP_PROP_POS_FRAMES, start)
        idx = start
        while idx < end:
            ok, frame = cap.read()
            if not ok:
                break
            yield idx, frame
            idx += 1
    finally:
        cap.release()


class AnnotatedVideoWriter:
    def __init__(self, path: str | Path, info: VideoInfo):
        Path(path).parent.mkdir(parents=True, exist_ok=True)
        self._writer = cv2.VideoWriter(str(path), cv2.VideoWriter_fourcc(*"mp4v"), info.fps, (info.width, info.height))
        if not self._writer.isOpened():
            raise VisionError(f"Impossibile creare il video di output: {path}")

    def write(self, frame: np.ndarray) -> None:
        self._writer.write(frame)

    def close(self) -> None:
        self._writer.release()

    def __enter__(self):
        return self

    def __exit__(self, *exc):
        self.close()


def draw_tracks(frame: np.ndarray, tracks: list[TrackOutput]) -> np.ndarray:
    out = frame.copy()
    for t in tracks:
        x1, y1, x2, y2 = (int(round(v)) for v in t.box)
        color = PALETTE[t.track_id % len(PALETTE)]
        cv2.rectangle(out, (x1, y1), (x2, y2), color, 2)
        cv2.putText(out, f"ID {t.track_id}", (x1, max(y1 - 6, 12)), cv2.FONT_HERSHEY_SIMPLEX, 0.5, color, 2, cv2.LINE_AA)
    return out
