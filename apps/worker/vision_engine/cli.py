import argparse
import json
import logging
import sys
from pathlib import Path

from vision_engine.detector import RTDETROnnxDetector
from vision_engine.evaluation import evaluate_run
from vision_engine.pipeline import RunConfig, run_tracking
from vision_engine.tracker import ByteTrackStyleTracker
from vision_engine.types import VisionError

DEFAULT_MODEL = Path(__file__).resolve().parents[1] / "models" / "rtdetr_r18vd.onnx"


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(prog="vision_engine", description="Tracking giocatori CPU-only per MatchCoach AI")
    sub = parser.add_subparsers(dest="cmd", required=True)

    t = sub.add_parser("track", help="Esegue detection, tracking e MP4 annotato su un clip")
    t.add_argument("--video", required=True)
    t.add_argument("--out", required=True)
    t.add_argument("--model", default=str(DEFAULT_MODEL))
    t.add_argument("--start-s", type=float, default=0.0)
    t.add_argument("--duration-s", type=float)
    t.add_argument("--stride", type=int, default=3, help="esegue la detection ogni N frame")
    t.add_argument("--min-score", type=float, default=0.1, help="soglia minima del detector")
    t.add_argument("--high-score", type=float, default=0.5, help="soglia per l'associazione primaria del tracker")
    t.add_argument("--max-age", type=int, default=30, help="passi di detection senza match prima di chiudere un track")
    t.add_argument("--threads", type=int, default=8, help="thread ONNX Runtime (8 è il valore più veloce misurato su i7-1255U)")
    t.add_argument("--roi", help="poligono in pixel del video sorgente, es. '[[x,y],[x,y],...]'; le detection con il piede fuori area vengono scartate")
    t.add_argument("--no-video", action="store_true")

    e = sub.add_parser("evaluate", help="Calcola precision/recall, ID switch e IDF1 contro un ground truth")
    e.add_argument("--run", required=True)
    e.add_argument("--gt", required=True, help="CSV con colonne frame,id,x,y,w,h (frame relativi al clip)")
    e.add_argument("--eval-score", type=float, default=0.5)
    return parser


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s")
    try:
        if args.cmd == "track":
            detector = RTDETROnnxDetector(args.model, min_score=args.min_score, intra_op_threads=args.threads)
            tracker = ByteTrackStyleTracker(high_thresh=args.high_score, max_age=args.max_age)
            roi = [tuple(p) for p in json.loads(args.roi)] if args.roi else None
            cfg = RunConfig(start_s=args.start_s, duration_s=args.duration_s, detect_stride=args.stride, write_video=not args.no_video, roi=roi)
            result = run_tracking(args.video, args.out, detector, tracker, cfg)
        else:
            result = evaluate_run(args.run, args.gt, score_thresh=args.eval_score)
    except VisionError as exc:
        logging.error("%s", exc)
        return 1
    print(json.dumps(result, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
