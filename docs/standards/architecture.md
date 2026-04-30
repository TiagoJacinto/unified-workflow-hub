# Architecture Standards

This document defines architectural invariants for the unified-workflow-hub project.

## Architecture Invariants

These are constraints deliberately enforced in the codebase:

1. **Authentication is the only synchronous blocker** — Okta SSO must succeed before any operation. All other integrations (Slack, Jira, Docs) are async and never block user-facing operations.

2. **Database schema is the single source of truth** — Request state exists only in PostgreSQL. No caching of workflow state anywhere.

3. **No public API endpoints** — All `/api/*` routes require authentication. The auth layer is the sole gatekeeper.

4. **Environment variables are typed at startup** — Server-only secrets are never bundled to client. Invalid env vars fail fast.

5. **Integration failures never roll back state** — If Jira sync fails, the request still completes. Sync retries independently.

## Cross-Cutting Concerns

### Authentication Flow

1. User → Okta SSO → Callback → Session cookie
2. All subsequent requests include session cookie
3. Middleware validates session on every protected route

### Request State Machine

```
Created → Approved → In Progress → Completed
    │         │
    └─────────┴───→ Rejected
```

State transitions are validated in the service layer. Events dispatch after successful transitions.

### Error Handling Strategy

- **API handlers**: Return typed errors, client handles via callbacks
- **Integration handlers**: Log and retry with exponential backoff (max 3 attempts)
- **UI**: Toast notifications with retry actions

## Provider Pattern

Cross-cutting concerns enter via constructor injection or context providers:

```typescript
// ✅ Service accepts dependency via constructor
class WorkflowService {
  constructor(
    private readonly db: Database,
    private readonly eventBus: EventBus,
  ) {}
}

// ❌ Direct import of cross-cutting concern
import { logger } from "@/lib/logger"
```

## File Naming Conventions

- **Routes**: `$` for splat routes, camelCase for named params
- **Routers**: `index.ts` for router aggregation, feature names for sub-routers
- **Services**: `*.service.ts` suffix
- **Repositories**: `*.repo.ts` suffix
- **Handlers**: `*.handler.ts` suffix
