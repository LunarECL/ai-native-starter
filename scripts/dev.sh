#!/usr/bin/env bash
# =============================================================================
# Bring up the local dev stack and tail app logs.
# =============================================================================
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ ! -f .env.local ]]; then
  echo "→ Copying .env.example to .env.local (edit it to match your setup)"
  cp .env.example .env.local
fi

echo "→ Starting Docker Compose stack…"
docker compose -f compose.yml -f compose.local.yml up -d --build

echo
echo "✓ Stack is up. Useful URLs:"
echo "  • App:     http://localhost:${PORT:-3000}"
echo "  • Seq:     http://localhost:5341"
echo "  • Postgres tcp://localhost:5432  (user: app, db: app)"
echo "  • Redis:   tcp://localhost:6379"
echo
echo "→ Tailing app logs (Ctrl+C to stop tail, stack stays up)…"
docker compose logs -f --tail=100 app
