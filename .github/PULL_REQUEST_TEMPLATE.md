## Summary

<!-- One paragraph: what changes, why now. Skip implementation details unless surprising. -->

## AI debug contract impact

- [ ] No change to `.ai/debug-contract.yml`
- [ ] No new required log fields / `event` names
- [ ] No new Compose services in the default profile
- [ ] No change to the `ai_readonly` DB role grants

If any are checked false, explain what downstream projects need to do.

## Test plan

- [ ] `pnpm typecheck`
- [ ] `pnpm test`
- [ ] `docker compose -f compose.yml -f compose.local.yml up --watch` boots clean
- [ ] Manual smoke: `curl localhost:3000/healthz`

## Screenshots / logs (optional)
