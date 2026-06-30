# Live Task Manager

Multi-tenant real-time collaborative task manager (SaaS). Built with Rails 8.1.3 API + React 19 SPA.

## Stack

- **Backend:** Ruby 4.0.4, Rails 8.1.3 (API-only), PostgreSQL, Sidekiq + Redis
- **Frontend:** React 19, Vite 8, react-router-dom v7
- **Real-time:** ActionCable (Solid Cable in production, async in dev)
- **Auth:** JWT HS256 (15-min access, 7-day refresh with rotation)
- **Authz:** Pundit (row-level policies)
- **Testing:** RSpec, FactoryBot, Shoulda-Matchers, SimpleCov (97%+)
- **Infra:** Docker Compose (5 services), multi-stage Dockerfile

## Quick start (local)

### Prerequisites

- Ruby 4.0.4 + Bundler
- PostgreSQL 16+
- Redis 7+
- Node.js 20+

### Setup

```bash
# 1. Install Ruby dependencies
bundle install

# 2. Install frontend dependencies
cd frontend && npm install && cd ..

# 3. Set environment variables
cp .env.example .env
# Edit .env to set JWT_SECRET to a random string

# 4. Create and migrate database
bin/rails db:create db:migrate

# 5. Seed sample data (2 orgs, 3 users, 8 tasks)
bin/rails db:seed

# 6. Start Sidekiq (in a separate terminal)
bundle exec sidekiq

# 7. Start Rails server
bin/rails server -b 0.0.0.0

# 8. Start frontend (in a separate terminal)
cd frontend && npm run dev
```

The API runs at `http://localhost:3000/api/v1` and the frontend at `http://localhost:5173`.

### Seed credentials

| Email | Password | Organization |
|-------|----------|-------------|
| alice@acme.com | Password1! | Acme Corp |
| bob@acme.com | Password1! | Acme Corp |
| carol@globex.com | Password1! | Globex Inc |

## Quick start (Docker)

```bash
# 1. Start all services
docker compose up -d

# 2. Create and migrate database
docker compose exec web bin/rails db:create db:migrate

# 3. Seed sample data
docker compose exec web bin/rails db:seed

# 4. Start frontend (host machine — Docker is backend only)
cd frontend && npm install && npm run dev
```

The Rails API is at `http://localhost:3000`, Sidekiq is running in a separate container, and ActionCable is at `ws://localhost:3000/cable`.

## Testing

```bash
# Run full test suite (126 examples, 97%+ coverage)
bin/rspec

# Run with CI mode (eager loading enabled, 99%+ coverage)
CI=true bin/rspec

# Run specific spec
bin/rspec spec/requests/api/v1/tasks_spec.rb

# Run frontend lint and build checks
cd frontend && npm run lint && npm run build
```

## Project structure

```
app/
  channels/        # ActionCable: TaskChannel, JWT connection auth
  controllers/     # API endpoints (auth, tasks, profiles, orgs)
  models/          # ActiveRecord: User, Task, Organization, RefreshToken
  policies/        # Pundit authorization policies
  serializers/     # JSON:API serializers (Task, User, Organization)
  services/        # Business logic (JWT, register, login, refresh, logout)
frontend/src/
  components/      # Layout, ProtectedRoute
  context/         # AuthContext, AuthProvider, useAuth
  lib/             # API client (auto-refresh), task/org helpers
  pages/           # Login, Register, TaskList, TaskForm, TaskDetail, Profile, Organization
```

## API endpoints

| Method | Path | Auth | Description |
|--------|------|------|-------------|
| POST | /api/v1/auth/register | No | Create org + user |
| POST | /api/v1/auth/login | No | Returns token pair |
| POST | /api/v1/auth/refresh | No | Rotate refresh token |
| DELETE | /api/v1/auth/logout | Yes | Revoke refresh token |
| GET | /api/v1/tasks | Yes | List tasks (filterable, paginated) |
| POST | /api/v1/tasks | Yes | Create task |
| GET | /api/v1/tasks/:id | Yes | Show task |
| PATCH | /api/v1/tasks/:id | Yes | Update task (optimistic locking) |
| DELETE | /api/v1/tasks/:id | Yes | Delete task |
| GET | /api/v1/profile | Yes | Current user |
| PATCH | /api/v1/profile | Yes | Update profile |
| PUT | /api/v1/profile/password | Yes | Change password |
| GET | /api/v1/organization | Yes | Current org |
| PATCH | /api/v1/organization | Yes | Update org |
| GET | /api/v1/organization/members | Yes | Org members |
| ws | /cable?token= | Yes | ActionCable WebSocket |

## Key design decisions

- **Multi-tenancy:** Row-level scoping via `Current.organization` + `default_scope` on User and Task. Auth flows use `unscoped` lookups.
- **Auth:** JWT HS256 with 15-min access tokens. Refresh tokens are SHA256-digested in the DB, rotated on each use, with reuse detection.
- **Optimistic locking:** Task updates use `lock_version` to prevent lost updates in concurrent edits.
- **Real-time:** TaskBroadcastable concern fires ActionCable broadcasts on create/update/destroy. Each org gets an isolated stream (`tasks:org_#{org_id}`).

## CI/CD

GitHub Actions runs on every push to `master` and every PR:

- **scan_ruby:** Brakeman + bundler-audit security scans
- **lint_ruby:** RuboCop style enforcement
- **lint_frontend:** ESLint on `frontend/`
- **build_frontend:** Vite production build
- **test:** RSpec with PostgreSQL + Redis services (99%+ coverage in CI)

## What's not yet implemented

- Role/permission system (admin/member roles, invitations)
- Background jobs (task reminders, overdue cleanup)
- Stripe webhook integration
- K8s manifests for production deployment
