import numpy as np

from vision_engine.evaluation import evaluate, evaluate_run, load_gt
from vision_engine.types import VisionError
from conftest import FRAMES, object_boxes


def _xywh(box):
    return np.array([box[0], box[1], box[2] - box[0], box[3] - box[1]])


def _gt_dict(frames):
    return {f: [(tid, _xywh(b)) for tid, b in object_boxes(f)] for f in frames}


def _dets(frames, score=0.9):
    return {f: [(b, score) for _, b in object_boxes(f)] for f in frames}


def test_perfect_tracking_scores_one():
    frames = range(FRAMES)
    res = evaluate(_gt_dict(frames), _dets(frames), _gt_dict(frames))
    assert res["tracking"]["idf1"] == 1.0
    assert res["tracking"]["id_switches"] == 0
    assert res["detection"]["precision"] == 1.0 and res["detection"]["recall"] == 1.0


def test_swapped_identities_are_counted_as_switches():
    frames = range(FRAMES)
    tracks = {}
    for f in frames:
        swapped = f >= FRAMES // 2
        tracks[f] = [((3 - tid) if swapped else tid, _xywh(b)) for tid, b in object_boxes(f)]
    res = evaluate(_gt_dict(frames), _dets(frames), tracks)
    assert res["tracking"]["id_switches"] >= 2
    assert res["tracking"]["idf1"] < 1.0


def test_missing_detections_lower_recall():
    frames = range(FRAMES)
    dets = {f: [(b, 0.9) for _, b in object_boxes(f)][:1] for f in frames}
    res = evaluate(_gt_dict(frames), dets, _gt_dict(frames))
    assert res["detection"]["recall"] == 0.5
    assert res["detection"]["precision"] == 1.0


def test_false_positives_lower_precision():
    frames = range(FRAMES)
    dets = {f: [(b, 0.9) for _, b in object_boxes(f)] + [(np.array([300.0, 0.0, 320.0, 20.0]), 0.9)] for f in frames}
    res = evaluate(_gt_dict(frames), dets, _gt_dict(frames))
    assert round(res["detection"]["precision"], 3) == round(2 / 3, 3)


def test_evaluate_run_from_files(tmp_path, gt_csv, oracle_detector, synthetic_video):
    from vision_engine.pipeline import RunConfig, run_tracking
    from vision_engine.tracker import ByteTrackStyleTracker

    run_tracking(synthetic_video, tmp_path / "run", oracle_detector, ByteTrackStyleTracker(), RunConfig(write_video=False))
    res = evaluate_run(tmp_path / "run", gt_csv)
    assert res["tracking"]["idf1"] > 0.99
    assert res["tracking"]["id_switches"] == 0


def test_load_gt_rejects_empty(tmp_path):
    p = tmp_path / "gt.csv"
    p.write_text("frame,id,x,y,w,h\n", encoding="utf-8")
    try:
        load_gt(p)
    except VisionError:
        return
    raise AssertionError("expected VisionError")
