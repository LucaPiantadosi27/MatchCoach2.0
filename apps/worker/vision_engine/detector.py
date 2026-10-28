from pathlib import Path
from typing import Protocol

import cv2
import numpy as np
import onnxruntime as ort

from vision_engine.types import Detection, VisionError


class Detector(Protocol):
    name: str

    def detect(self, frame_bgr: np.ndarray) -> list[Detection]: ...


class RTDETROnnxDetector:
    def __init__(
        self,
        model_path: str | Path,
        *,
        person_class: int = 0,
        min_score: float = 0.1,
        input_size: int = 640,
        intra_op_threads: int | None = None,
    ):
        path = Path(model_path)
        if not path.is_file():
            raise VisionError(f"Modello ONNX non trovato: {path}")
        opts = ort.SessionOptions()
        if intra_op_threads:
            opts.intra_op_num_threads = intra_op_threads
        self.session = ort.InferenceSession(str(path), sess_options=opts, providers=["CPUExecutionProvider"])
        self.input_name = self.session.get_inputs()[0].name
        self.name = path.stem
        self.person_class = person_class
        self.min_score = min_score
        self.input_size = input_size

    def preprocess(self, frame_bgr: np.ndarray) -> np.ndarray:
        size = self.input_size
        rgb = cv2.cvtColor(cv2.resize(frame_bgr, (size, size), interpolation=cv2.INTER_LINEAR), cv2.COLOR_BGR2RGB)
        return (rgb.astype(np.float32) / 255.0).transpose(2, 0, 1)[None]

    def detect(self, frame_bgr: np.ndarray) -> list[Detection]:
        height, width = frame_bgr.shape[:2]
        outputs = dict(zip((o.name for o in self.session.get_outputs()), self.session.run(None, {self.input_name: self.preprocess(frame_bgr)})))
        return self.postprocess(outputs["logits"][0], outputs["pred_boxes"][0], width, height)

    def postprocess(self, logits: np.ndarray, boxes_cxcywh: np.ndarray, width: int, height: int) -> list[Detection]:
        scores = 1.0 / (1.0 + np.exp(-logits[:, self.person_class]))
        keep = np.flatnonzero(scores >= self.min_score)
        cx, cy, bw, bh = boxes_cxcywh[keep].T
        x1 = np.clip((cx - bw / 2) * width, 0, width)
        y1 = np.clip((cy - bh / 2) * height, 0, height)
        x2 = np.clip((cx + bw / 2) * width, 0, width)
        y2 = np.clip((cy + bh / 2) * height, 0, height)
        return [
            Detection(box=np.array([x1[i], y1[i], x2[i], y2[i]], dtype=np.float64), score=float(scores[k]))
            for i, k in enumerate(keep)
            if x2[i] > x1[i] and y2[i] > y1[i]
        ]
