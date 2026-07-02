# Revise everything — audit project state and sync all context files

Audits the entire codebase against `.zed/CONTEXT.md`, `.zed/rules/main.mdc`, `.zed/rules/project.mdc`. Updates every stale fact, drops claims about unimplemented features that are actually done, and flags drift.

**Run this whenever the project feels out of sync with the context files.**

**Skills mandate:** Before any action, check and load every relevant skill at full power. See `.zed/CONTEXT.md` (Skills section) and `.zed/rules/main.mdc` (Skills & tools section) for the non-negotiable rules. Use `ponytail-audit` as part of step 1's over-engineering scan.

## Workflow

1. **Collect facts from the codebase.** Grep the following directories and extract a truth table:
   - `app/controllers/` — list every action in every controller (including modules/namespaces).
   - `app/models/` — list every model, its associations, enums, and scopes.
   - `app/services/` — list every service class and its public method.
   - `app/policies/` — list every policy and its permission methods.
   - `app/serializers/` — list every serializer and its attributes/relationships.
   - `app/channels/` — list every channel and stream.
   - `app/jobs/` — list every job class.
   - `config/routes.rb` — list every route.
   - `spec/` — count examples (`bin/rspec --format progress --dry-run 2>&1 | tail -1`).
   - `Gemfile` — list every gem (production vs dev group).
   - `frontend/` — note existence of routing, API client calls, state management.
   - `k8s/` — note whether directory exists and contents.
   - `db/seeds.rb` — note contents.
   - `docker-compose.yml` — note services.
   - `Dockerfile` / `Dockerfile.dev` — note build stages.

2. **Run `bin/rspec`** to get current example count and coverage.

3. **Regenerate `docs/REFERENCE.md`** from the collected facts. `docs/REFERENCE.md` is structured as:

   - **Data-driven sections** (regenerate these from step 1 facts):
     - Stack (versions, gems)
     - Directory map (add new dirs, remove stale ones)
     - API routes table (refresh from `config/routes.rb`)
     - Models (columns, associations, enums, scopes — from `app/models/`)
     - Services (methods, params, returns, errors — from `app/services/`)
     - Policies (permission methods — from `app/policies/`)
     - Serializers (attributes, relationships — from `app/serializers/`)
     - ActionCable channels (streams, auth — from `app/channels/`)
     - Jobs (list from `app/jobs/`)
     - Background infrastructure (from config files)
     - Frontend status (check `frontend/src/` for routing, API client, pages)
     - Testing (examples, coverage from step 2)
     - Seed data (counts from `db/seeds.rb`)
     - Docker services (from `docker-compose.yml`)

   - **Static sections** (theory/concepts — keep as-is, only update if architecture changes):
     - Multi-tenancy (row-level vs schema-level comparison)
     - Security (bcrypt, JWT, refresh rotation, CORS, rate limiting)
     - Architecture decisions (API-only, service objects, jsonapi-serializer, Pagy, default_scope trade-offs, UUID vs integer PKs)

   Overwrite the data-driven sections only. Keep all theory sections intact. The file should remain interview-ready — every decision includes rationale, theory, and trade-offs.

4. **Compare against existing `.zed/CONTEXT.md`.** For every difference:
   - **Implemented but not listed:** add a bullet under "Implemented".
   - **Listed but not implemented:** move the bullet under "Not yet implemented" or keep as "Planned".
   - **Coverage/example numbers:** update to match reality.
   - **Stack versions:** verify against `.ruby-version`, `Gemfile.lock`, `frontend/package.json`.
   - **"In Progress" / "Blocked" sections:** clear stale entries.

5. **Update `.zed/CONTEXT.md`** with corrected facts. Keep the same section structure.

6. **Update `.zed/rules/main.mdc`** if needed:
   - File structure conventions (add new directories that exist, remove ones that don't).
   - Architecture rules that have been violated in the codebase (add a note).
   - Testing rules (update counts).

7. **Update `.zed/rules/docs.mdc`** if needed:
   - Mark planned items that are now in use (e.g. `jsonapi-serializer` → in use, remove "(planned)").
   - Add any new libraries that were introduced without a docs entry.

8. **Run `bin/rspec` again** to confirm nothing broke from context changes alone (should be no behavioral change).

9. **Commit.** Message format: `chore: sync docs/REFERENCE.md and .zed/ context files — +N new facts, -M stale claims`.
   - If the commit would be empty (no user-facing changes), use `chore:`.
   - If context updates reveal a bug or missing file, file a fix in the same commit.
