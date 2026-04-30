# CLAUDE.md

Project-specific guidance for Claude Code (and other AI coding agents) working
in this repo. Keep this file short and high-signal.

## Read these first

1. `.ai/debug-contract.yml` — the contract that defines the project's runtime
   topology, log fields, and what tools you may use.
2. `.ai/runbook.md` — the playbook for debugging. Follow it before reaching
   for ad-hoc shell commands.

## Required workflow

- **Plan, then code.** For anything beyond a one-line fix, draft the plan in
  the chat first. Use the `planner` agent for complex changes.
- **TDD by default.** Write the failing test, then the implementation. The
  `tdd-guide` agent enforces this.
- **Code review before commit.** Run the `code-reviewer` agent on your diff.
  For auth, payments, or anything touching user data, also run
  `security-reviewer`.

## Logging contract (non-negotiable)

Use `logEvent(level, payload)` from `src/lib/logger.ts`. Every log line MUST
include a stable `event` identifier, e.g. `verification.failed`,
`payment.captured`, `worker.job_completed`. AI debug queries target `event`,
so free-form messages are useless for cross-service correlation.

Required fields are auto-populated by the logger: `service`, `env`, `git_sha`,
`trace_id`, `span_id`. Required per-call fields: `event`. Optional but
encouraged: `request_id`, `user_id_hash`, `duration_ms`, `error_name`,
`error_message`.

## Database access

- **App code:** `DATABASE_URL` (read/write).
- **Debugging from Claude Code:** use `DATABASE_URL_READONLY` and the
  `ai_readonly` role. It's `SELECT`-only with a 5s statement timeout.
- **Never** run DDL or DML against production from a debug session without an
  explicit human go-ahead in the chat.

## Stack pinned by this template

- Node 22 + pnpm 9, ESM only
- Fastify for HTTP, pino for logs, OpenTelemetry SDK for traces
- Postgres 16 (or Neon Local via `--profile neon`), Redis 7, Seq for the UI
- Docker Compose for local; CI runs `pnpm typecheck && pnpm test && pnpm build`

## When something breaks

Follow `.ai/runbook.md`. The short version:

1. Find the `trace_id` (Seq → recent errors).
2. Read every log line with that `trace_id`.
3. Cross-check DB state via the read-only role.
4. State a hypothesis, prove it, then fix with the smallest diff possible.

Do not paste logs back to the user as a question — read them yourself via
Seq, summarize, then act.
