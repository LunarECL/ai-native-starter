#!/usr/bin/env bash
# =============================================================================
# debug-logs.sh — quick triage helper for AI-assisted debugging.
#
# Pulls the last 200 lines of every container in the stack and writes them to
# `.ai/local/last-logs.txt` so an AI agent can read them without piping things
# through the chat. Also dumps `pg_stat_statements` top-20 by total time.
# =============================================================================
set -euo pipefail

cd "$(dirname "$0")/.."
mkdir -p .ai/local

OUT=".ai/local/last-logs.txt"
echo "→ Writing $OUT"
{
  echo "# Container logs (last 200 lines each) — $(date -u +%FT%TZ)"
  echo
  for svc in $(docker compose ps --services 2>/dev/null); do
    echo "===== $svc ====="
    docker compose logs --tail=200 "$svc" 2>&1 || true
    echo
  done
} > "$OUT"

DB_OUT=".ai/local/pg-stat.txt"
echo "→ Writing $DB_OUT"
{
  echo "# pg_stat_statements top 20 by total_exec_time — $(date -u +%FT%TZ)"
  echo
  docker compose exec -T db psql -U "${POSTGRES_USER:-app}" -d "${POSTGRES_DB:-app}" \
    -c "SELECT round(total_exec_time::numeric, 2) AS total_ms,
               calls,
               round(mean_exec_time::numeric, 2) AS mean_ms,
               left(query, 200) AS query
        FROM pg_stat_statements
        ORDER BY total_exec_time DESC
        LIMIT 20;" 2>&1 || echo "(pg_stat_statements not yet populated — run some traffic first)"
} > "$DB_OUT"

echo
echo "✓ Done. Hand these to your AI agent:"
echo "    $OUT"
echo "    $DB_OUT"
