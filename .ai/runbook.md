# AI Debug Runbook

This runbook is for **AI agents** debugging this project. Humans should keep it
short, specific, and updated. The AI reads this before reaching for `git log`
or `grep`.

## Mental model

```
Browser / Bot ─▶ App (Fastify) ─▶ Postgres
                       │
                       ├─▶ Redis (cache, queues)
                       │
                       └─▶ OTel Collector ─▶ Seq (logs + traces UI)
```

Every request gets a `request_id` and a `trace_id`. They flow from the entry
point all the way down through DB calls. The AI debugger's job is almost always
**"find the trace_id, then read everything tagged with it."**

## Step 1 — Reproduce or locate the failure

1. Ask: which environment? (`local` / `test` / `prod`)
2. Ask for ONE of: a `request_id`, a `trace_id`, an exact error message, or a
   timestamp window.
3. If the user has none, search Seq for recent errors:

   ```
   level = 'error' and @Timestamp > Now() - 1h
   ```

4. Pick the most recent matching event and grab its `trace_id`.

## Step 2 — Pull every log line for that trace_id

```
trace_id = '<the trace id>'
```

Sort ascending. This is the timeline of what actually happened. Look for:

- Where the request came in
- DB queries (look for `db.statement` on spans)
- Outbound HTTP calls
- The first line whose `level` is `error` or `warn`

## Step 3 — Cross-check the database state

Connect with the read-only role only:

```
psql "$DATABASE_URL_READONLY"
```

Use `\d <table>` to inspect schema, then `SELECT … LIMIT 20` for sample data.
Never run `INSERT/UPDATE/DELETE/DROP` from this session.

## Step 4 — Form a hypothesis, then prove it

Write the hypothesis as a sentence. Examples:

- "External API timed out, so we never wrote `payments.completed`."
- "Migration X added a NOT NULL column without a default, so legacy rows fail."
- "Redis key collision because two services share the same prefix."

Prove it with one of:

- A failing test reproducing the bug
- A SELECT query showing the bad state
- A specific log span showing the error origin

## Step 5 — Propose a minimal fix

- Smallest possible diff
- Add a regression test
- Update `event` names if you introduced new ones (so future debugging stays
  searchable)
- Update this runbook if the failure mode is novel

## Anti-patterns

- ❌ Asking the user to paste logs. Read them yourself via Seq.
- ❌ Adding `console.log` to "see what's going on." Use `logEvent` with a
  stable `event` name instead.
- ❌ Mutating production data without an explicit human go-ahead.
- ❌ Skipping pre-commit hooks to make CI happy.
