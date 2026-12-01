# MatchCoach-AI

Applicazione di analisi tattica per il futsal, con lavagna interattiva, sistema di registrazione/playback degli schemi, motore di analisi geometrica dei movimenti e cervello tattico AI (Google Gemini).

## Architettura

```
apps/
├── mobile/     # Flutter (mobile-first, Android/iOS/Web)
├── api/        # NestJS backend
└── worker/     # BullMQ worker per analisi asincrona

infra/          # Docker, K8s, CI/CD

documentazione funzionale/   # Documentazione per macrostep
```

## Stack tecnologico

- **Frontend**: Flutter + Riverpod + go_router
- **Backend**: NestJS (TypeScript) + Prisma ORM
- **Database**: PostgreSQL + pgvector
- **Storage**: MinIO (S3-compatible)
- **Queue**: Redis + BullMQ
- **AI**: Google Gemini (behind backend proxy)
- **Containerizzazione**: Docker + Docker Compose (dev) / K8s (prod)
- **CI/CD**: GitHub Actions + ArgoCD

## Configurazione backend

Copia `apps/api/.env.example` in `apps/api/.env`. Servono almeno `DATABASE_URL` e i segreti JWT. Per le risposte AI imposta `GEMINI_API_KEY`.

Il modello Gemini si cambia con `GEMINI_MODEL`. Se la variabile manca, il backend usa `gemini-3.8-flash` (Flash stabile, stesso endpoint `v1beta/...:generateContent`).

### Utente amministratore

Dalla cartella `apps/api`, dopo `npx prisma generate`, `node scripts/create-admin.js` crea un utente con ruolo `ADMIN`. Le credenziali arrivano solo dall'ambiente:

- `ADMIN_EMAIL`
- `ADMIN_PASSWORD`

Lo script si ferma con un messaggio esplicito se una delle due manca e non stampa la password.

## Contratti comuni

- `BoardState` — stato della lavagna (giocatori, posizioni normalizzate 0-1)
- `MovementRecording` — registrazione keyframe dei movimenti

## Pipeline principale

```
BoardState/MovementRecording
       ↓
Movement Analysis Engine (geometria deterministica)
       ↓
MovementAnalysisReport
       ↓
Gemini (cervello tattico)
       ↓
Tactical Interpretation / Scheme Insight
```
