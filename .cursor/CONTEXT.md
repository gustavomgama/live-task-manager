# Task manager — agent context

Use this file for **stable facts** the whole repo should respect. Keep it short; put detailed patterns in `.cursor/rules/*.mdc`.

## How this repo is used

- **Follow-along, portfolio-style** work: learning depth and a credible portfolio piece, not novelty chasing.
- The owner **does not want to make technical decisions** or choose between approaches. The AI **decides** (within stack + invariants), outputs **one linear path** (numbered steps), and gives **copy-paste** commands and edits; the owner executes in order.
- Teaching stays **short** and tied to the step; deeper theory only on request.
- Lean on **@Docs** (indexed) and **verifiable facts** (official guides, RFCs, gem READMEs). Prefer **boring, production-typical** habits (security, tenancy, tests, ops).

## Product

Real-time collaborative task manager, **multi-tenant SaaS**.

## Stack

- **Backend:** Ruby **4.0.4**, Rails **8.1.3**, PostgreSQL, Sidekiq, Redis
- **Frontend:** React
- **Auth:** JWT with refresh token rotation
- **Payments:** Stripe webhooks (idempotency keys)
- **Infra:** Docker Compose, Kubernetes (EKS), AWS S3 + SES
- **Tests:** RSpec, FactoryBot

## Non-negotiables

- Multi-tenancy: **row-level scoping** (every query scoped to tenant)
- Webhooks: **idempotent** handlers (Stripe and similar)
- Tasks: **optimistic locking** where applicable
- Watch **N+1** (Bullet in dev), job **retries**, WS scaling across pods

## Where to look

- **Conventions, stack, and collaboration mode:** `.cursor/rules/main.mdc`
- **Doc URLs to add under @Docs:** `.cursor/rules/docs.mdc`
- **Product invariants (short):** `.cursor/rules/project.mdc`
- **Chat workflows (slash commands):** `.cursor/commands/` — type **`/`** and choose **`start-project`** or **`continue-project`** for session bootstrap prompts
