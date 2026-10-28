import json

import pytest

from vision_engine.pipeline import RunConfig, run_tracking
from vision_engine.tracker import ByteTrackStyleTracker
from vision_engine.types import VisionError
from vision_engine.video_io import probe


def test_pipeline_writes_outputs_and_persistent_ids(tmp_path, synthetic_video, oracle_detector):
    summary = run_tracking(synthetic_video, tmp_path / "run", oracle_detector, ByteTrackStyleTracker(), RunConfig())
    run = tmp_path / "run"
    assert (run / "annotated.mp4").is_file()
    assert json.loads((run / "summary.json").read_text())["unique_track_ids"] == 2
    tracks = json.loads((run / "tracks.json").read_text())
    assert {t["track_id"] for t in tracks} == {1, 2}
    assert summary["clip"]["frames_processed"] == 60
    assert summary["detection_frames"] == 60
    assert probe(run / "annotated.mp4").frame_count == 60
    assert summary["timing"]["realtime_factor"] > 0


def test_stride_runs_detector_on_subset_of_frames(tmp_path, synthetic_video, oracle_detector):
    summary = run_tracking(synthetic_video, tmp_path / "run", oracle_detector, ByteTrackStyleTracker(), RunConfig(detect_stride=3, write_video=False))
    assert oracle_detector.calls == 20
    assert summary["detection_frames"] == 20
    assert summary["annotated_video"] is None
    assert not (tmp_path / "run" / "annotated.mp4").exists()


def test_clip_window_limits_frames(tmp_path, synthetic_video, oracle_detector):
    summary = run_tracking(synthetic_video, tmp_path / "run", oracle_detector, ByteTrackStyleTracker(), RunConfig(start_s=1.0, duration_s=0.8, write_video=False))
    assert summary["clip"]["frames_processed"] == 20
    tracks = json.loads((tmp_path / "run" / "tracks.json").read_text())
    assert min(t["frame"] for t in tracks) == 0 and max(t["frame"] for t in tracks) == 19


def test_invalid_stride_rejected(tmp_path, synthetic_video, oracle_detector):
    with pytest.raises(VisionError):
        run_tracking(synthetic_video, tmp_path, oracle_detector, ByteTrackStyleTracker(), RunConfig(detect_stride=0))


def test_empty_window_rejected(tmp_path, synthetic_video, oracle_detector):
    with pytest.raises(VisionError):
        run_tracking(synthetic_video, tmp_path, oracle_detector, ByteTrackStyleTracker(), RunConfig(start_s=10.0))
