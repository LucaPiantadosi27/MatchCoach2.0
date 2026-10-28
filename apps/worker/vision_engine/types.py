from dataclasses import dataclass

import numpy as np


class VisionError(RuntimeError):
    pass


@dataclass(frozen=True)
class Detection:
    box: np.ndarray
    score: float


@dataclass(frozen=True)
class TrackOutput:
    track_id: int
    box: np.ndarray
    score: float
