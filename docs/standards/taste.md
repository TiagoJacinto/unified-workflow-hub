# Taste Standards

This document covers naming conventions, the parse-don't-validate principle, and style preferences that Biome (the Ultracite linter) cannot mechanically enforce.

## Naming Conventions

### General Principles

- **Be descriptive but concise** — names should convey intent without being verbose
- **Avoid Hungarian notation** — don't prefix with type (bIsLoggedIn → isLoggedIn)
- **Use nouns for variables/classes, verbs for functions**
- **Booleans should read as questions** — is_, has_, can_, should_

### Variables and Functions

```typescript
// ✅ Good: descriptive, reads well
const userAuthentication = await fetchAuth()
const isUserAuthenticated = true
const canUserAccessResource = checkPermissions()

// ❌ Bad: vague, type-prefixed, or unclear intent
const auth = await fetchAuth()
const flag = true
const check = checkPermissions()
```

### Type Names

```typescript
// ✅ Good: PascalCase for types, clear domain alignment
type UserId = string
type WorkflowRequest = { id: string; status: RequestStatus }
type RequestStatus = "created" | "approved" | "in_progress" | "completed" | "rejected"

// ❌ Bad: prefixed with I for interfaces, unclear purpose
interface IUser {}
type TRequest = {}
```

### File Names

- **Components**: PascalCase (`UserProfile.tsx`)
- **Utilities/Hooks**: camelCase with suffix (`useAuth.ts`, `formatDate.ts`)
- **Config**: kebab-case (`database.config.ts`)
- **Constants**: UPPER_SNAKE_CASE for truly immutable values

### Route and Router Names

```typescript
// ✅ Good: descriptive procedure names
router.users.create
router.workflow.approve
router.request.submit

// ❌ Bad: generic or inconsistent
router.create
router.approve
router.req
```

## Parse-Don't-Validate Principle

Validate data at boundaries (API entry, DB reads), then work with typed values internally.

### Schema Validation at Boundaries

```typescript
// ✅ Good: validate once at boundary, trust typed value internally
import { z } from "zod"

const UserIdSchema = z.string().uuid()
type UserId = z.infer<typeof UserIdSchema>

function getUser(id: UserId) {
  // id is already validated - no runtime checks needed here
  return db.query.users.findFirst({ where: eq(users.id, id) })
}

// ❌ Bad: re-validating throughout the codebase
function getUser(id: string) {
  if (!UserIdSchema.safeParse(id).success) {
    throw new Error("Invalid ID")
  }
  // ...
}
```

### Parse at Input, Trust Internally

```typescript
// Input: validate incoming data
const createRequestSchema = z.object({
  title: z.string().min(1).max(200),
  description: z.string().optional(),
  priority: z.enum(["low", "medium", "high"]),
})

// At boundary (tRPC procedure input)
const input = createRequestSchema.parse(rawInput)

// Internal: use parsed value directly
function createWorkflowRequest(input: z.infer<typeof createRequestSchema>) {
  // input.title is guaranteed to be a string, not unknown
  const request = await db.insert(requests).values({
    title: input.title,
    description: input.description,
    priority: input.priority,
  })
  return request
}
```

## Style Preferences

### Null Handling

Prefer `undefined` over `null` for optional values in internal code. Reserve `null` for external boundaries (API responses, DB columns that explicitly allow null).

```typescript
// ✅ Preferred: undefined for optional internal values
function createUser(name: string, email?: string) {
  const emailValue = email ?? null // explicitly allow null for DB
}

// ❌ Avoid: null checks throughout
if (user.email !== null) { /* ... */ }
```

### Error Messages

Use descriptive error messages that explain what went wrong and, when helpful, how to fix it.

```typescript
// ✅ Good: descriptive, actionable
throw new Error(`Failed to create workflow request: expected title to be non-empty`)

// ❌ Bad: vague, no context
throw new Error("Invalid input")
```

### Function Complexity

Keep functions focused. If a function needs a paragraph to explain what it does, break it apart.

```typescript
// ✅ Good: single responsibility
async function approveRequest(id: RequestId): Promise<void> {
  const request = await repo.findRequest(id)
  await repo.updateStatus(id, "approved")
  await eventBus.emit("request.approved", { requestId: id })
}

// ❌ Bad: does too much
async function approveRequest(id) {
  const request = await repo.findRequest(id)
  if (request.status !== "submitted") throw new Error("Invalid state")
  await repo.updateStatus(id, "approved")
  await eventBus.emit("request.approved", { requestId: id })
  await slack.notify(request.userId, "Your request was approved!")
  await jira.createIssue(request)
  // ... 100 more lines
}
```

### Immutable Patterns

Prefer returning new values over mutating existing ones.

```typescript
// ✅ Good: immutable update
const updatedRequest = { ...request, status: "approved" }

// ❌ Bad: mutation
request.status = "approved"
```

### Async/Await Over Promises

Use async/await for readability. Avoid mixing then/catch with async/await.

```typescript
// ✅ Good: consistent async/await
async function fetchUserData(id: UserId) {
  try {
    const user = await getUser(id)
    const preferences = await getPreferences(id)
    return { user, preferences }
  } catch (error) {
    logger.error({ error, userId: id }, "Failed to fetch user data")
    throw error
  }
}

// ❌ Bad: mixed patterns
function fetchUserData(id) {
  return getUser(id)
    .then(user => getPreferences(id).then(prefs => ({ user, prefs })))
    .catch(error => { /* ... */ })
}
```

## Code Organization

### Import Order

1. External dependencies (node, React, tRPC, etc.)
2. Internal absolute imports (`@/lib/`, `@/routers/`)
3. Relative imports (`./`, `../`)
4. Type imports come before value imports

```typescript
import { useState, useEffect } from "react"
import { z } from "zod"

import { useAuth } from "@/lib/auth-client"
import { appRouter } from "@/routers"

import type { User } from "./types"
```

### Early Returns

Use early returns to reduce nesting and improve readability.

```typescript
// ✅ Good: early return for guard clauses
async function processRequest(id: RequestId) {
  const request = await repo.findRequest(id)
  
  if (!request) {
    throw new TRPCError({ code: "NOT_FOUND" })
  }
  
  if (!canUserModifyRequest(request)) {
    throw new TRPCError({ code: "FORBIDDEN" })
  }
  
  // main logic
}

// ❌ Bad: excessive nesting
async function processRequest(id) {
  const request = await repo.findRequest(id)
  if (request) {
    if (canUserModifyRequest(request)) {
      // main logic
    } else {
      throw new TRPCError({ code: "FORBIDDEN" })
    }
  } else {
    throw new TRPCError({ code: "NOT_FOUND" })
  }
}
```

### Prefer Composition Over Inheritance

Use composition for code reuse. Reserve inheritance for genuinely hierarchical types.

```typescript
// ✅ Good: composition
function createNotificationService(config: NotificationConfig) {
  return {
    async email(recipient: string, message: string) { /* ... */ },
    async slack(channel: string, message: string) { /* ... */ },
  }
}

// ❌ Bad: deep inheritance chains
class BaseNotificationService { /* ... */ }
class EmailNotificationService extends BaseNotificationService { /* ... */ }
class SlackNotificationService extends EmailNotificationService { /* ... */ }
```