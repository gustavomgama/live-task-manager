# Live Task Manager — Agent Guide

## Quick commands

```bash
bin/dev              # Start Rails + Sidekiq + Vite (foreman)
bin/rspec            # Full suite
bin/rspec spec/path/to/file_spec.rb  # Single spec
CI=true bin/rspec    # CI mode (eager_load, 99%+ coverage)
bin/rubocop          # Lint Ruby
bin/brakeman --no-pager  # Security scan
bin/bundler-audit    # Gem vulnerability scan
```

## Stack facts

- **Ruby 4.0.4 / Rails 8.1.3 API-only** — no views, no sessions, no cookies middleware
- **PostgreSQL 16+ / Redis 7+** required locally
- **React 19 + Vite 8** in `frontend/` — `npm run dev` / `npm run build` / `npm run lint`
- **ActionCable** — async adapter in dev, Solid Cable (PostgreSQL LISTEN/NOTIFY) in prod
- **Sidekiq** — `bin/rails jobs:work` or via `Procfile.dev` worker process
- **JWT HS256** — 15-min access tokens, 7-day refresh tokens stored as SHA256 digests
- **Pundit** — `ApplicationPolicy` denies all by default (fail-closed)
- **jsonapi-serializer** — JSON:API compliant responses, use `?include=author,assigned_to`
- **Pagy::Offset** — `page` and `limit` (default 20, max 100) query params

## Multi-tenancy

- Row-level via `Current.organization` (ActiveSupport::CurrentAttributes) + `default_scope`
- Auth flows **must** use `User.unscoped` — `Current.organization` is nil before auth
- Every authenticated request sets `Current.organization` and `Current.user` in `ApplicationController#authenticate_request`
- Tests **must** set `Current.organization` in setup (not done automatically)

## Conventions

- `# frozen_string_literal: true` on every Ruby file
- Request specs only (no controller specs) — full-stack through the router
- DatabaseCleaner with `:transaction` strategy (not Rails transactional fixtures)
- SimpleCov: loaded **after** env in local, **before** env in CI (bootsnap disabled in CI)
- All services return `ApplicationService::Result` struct (`success?`, `data`, `error`)
- Service objects are plain Ruby with a `#call` method — not inherited from `ApplicationService`
- Optimistic locking on tasks: client **must** send `lock_version` with update requests
- Seeds use `unscoped.find_or_create_by!` — idempotent, safe to re-run

## Key dirs

| Path | Purpose |
|------|---------|
| `app/services/` | Business logic (auth services, JwtService) |
| `app/policies/` | Pundit authorization policies |
| `app/serializers/` | JSON:API serializers |
| `app/channels/` | ActionCable (TaskChannel, JWT connection auth) |
| `app/models/concerns/` | `TaskBroadcastable` — after_commit ActionCable broadcasts |
| `spec/requests/` | Full-stack endpoint tests |
| `spec/support/auth_helpers.rb` | Auth helpers for request specs |
| `docs/REFERENCE.md` | Comprehensive architecture reference |

## CI pipelines (GitHub Actions)

- `scan_ruby` → brakeman + bundler-audit
- `lint_ruby` → rubocop
- `lint_frontend` → eslint
- `build_frontend` → vite build
- `test` → postgres + redis services, rspec with CI env

## Not yet implemented

- Role/permission system, background jobs (task reminders), Stripe integration, K8s manifests
- Password reset flow
- Rate limiting (login/refresh endpoints via Rack::Attack)
- Task comments / activity log
- Email notifications (task assigned, status changes)
