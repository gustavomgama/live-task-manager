# Revise everything — audit project state and sync all context files

Audits the codebase against `.zed/CONTEXT.md`, `.zed/rules/main.mdc`, `.zed/rules/project.mdc`. Drops stale claims, flags drift.

**Run when context files feel stale.**

**Skills mandate:** Load every relevant skill at full power before acting. Use `ponytail-audit` in step 1.

## Workflow

1. **Collect facts.** Read every file in `app/` (controllers, models, services, policies, serializers, channels, jobs), `config/routes.rb`, `db/seeds.rb`, `docker-compose.yml`, `Dockerfile`/`Dockerfile.dev`, `Gemfile`, `frontend/src/`, `spec/`. Count examples: `bin/rspec --dry-run --format progress 2>&1 | grep examples`. Check if `k8s/` exists.

2. **Run `bin/rspec`** for example count and coverage.

3. **Regenerate `docs/REFERENCE.md`** data-driven sections (stack, dir map, routes, models, services, policies, serializers, channels, jobs, bg infra, frontend, testing, seeds, docker) from step 1. Keep static sections (multi-tenancy, security, architecture decisions) intact.

4. **Sync `.zed/` context files.** Compare facts against each file and apply corrections:
   - `.zed/CONTEXT.md` — move implemented→"Implemented", stale→"Not yet implemented", update counts/versions, clear "In Progress"/"Blocked".
   - `.zed/rules/main.mdc` — update file structure, architecture violations, testing rules.
   - `.zed/rules/docs.mdc` — mark (planned) items now in use, add new library entries.

5. **Run `bin/rspec` again** to confirm no behavioral change.

6. **Commit.** `chore: sync docs/REFERENCE.md and .zed/ context files — +N new facts, -M stale claims`. If context changes reveal a bug, file a fix in the same commit.
