# Contributing

Thanks for working on this template — small changes here ripple out to every
project that forks it, so the bar for changes is "would I want this in every
new project?"

## Ground rules

- **Keep the surface small.** This is a starter, not a framework. If you find
  yourself adding a fourth service, ask whether it belongs behind a
  `--profile` instead of in the default stack.
- **Don't break the AI contract.** The `event` naming convention, the
  `ai_readonly` DB role, and the `.ai/debug-contract.yml` schema are the
  whole point. Changes here need a migration plan.
- **Local-dev parity.** Anything that works in local Compose should be
  shippable to test/prod with only env changes — no separate code paths.

## Workflow

1. Open an issue describing the problem before writing code for non-trivial
   changes.
2. Branch from `main`. Keep PRs small.
3. Run locally:

   ```bash
   pnpm install
   docker compose -f compose.yml -f compose.local.yml up -d
   pnpm typecheck
   pnpm test
   ```

4. Update `README.md` and `.ai/debug-contract.yml` if your change touches:
   - Required log fields
   - The Compose service set
   - Any AI-facing tooling

## Commit messages

Conventional commits: `feat:`, `fix:`, `chore:`, `docs:`, `refactor:`,
`test:`, `ci:`, `perf:`. Body wraps at 72 chars. Reference an issue when
relevant.

## What lives here vs. downstream projects

| In the template | In a downstream project |
|-----------------|-------------------------|
| Compose stack, OTel pipeline, logger contract, AI runbook | Business logic, migrations, seed data, service-specific events |
| Generic helper scripts | Project-specific scripts |
| Sample server (proves the wiring works) | The real server |

If a contribution is "this would be nice for project X", it probably belongs
in project X, not here.
