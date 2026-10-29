import json
import logging
import time
from dataclasses import dataclass
from pathlib import Path

import cv2
import numpy as np

from vision_engine.detector import Detector
from vision_engine.tracker import ByteTrackStyleTracker
from vision_engine.types import TrackOutput, VisionError
from vision_engine.video_io import AnnotatedVideoWriter, draw_tracks, frame_range, iter_frames, probe

log = logging.getLogger(__name__)


@dataclass(frozen=True)
class RunConfig:
    start_s: float = 0.0
    duration_s: float | None = None
    detect_stride: int = 1
    write_video: bool = True
    roi: list[tuple[float, float]] | None = None


def _box(box) -> list[float]:
    return [round(float(v), 2) for v in box]


def _in_roi(det, roi: np.ndarray) -> bool:
    x1, _, x2, y2 = det.box
    return cv2.pointPolygonTest(roi, ((x1 + x2) / 2, y2), False) >= 0


def run_tracking(video_path: str | Path, out_dir: str | Path, detector: Detector, tracker: ByteTrackStyleTracker, cfg: RunConfig) -> dict:
    if cfg.detect_stride < 1:
        raise VisionError("detect_stride deve essere >= 1")
    out = Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)
    info = probe(video_path)
    start, end = frame_range(info, cfg.start_s, cfg.duration_s)
    if end <= start:
        raise VisionError("Intervallo di elaborazione vuoto")

    roi = np.array(cfg.roi, dtype=np.float32) if cfg.roi else None
    detections_log, tracks_log = [], []
    current: list[TrackOutput] = []
    frames_processed = detection_frames = 0
    detection_time = 0.0
    writer = AnnotatedVideoWriter(out / "annotated.mp4", info) if cfg.write_video else None
    wall_start = time.perf_counter()
    try:
        for idx, frame in iter_frames(video_path, cfg.start_s, cfg.duration_s):
            rel = idx - start
            ts = round(idx * 1000.0 / info.fps, 1)
            if rel % cfg.detect_stride == 0:
                t0 = time.perf_counter()
                dets = detector.detect(frame)
                detection_time += time.perf_counter() - t0
                if roi is not None:
                    dets = [d for d in dets if _in_roi(d, roi)]
                current = tracker.update(dets, rel)
                detection_frames += 1
                detections_log.append({"frame": rel, "timestamp_ms": ts, "detections": [{"box": _box(d.box), "score": round(d.score, 4)} for d in dets]})
                tracks_log.extend({"frame": rel, "timestamp_ms": ts, "track_id": t.track_id, "box": _box(t.box), "score": round(t.score, 4)} for t in current)
                if detection_frames % 100 == 0:
                    log.info("elaborati %d frame (rel. %d/%d)", detection_frames, rel, end - start)
            if writer:
                writer.write(draw_tracks(frame, current))
            frames_processed += 1
    finally:
        if writer:
            writer.close()
    wall = time.perf_counter() - wall_start

    if frames_processed == 0:
        raise VisionError("Nessun frame letto dal video")
    unique_ids = {r["track_id"] for r in tracks_log}
    summary = {
        "video": str(video_path),
        "model": detector.name,
        "tracker": tracker.name,
        "clip": {"start_s": cfg.start_s, "duration_s": round(frames_processed / info.fps, 3), "frames_processed": frames_processed, "fps": round(info.fps, 3), "width": info.width, "height": info.height},
        "detect_stride": cfg.detect_stride,
        "detection_frames": detection_frames,
        "detections_total": sum(len(d["detections"]) for d in detections_log),
        "unique_track_ids": len(unique_ids),
        "timing": {
            "wall_s": round(wall, 2),
            "detection_s": round(detection_time, 2),
            "avg_detection_ms": round(1000 * detection_time / max(detection_frames, 1), 2),
            "realtime_factor": round((frames_processed / info.fps) / wall, 3) if wall > 0 else None,
        },
        "annotated_video": str(out / "annotated.mp4") if writer else None,
    }
    (out / "detections.json").write_text(json.dumps(detections_log), encoding="utf-8")
    (out / "tracks.json").write_text(json.dumps(tracks_log), encoding="utf-8")
    (out / "summary.json").write_text(json.dumps(summary, indent=2, ensure_ascii=False), encoding="utf-8")
    log.info("completato: %d track unici, realtime factor %s", len(unique_ids), summary["timing"]["realtime_factor"])
    return summary
