import json

import numpy as np

from vision_engine.pipeline import RunConfig, _in_roi, run_tracking
from vision_engine.tracker import ByteTrackStyleTracker
from vision_engine.types import Detection

ROI = np.array([[0, 0], [100, 0], [100, 100], [0, 100]], dtype=np.float32)


def test_in_roi_uses_foot_point():
    inside = Detection(box=np.array([10.0, 10.0, 30.0, 90.0]), score=0.9)
    straddling = Detection(box=np.array([10.0, 60.0, 30.0, 140.0]), score=0.9)
    assert _in_roi(inside, ROI)
    assert not _in_roi(straddling, ROI)


def test_pipeline_drops_detections_outside_roi(tmp_path, synthetic_video, oracle_detector):
    roi = [(0, 0), (100, 0), (100, 240), (0, 240)]
    run_tracking(synthetic_video, tmp_path / "run", oracle_detector, ByteTrackStyleTracker(), RunConfig(roi=roi, write_video=False))
    dets = json.loads((tmp_path / "run" / "detections.json").read_text())
    for f in dets:
        for d in f["detections"]:
            assert (d["box"][0] + d["box"][2]) / 2 <= 100
