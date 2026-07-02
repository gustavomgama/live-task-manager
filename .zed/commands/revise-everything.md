# Revise everything — audit + sync context files

1. **Read source tree.** Collect truth table from `app/` (controllers, models, services, policies, serializers, channels, jobs), `config/routes.rb`, `db/seeds.rb`, `docker-compose.yml`, `Dockerfile`/`Dockerfile.dev`, `Gemfile`, `frontend/src/`, `spec/`. Check if `k8s/` exists. Run `bin/rspec` for count + coverage.

2. **Regenerate `docs/REFERENCE.md`** data-driven sections from step 1. Keep static theory sections intact.

3. **Sync `.zed/` context files** — move implemented→"Implemented", stale→"Not yet implemented", update counts/versions, fix file structure/rules.

4. **Commit.** `chore: sync docs/REFERENCE.md and .zed/ context files — +N new facts, -M stale claims`.
