# ai-native-starter

A template repo for the AI-native team. Every new project starts here so AI
coding agents have the same evidence (logs, traces, DB state, deploy info) on
day one — without a human pasting things into chat.

> **Philosophy:** *AI 코딩을 잘하려면 AI에게 "코드"만 주면 안 됩니다.
> 로그·트레이스·DB상태·배포상태·테스트결과를 같은 규격으로 읽을 수 있는
> 개발 운영체제를 만들어야 합니다.*
>
> *To make AI coding work, the AI needs more than the code. It needs logs,
> traces, DB state, deploy state, and test results in a consistent schema.
> This template is that operating system.*

---

## What's in the box

| Layer | Tool | Why |
|-------|------|-----|
| Local orchestration | **Docker Compose** | One command to bring up the whole stack |
| App | **Node 22 + pnpm + Fastify + TypeScript** | Sample server with structured logging wired up |
| Database | **Postgres 16** (or **Neon Local** via profile) | Real DB, with `pg_stat_statements` and an `ai_readonly` role |
| Cache / Queue | **Redis 7** | Standard cache + queue runtime |
| Logs + Traces UI | **Seq** | Searchable, structured timeline. AI debug queries land here |
| Telemetry pipeline | **OpenTelemetry Collector** | One ingestion point, swap exporters later (Tempo, ClickHouse, Grafana) without changing app code |
| Optional | **Mailpit**, **MinIO**, **Adminer** | Enable via Compose profiles when you need them |
| AI contract | `.ai/debug-contract.yml` + `.ai/runbook.md` + `CLAUDE.md` | The agent reads these before doing anything |

---

## Quickstart

```bash
# 1. Use this template (or git clone if you forked)
gh repo create my-new-project --template LunarECL/ai-native-starter --private
cd my-new-project

# 2. Configure env
cp .env.example .env.local

# 3. Bring up the stack
./scripts/dev.sh
# or:  docker compose -f compose.yml -f compose.local.yml up --watch

# 4. Open the UIs
#    App:  http://localhost:3000
#    Seq:  http://localhost:5341  (login with SEQ_ADMIN_PASSWORD)
```

When you save a TypeScript file, Compose Watch syncs it into the container
and `tsx --watch` restarts the server. Logs and traces appear in Seq within
a second or two.

---

## How AI debugging works here

```
Developer                            AI agent
   │ "verification is failing"           │
   │                                     ▼
   │                              reads .ai/runbook.md
   │                                     │
   │                                     ▼
   │                  searches Seq:  event = 'verification.failed'
   │                                     │
   │                                     ▼
   │                  pulls every log line for that trace_id
   │                                     │
   │                                     ▼
   │                  SELECTs the affected user/guild via DATABASE_URL_READONLY
   │                                     │
   │                                     ▼
   │                  proposes a minimal fix + regression test
   ▼                                     │
opens PR ◀───────────────────────────────┘
```

The agent never asks the user to paste logs. It reads them itself via Seq
and the read-only DB role.

---

## Logging contract

Every log line carries these fields automatically (via `src/lib/logger.ts`):

| Field | Source |
|-------|--------|
| `service` | `SERVICE_NAME` env var |
| `env` | `APP_ENV` env var (`local` / `test` / `prod`) |
| `git_sha` | `GIT_SHA` env var (set by CI) |
| `trace_id`, `span_id` | OpenTelemetry active span |
| `level`, `time` | pino |

You add `event` (a stable, dotted identifier) and any domain fields:

```ts
import { logEvent } from './lib/logger.js';

logEvent('error', {
  event: 'verification.failed',
  request_id: req.id,
  user_id_hash: hash(userId),
  duration_ms: Date.now() - started,
  error_name: err.name,
  error_message: err.message,
});
```

Free-form log messages are useless for AI cross-service queries. **Use
stable `event` names.**

---

## Database access

Two roles, two URLs:

| URL | Role | Purpose |
|-----|------|---------|
| `DATABASE_URL` | `app` | App reads & writes |
| `DATABASE_URL_READONLY` | `ai_readonly` | AI debug sessions only — `SELECT` only, 5s statement timeout, default-read-only transactions |

The `ai_readonly` role is created by `scripts/db-init/02-ai-readonly.sql` on
first DB boot. Restrict sensitive columns via column-level grants or views in
your migrations.

---

## Compose profiles

```bash
# Default core stack (app, db, redis, seq, otel-collector)
docker compose up -d

# Add a mail catcher
docker compose --profile mail up -d

# Add object storage (MinIO)
docker compose --profile storage up -d

# Add a DB browser (Adminer)
docker compose --profile debug up -d

# Replace local Postgres with a Neon cloud branch
docker compose --profile neon up -d
```

---

## Going to test / prod

This template is the **local-dev contract**. For test and prod:

- Build the `prod` Dockerfile target and ship the resulting image.
- Point the OTel Collector at your prod Seq (or Tempo, or ClickHouse — same
  app code).
- Set `APP_ENV=test` or `APP_ENV=prod`, set `GIT_SHA` in CI, and set
  `OTEL_RESOURCE_ATTRIBUTES` so logs are tagged correctly.
- Provision the `ai_readonly` role in test/prod with **SELECT-only** grants.
  Pipe its credentials into your AI Debug Gateway, never to humans.

For web frontends, layering Vercel previews on top is fine — but the canonical
test/prod environments for backend services should be Compose-based so the
runtime topology matches local.

---

## Layout

```
.
├── .ai/
│   ├── debug-contract.yml      # AI's runtime contract (reads first)
│   └── runbook.md              # AI's debug playbook
├── .github/workflows/          # CI: typecheck + test + docker build
├── docker/
│   └── otel-collector.yml      # OTLP → Seq pipeline
├── scripts/
│   ├── dev.sh                  # one-shot local bring-up
│   ├── debug-logs.sh           # dumps logs + pg_stat_statements for AI
│   └── db-init/                # extensions + ai_readonly role
├── src/
│   ├── lib/logger.ts           # structured logger w/ trace correlation
│   ├── lib/otel.ts             # OTel SDK bootstrap
│   └── server.ts               # Fastify sample
├── tests/
├── CLAUDE.md                   # Claude Code project instructions
├── compose.yml                 # base stack
├── compose.local.yml           # local dev overrides + watch
├── Dockerfile                  # multi-stage: dev / build / prod
└── .env.example
```

---

## License

MIT
