import os
from pathlib import Path

import cv2
import numpy as np
import pytest

from vision_engine.detector import RTDETROnnxDetector
from vision_engine.types import VisionError

MODEL = Path(__file__).resolve().parents[1] / "models" / "rtdetr_r18vd.onnx"


def _detector_stub() -> RTDETROnnxDetector:
    det = RTDETROnnxDetector.__new__(RTDETROnnxDetector)
    det.person_class = 0
    det.min_score = 0.1
    det.input_size = 640
    det.name = "stub"
    return det


def test_postprocess_scales_normalized_boxes_and_filters_by_score():
    det = _detector_stub()
    logits = np.full((4, 80), -10.0)
    logits[0, 0] = 10.0
    logits[1, 0] = -10.0
    logits[2, 0] = 0.0
    logits[3, 5] = 10.0
    boxes = np.array([[0.5, 0.5, 0.25, 0.5], [0.1, 0.1, 0.1, 0.1], [0.25, 0.25, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]])
    out = det.postprocess(logits, boxes, width=200, height=100)
    assert len(out) == 2
    assert np.allclose(out[0].box, [75, 25, 125, 75])
    assert out[0].score > 0.99
    assert np.allclose(out[1].box, [0, 0, 100, 50])
    assert np.isclose(out[1].score, 0.5)


def test_postprocess_clips_to_frame():
    det = _detector_stub()
    logits = np.full((1, 80), 5.0)
    out = det.postprocess(logits, np.array([[0.0, 0.0, 0.5, 0.5]]), width=100, height=100)
    assert np.allclose(out[0].box, [0, 0, 25, 25])


def test_preprocess_shape_and_range():
    det = _detector_stub()
    frame = np.full((120, 200, 3), 255, np.uint8)
    x = det.preprocess(frame)
    assert x.shape == (1, 3, 640, 640)
    assert x.dtype == np.float32
    assert np.isclose(x.max(), 1.0)


def test_missing_model_raises_vision_error(tmp_path):
    with pytest.raises(VisionError):
        RTDETROnnxDetector(tmp_path / "nope.onnx")


@pytest.mark.skipif(not MODEL.is_file(), reason="modello ONNX non scaricato")
def test_real_model_runs_on_blank_frame():
    det = RTDETROnnxDetector(MODEL)
    out = det.detect(np.zeros((240, 320, 3), np.uint8))
    assert isinstance(out, list)


@pytest.mark.skipif(not (MODEL.is_file() and os.environ.get("VISION_TEST_IMAGE")), reason="serve modello e VISION_TEST_IMAGE")
def test_real_model_detects_people_in_image():
    frame = cv2.imread(os.environ["VISION_TEST_IMAGE"])
    assert frame is not None
    persons = [d for d in RTDETROnnxDetector(MODEL).detect(frame) if d.score >= 0.5]
    assert len(persons) >= 1
