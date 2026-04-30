# Migrations

Pick one tool and stick with it across services in your team. Suggestions:

- **drizzle-kit** — TypeScript-first, plays well with this template
- **Prisma Migrate** — heavier but batteries-included
- **knex** — language-agnostic if you're polyglot
- Plain `*.sql` files — fine if your project is small

Wire your tool's commands into `package.json` (`db:migrate`, `db:rollback`,
etc.). The starter only declares the script names — the implementation is
intentionally yours so this template stays unopinionated about ORMs.

Application migrations belong here. **Do not** edit
`scripts/db-init/*.sql` — those are first-boot extensions and the
`ai_readonly` role grant.
