# Architecture

This document describes the high-level architecture of unified-workflow-hub.
If you want to familiarize yourself with the codebase, you are in the right place!

## Bird's Eye View

Unified Workflow Hub is a lightweight internal workflow system that allows organizations to create, approve, assign, and track work requests across multiple tools. It integrates with Slack, Jira, Google Docs, and Okta to connect workflow events across existing enterprise systems.

On the highest level, the system accepts authenticated user requests via a web UI and coordinates state transitions across internal services and external integrations.

The system follows an event-driven architecture internally. When a request changes state, events are dispatched to handlers for Slack notifications, Jira issue creation, and Google Docs generation. Integration failures do not block request state transitions — they are retried independently.

```
┌─────────────────────────────────────────────────────────────┐
│                        Web UI                               │
│                  (TanStack Start + React)                   │
└─────────────────────────┬───────────────────────────────────┘
                          │ tRPC (HTTP batch)
┌─────────────────────────▼───────────────────────────────────┐
│                     API Layer                               │
│                    (tRPC Router)                           │
└─────────────────────────┬───────────────────────────────────┘
                          │
┌─────────────────────────▼───────────────────────────────────┐
│                   Request Handlers                          │
│            (Workflow State Machine)                         │
└─────────────────────────┬───────────────────────────────────┘
                          │ Events
          ┌───────────────┼───────────────┐
          ▼               ▼               ▼
    ┌──────────┐    ┌──────────┐    ┌────────────┐
    │  Slack   │    │   Jira   │    │ Google Docs│
    │ Notifier │    │   Sync   │    │  Handler   │
    └──────────┘    └──────────┘    └────────────┘
```

## Code Map

This section describes the main directories and modules. Pay attention to **Architecture Invariants** — they describe things that are deliberately absent or constrained in the codebase.

### `src/`

Entry point and configuration root.

### `src/auth/`

Better-Auth configuration and authentication setup. Handles Okta SSO integration.

**Architecture Invariant:** Authentication is the only external dependency that blocks access to the system. All other integrations (Slack, Jira, Docs) operate asynchronously and should not block user operations.

### `src/db/`

Drizzle ORM schema and database client.

- `schema/auth.ts` — User authentication schema
- `schema/index.ts` — Schema exports

**Architecture Invariant:** Database schema represents ground truth for request state. The schema is the single source of truth — do not cache request state elsewhere.

### `src/routers/`

tRPC router definitions. This is the **API boundary** — all client-server communication flows through here.

### `src/routes/api/trpc/` and `src/routes/api/auth/`

TanStack Start route handlers for tRPC and authentication callbacks. These are HTTP entry points that delegate to the router layer.

### `src/middleware/`

Request middleware, including auth middleware for protected routes.

### `src/functions/`

Business logic functions (e.g., `get-user.ts`). These contain core application logic separated from transport layer concerns.

### `src/lib/`

Shared utilities and client-side helpers.

- `auth-client.ts` — Authentication client utilities
- `ui/utils.ts` — UI helper functions

### `src/utils/`

Shared utilities, including tRPC client setup (`trpc.ts`).

### `src/components/`

Shared React components (mostly shadcn/ui primitives configured via `components.json`).

### `src/env/`

Environment variable schemas for type-safe configuration.

- `server.ts` — Server-side env vars
- `web.ts` — Client-side env vars

**Architecture Invariant:** Environment variables are typed and validated at startup. Server-only secrets are never exposed to the client bundle.

### `src/styles/`

Global CSS and design tokens.

## Cross-Cutting Concerns

### Request Lifecycle

Requests follow a deterministic state machine:

```
Created → Approved → In Progress → Completed
    │         │
    └─────────┴───→ Rejected
```

State transitions are validated server-side in tRPC procedures. Events are dispatched after successful transitions to integration handlers.

### Integration Failures

Integration handlers (Slack, Jira, Google Docs) operate asynchronously. Failures are retried with exponential backoff (max 3 attempts). A failed integration never blocks or rolls back a request state transition.

**Architecture Invariant:** The core workflow is decoupled from integration health. If Jira is down, users can still approve and complete requests — Jira sync will retry later.

### Authentication Flow

1. User clicks Okta login button
2. Redirect to Okta SSO
3. Callback receives Okta session
4. User record created/updated in database
5. Session cookie set for subsequent requests

**Architecture Invariant:** All API endpoints require authentication. There are no public endpoints. The auth layer is the only gatekeeper.

### Database Sessions

PostgreSQL with Drizzle ORM. Migrations are managed via `bun run db:migrate`. Schema changes are pushed via `bun run db:push` for development.

### API Design

All API communication uses tRPC for end-to-end type safety. The client uses `httpBatchLink` for efficient batched requests. Authentication cookies are forwarded automatically.

### Error Handling

tRPC procedures return typed errors that the client handles via React Query's error callbacks. Toast notifications display errors with a retry action.

### Code Generation

The `routeTree.gen.ts` file is auto-generated by TanStack Start from the route file structure. Do not edit it manually — modify route files and regenerate.
