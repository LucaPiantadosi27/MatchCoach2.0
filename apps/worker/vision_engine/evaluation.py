import csv
import json
from pathlib import Path

import motmetrics as mm
import numpy as np
from scipy.optimize import linear_sum_assignment

from vision_engine.tracker import iou_matrix
from vision_engine.types import VisionError

GT_IOU = 0.5


def load_gt(csv_path: str | Path) -> dict[int, list[tuple[int, np.ndarray]]]:
    gt: dict[int, list[tuple[int, np.ndarray]]] = {}
    with open(csv_path, newline="", encoding="utf-8") as fh:
        for row in csv.DictReader(fh):
            box = np.array([float(row["x"]), float(row["y"]), float(row["w"]), float(row["h"])])
            gt.setdefault(int(row["frame"]), []).append((int(row["id"]), box))
    if not gt:
        raise VisionError(f"Ground truth vuota: {csv_path}")
    return gt


def load_run(run_dir: str | Path, score_thresh: float):
    run = Path(run_dir)
    dets_raw = json.loads((run / "detections.json").read_text(encoding="utf-8"))
    tracks_raw = json.loads((run / "tracks.json").read_text(encoding="utf-8"))
    detections = {f["frame"]: [(np.array(d["box"]), d["score"]) for d in f["detections"] if d["score"] >= score_thresh] for f in dets_raw}
    tracks: dict[int, list[tuple[int, np.ndarray]]] = {f["frame"]: [] for f in dets_raw}
    for t in tracks_raw:
        tracks.setdefault(t["frame"], []).append((t["track_id"], xyxy_to_xywh(np.array(t["box"]))))
    return detections, tracks


def xyxy_to_xywh(box: np.ndarray) -> np.ndarray:
    return np.array([box[0], box[1], box[2] - box[0], box[3] - box[1]])


def _xywh_to_xyxy(boxes: np.ndarray) -> np.ndarray:
    return np.stack([boxes[:, 0], boxes[:, 1], boxes[:, 0] + boxes[:, 2], boxes[:, 1] + boxes[:, 3]], axis=1) if len(boxes) else np.zeros((0, 4))


def evaluate(gt, detections, tracks) -> dict:
    frames = sorted(detections)
    tp = fp = fn = 0
    acc = mm.MOTAccumulator(auto_id=True)
    for f in frames:
        gt_items = gt.get(f, [])
        gt_ids = [i for i, _ in gt_items]
        gt_boxes = np.array([b for _, b in gt_items]).reshape(-1, 4)
        det_boxes = np.array([b for b, _ in detections[f]]).reshape(-1, 4)
        iou = iou_matrix(_xywh_to_xyxy(gt_boxes), det_boxes) if len(gt_boxes) and len(det_boxes) else np.zeros((len(gt_boxes), len(det_boxes)))
        matched = _count_matches(iou)
        tp += matched
        fp += len(det_boxes) - matched
        fn += len(gt_boxes) - matched

        trk = tracks.get(f, [])
        pred_ids = [i for i, _ in trk]
        pred_boxes = np.array([b for _, b in trk]).reshape(-1, 4)
        dist = mm.distances.iou_matrix(gt_boxes, pred_boxes, max_iou=1.0 - GT_IOU) if len(gt_boxes) and len(pred_boxes) else np.full((len(gt_boxes), len(pred_boxes)), np.nan)
        acc.update(gt_ids, pred_ids, dist)

    metrics = mm.metrics.create().compute(acc, metrics=["idf1", "mota", "num_switches", "num_false_positives", "num_misses", "num_objects", "num_unique_objects"], name="run")
    row = metrics.iloc[0].to_dict()
    return {
        "frames_evaluated": len(frames),
        "detection": {
            "precision": round(tp / max(tp + fp, 1), 4),
            "recall": round(tp / max(tp + fn, 1), 4),
            "tp": tp, "fp": fp, "fn": fn,
        },
        "tracking": {
            "idf1": round(float(row["idf1"]), 4),
            "mota": round(float(row["mota"]), 4),
            "id_switches": int(row["num_switches"]),
            "gt_objects": int(row["num_objects"]),
            "gt_unique_ids": int(row["num_unique_objects"]),
            "false_positives": int(row["num_false_positives"]),
            "misses": int(row["num_misses"]),
        },
    }


def _count_matches(iou: np.ndarray) -> int:
    if iou.size == 0:
        return 0
    rows, cols = linear_sum_assignment(-iou)
    return int(sum(iou[r, c] >= GT_IOU for r, c in zip(rows, cols)))


def evaluate_run(run_dir: str | Path, gt_csv: str | Path, score_thresh: float = 0.5) -> dict:
    gt = load_gt(gt_csv)
    detections, tracks = load_run(run_dir, score_thresh)
    return evaluate(gt, detections, tracks)
