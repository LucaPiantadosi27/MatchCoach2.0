import numpy as np

from vision_engine.tracker import ByteTrackStyleTracker, iou_matrix
from vision_engine.types import Detection


def det(x1, y1, x2, y2, score=0.9):
    return Detection(box=np.array([x1, y1, x2, y2], dtype=float), score=score)


def test_iou_matrix_basic():
    a = np.array([[0, 0, 10, 10.0]])
    b = np.array([[0, 0, 10, 10.0], [5, 0, 15, 10.0], [20, 20, 30, 30.0]])
    iou = iou_matrix(a, b)
    assert np.isclose(iou[0, 0], 1.0)
    assert np.isclose(iou[0, 1], 50 / 150)
    assert iou[0, 2] == 0


def test_iou_matrix_empty():
    assert iou_matrix(np.zeros((0, 4)), np.zeros((2, 4))).shape == (0, 2)


def test_id_persists_for_moving_object():
    tracker = ByteTrackStyleTracker()
    ids = set()
    for f in range(30):
        out = tracker.update([det(10 + f * 3, 50, 50 + f * 3, 130)], f)
        assert len(out) == 1
        ids.add(out[0].track_id)
    assert ids == {1}


def test_two_objects_keep_distinct_ids():
    tracker = ByteTrackStyleTracker()
    seen = {}
    for f in range(20):
        outs = tracker.update([det(10 + f * 2, 0, 50 + f * 2, 80), det(200, 100, 240, 180)], f)
        for o in outs:
            seen.setdefault(o.track_id, []).append(o.box[0])
    assert len(seen) == 2
    assert all(len(v) == 20 for v in seen.values())


def test_low_score_detection_keeps_track_alive():
    tracker = ByteTrackStyleTracker(high_thresh=0.5, low_thresh=0.1)
    tracker.update([det(10, 10, 50, 90, 0.9)], 0)
    out = tracker.update([det(12, 10, 52, 90, 0.3)], 1)
    assert [o.track_id for o in out] == [1]


def test_low_score_detection_does_not_spawn_new_track():
    tracker = ByteTrackStyleTracker(high_thresh=0.5, low_thresh=0.1)
    out = tracker.update([det(10, 10, 50, 90, 0.3)], 0)
    assert out == []


def test_id_survives_short_occlusion():
    tracker = ByteTrackStyleTracker(max_age=10)
    tracker.update([det(10, 10, 50, 90)], 0)
    for f in range(1, 6):
        assert tracker.update([], f) == []
    out = tracker.update([det(10 + 5 * 2, 10, 50 + 5 * 2, 90)], 6)
    assert [o.track_id for o in out] == [1]


def test_track_closed_after_max_age_gets_new_id():
    tracker = ByteTrackStyleTracker(max_age=3)
    tracker.update([det(10, 10, 50, 90)], 0)
    for f in range(1, 6):
        tracker.update([], f)
    out = tracker.update([det(10, 10, 50, 90)], 6)
    assert [o.track_id for o in out] == [2]


def test_output_contains_only_objects_seen_in_current_frame():
    tracker = ByteTrackStyleTracker(max_age=5)
    tracker.update([det(10, 10, 50, 90)], 0)
    assert tracker.update([], 1) == []
