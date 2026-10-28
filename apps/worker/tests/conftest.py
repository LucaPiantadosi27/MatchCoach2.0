import csv
from pathlib import Path

import cv2
import numpy as np
import pytest

from vision_engine.types import Detection

W, H, FPS, FRAMES = 320, 240, 25, 60
SIZE = (40, 80)


def object_boxes(frame: int) -> list[tuple[int, np.ndarray]]:
    """Due persone sintetiche che si incrociano in orizzontale senza sovrapporsi (id 1 e 2)."""
    xa = 10 + frame * 3.0
    xb = 250 - frame * 3.0
    return [
        (1, np.array([xa, 50.0, xa + SIZE[0], 50.0 + SIZE[1]])),
        (2, np.array([xb, 150.0, xb + SIZE[0], 150.0 + SIZE[1]])),
    ]


@pytest.fixture
def synthetic_video(tmp_path: Path) -> Path:
    path = tmp_path / "clip.mp4"
    writer = cv2.VideoWriter(str(path), cv2.VideoWriter_fourcc(*"mp4v"), FPS, (W, H))
    for f in range(FRAMES):
        frame = np.full((H, W, 3), 40, np.uint8)
        for _, box in object_boxes(f):
            x1, y1, x2, y2 = (int(v) for v in box)
            cv2.rectangle(frame, (x1, y1), (x2, y2), (200, 200, 200), -1)
        writer.write(frame)
    writer.release()
    return path


@pytest.fixture
def gt_csv(tmp_path: Path) -> Path:
    path = tmp_path / "gt.csv"
    with open(path, "w", newline="", encoding="utf-8") as fh:
        w = csv.writer(fh)
        w.writerow(["frame", "id", "x", "y", "w", "h"])
        for f in range(FRAMES):
            for tid, box in object_boxes(f):
                w.writerow([f, tid, box[0], box[1], box[2] - box[0], box[3] - box[1]])
    return path


class OracleDetector:
    """Detector deterministico che restituisce le posizioni vere (nessun modello)."""

    name = "oracle"

    def __init__(self):
        self.calls = 0

    def detect(self, frame_bgr: np.ndarray) -> list[Detection]:
        f = self.calls
        self.calls += 1
        return [Detection(box=box, score=0.9) for _, box in object_boxes(f)]


@pytest.fixture
def oracle_detector() -> OracleDetector:
    return OracleDetector()
