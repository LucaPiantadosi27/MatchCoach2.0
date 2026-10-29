# Vision Engine (worker)

Worker Python CPU-only per il tracking dei giocatori di futsal (Fase 1: detection, tracking con ID persistenti, MP4 annotato, valutazione).

Non è ancora collegato a NestJS/BullMQ: l'integrazione con la coda `video-analysis` è la fase successiva e richiede modifiche a Prisma e al backend, da approvare separatamente.

## Setup

```bash
cd apps/worker
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt
```

Modello (MIT/Apache-2.0 verificate, vedi sotto) da scaricare una sola volta in `models/`:

```bash
curl -L -o models/rtdetr_r18vd.onnx https://huggingface.co/onnx-community/rtdetr_r18vd/resolve/main/onnx/model.onnx
```

SHA-256 atteso: `11843b02455cc24009aed24d4c40db721b1093be5ccd6bbe7b9c441abb1d0558`

## Uso

Tracking su un clip (default: 1 detection ogni 3 frame, 8 thread CPU):

```bash
python -m vision_engine track --video /percorso/clip.mp4 --out runs/partita_01 --start-s 60 --duration-s 120
```

Output in `runs/partita_01/`: `annotated.mp4`, `detections.json`, `tracks.json`, `summary.json` (tempi e statistiche).

Con `--roi` si limita la detection a un poligono in pixel del video sorgente (la detection viene scartata se il punto dei piedi è fuori area). Serve a escludere pubblico e panchina:

```bash
--roi '[[532,195],[1200,192],[1440,322],[1680,480],[1860,585],[1500,810],[960,937],[630,997],[585,900],[495,450]]'
```

Questo poligono è stato stimato a mano per la ripresa `Gh04.mp4` (1920×1080, camera fissa). Va ricalcolato per ogni video.

Valutazione contro un ground truth annotato (CSV con colonne `frame,id,x,y,w,h`; `frame` relativo all'inizio del clip, `x,y,w,h` in pixel, come nel tracking):

```bash
python -m vision_engine evaluate --run runs/partita_01 --gt gt_partita_01.csv
```

Restituisce precision/recall di detection, IDF1, MOTA, ID switch e falsi positivi.

## Test

```bash
python -m pytest -q
VISION_TEST_IMAGE=/percorso/immagine_con_persone.jpg python -m pytest -q tests/test_detector.py
```

## Struttura

- `vision_engine/detector.py`: interfaccia `Detector` e implementazione RT-DETR ONNX.
- `vision_engine/tracker.py`: tracker in stile ByteTrack (associazione in due stadi, Kalman a velocità costante).
- `vision_engine/video_io.py`: lettura in streaming, scrittura MP4 annotato.
- `vision_engine/pipeline.py`: orchestrazione e output JSON.
- `vision_engine/evaluation.py`: metriche (motmetrics per IDF1/ID switch).
- `vision_engine/cli.py`: comandi `track` ed `evaluate`.

Detector e tracker sono sostituibili: basta implementare `detect(frame)` o `update(detections, frame_idx)` con lo stesso tipo di ritorno.

## Note su licenze

- RT-DETR (codice): Apache-2.0. Pesi `PekingU/rtdetr_r18vd`: Apache-2.0. Conversione ONNX `onnx-community/rtdetr_r18vd`: licenza non dichiarata nel model card, da verificare.
- I pesi sono addestrati su COCO. Le annotazioni COCO sono CC BY 4.0 e le immagini hanno licenze miste: per la distribuzione commerciale va fatta una verifica legale.
- Il tracker è un'implementazione propria ispirata a ByteTrack (MIT), non codice copiato.
- Dipendenze: OpenCV (Apache-2.0), ONNX Runtime (MIT), SciPy (BSD), motmetrics (MIT), pandas (BSD).

## Limiti noti

- Solo camera fissa, nessuna calibrazione del campo (Fase 2).
- Il video annotato usa il codec `mp4v`; per la riproduzione nel browser serve un transcode H.264 con FFmpeg (`sudo apt install ffmpeg`, non ancora installato sulla macchina).
- Su CPU l'inferenza costa circa 300–500 ms per frame a 640 px. La risoluzione 480 px non è supportata dal modello esportato e la quantizzazione int8 non è supportata da ONNX Runtime per questo grafo.
