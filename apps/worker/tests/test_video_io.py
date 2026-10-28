import numpy as np
import pytest

from vision_engine.types import TrackOutput, VisionError
from vision_engine.video_io import AnnotatedVideoWriter, draw_tracks, frame_range, iter_frames, probe


def test_probe_reads_metadata(synthetic_video):
    info = probe(synthetic_video)
    assert (info.width, info.height) == (320, 240)
    assert round(info.fps) == 25
    assert info.frame_count == 60


def test_probe_missing_file(tmp_path):
    with pytest.raises(VisionError):
        probe(tmp_path / "missing.mp4")


def test_iter_frames_full_and_range(synthetic_video):
    all_idx = [i for i, _ in iter_frames(synthetic_video)]
    assert all_idx == list(range(60))
    clip = [i for i, _ in iter_frames(synthetic_video, start_s=1.0, duration_s=0.4)]
    assert clip == list(range(25, 35))


def test_frame_range_clamps_to_video_length(synthetic_video):
    info = probe(synthetic_video)
    assert frame_range(info, 0, 100) == (0, 60)


def test_writer_and_draw_tracks(tmp_path, synthetic_video):
    info = probe(synthetic_video)
    frame = np.zeros((240, 320, 3), np.uint8)
    drawn = draw_tracks(frame, [TrackOutput(3, np.array([10.0, 10.0, 60.0, 90.0]), 0.9)])
    assert drawn.sum() > 0 and frame.sum() == 0
    out = tmp_path / "out.mp4"
    n = 0
    with AnnotatedVideoWriter(out, info) as w:
        for _, f in iter_frames(synthetic_video, duration_s=0.5):
            w.write(draw_tracks(f, []))
            n += 1
    assert probe(out).frame_count == n == 12
