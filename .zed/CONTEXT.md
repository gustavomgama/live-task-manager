# Task manager — agent context

Use this file for **stable facts** the whole repo should respect.

## How this repo is used

- **Follow-along, portfolio-style** work: learning depth and a credible portfolio piece, not novelty chasing.
- The owner **does not want to make technical decisions**. The AI **decides** (within stack + invariants), outputs **one linear path** (numbered steps), and gives **copy-paste** commands and edits; the owner executes in order.
- Teaching stays **short** and tied to the step; deeper theory only on request.
- Lean on **@Docs** (indexed) and **verifiable facts** (official guides, RFCs, gem READMEs). Prefer **boring, production-typical** habits (security, tenancy, tests, ops).

## Product

Real-time collaborative task manager, **multi-tenant SaaS** (in development).

## Stack

### In use (implemented in this repo)
- **Backend:** Ruby 4.0.4, Rails 8.1.3 API-only, PostgreSQL, Sidekiq, Redis
- **Auth:** Custom JWT with refresh token rotation (HS256, 15-min access, 7-day refresh tokens stored as SHA256 digests)
- **Authz:** Pundit (TaskPolicy, OrganizationPolicy; base ApplicationPolicy denies all by default)
- **Serializers:** jsonapi-serializer (Task, User, Organization)
- **Service layer:** Plain Ruby service objects returning `Result` (success?/data/error)
- **Multi-tenancy:** Row-level via `Current.organization` + `default_scope`
- **Real-time:** ActionCable (TaskChannel broadcasts via TaskBroadcastable concern; JWT auth on connect)
- **CORS:** rack-cors, allows localhost:5173
- **Tests:** RSpec 126 examples, 97% line coverage
- **Containers:** Dockerfile (multi-stage production) + Dockerfile.dev
- **Orchestration:** docker-compose.yml (web, worker, cable, db, redis)
- **Frontend:** React 19 + Vite (skeleton only, no routing or API client yet)

### Planned (target stack, not yet implemented)
- **Frontend state:** Zustand
- **Payments:** Stripe webhooks (idempotency keys)
- **Infra:** Kubernetes (EKS), AWS S3 + SES

## Non-negotiables

- Multi-tenancy: **row-level scoping** (every query scoped to tenant)
- Webhooks: **idempotent** handlers (Stripe and similar)
- Tasks: **optimistic locking** (`lock_version`)
- Watch **N+1** (Bullet in dev), job **retries**, WS scaling across pods
- `# frozen_string_literal: true` at top of every Ruby file
- 90% minimum coverage (SimpleCov)

## Current project state

### Implemented
- Auth: register, login, refresh (token rotation), logout — all with request specs
- Task CRUD: index (filtering + Pagy::Offset pagination), show, create, update, destroy — all with request specs
- Real-time: ActionCable connection (JWT auth), TaskChannel, TaskBroadcastable concern
- Serializers: TaskSerializer, UserSerializer, OrganizationSerializer (JSON:API format with includes)
- User profile: GET/PATCH /api/v1/profile, PUT /api/v1/profile/password
- Organization management: GET/PATCH /api/v1/organization, GET /api/v1/organization/members
- Models: Organization, User (has_secure_password), RefreshToken, Task (status/priority enums, lock_version)
- Services: JwtService, RegisterService, LoginService, RefreshService, LogoutService
- Policies: ApplicationPolicy (base), TaskPolicy, OrganizationPolicy
- Multi-tenancy: default_scope on User and Task, unscoped lookups in auth flow
- CORS, Sidekiq config, production Redis cache store
- Docker: multi-stage production Dockerfile, Dockerfile.dev, docker-compose.yml

### Not yet implemented
- Role/permission system within orgs (invitations, admin/member roles)
- Background jobs (task reminders, overdue cleanup)
- Stripe integration
- Frontend beyond bare skeleton (no routing, API client, or state management)
- K8s manifests
- Seed data

## Where to look

- **Conventions, stack, and collaboration mode:** `.zed/rules/main.mdc`
- **Doc URLs to add under @Docs:** `.zed/rules/docs.mdc`
- **Product invariants (short):** `.zed/rules/project.mdc`
- **Chat workflows (slash commands):** `.zed/commands/` — type `/` and choose **`start-project`** or **`continue-project`** for session bootstrap prompts
