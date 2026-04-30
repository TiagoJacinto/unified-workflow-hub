# API Standards

This document covers tRPC procedure conventions, error handling patterns, and Zod validation at boundaries.

## tRPC Procedure Structure

### Anatomy of a Procedure

```typescript
// Standard procedure structure
const procedureName = publicProcedure
  .input(InputSchema)          // Zod schema for validation
  .output(OutputSchema)        // Optional Zod schema for response
  .handler(async ( { ctx, input } ) => {
    // ctx: context (session, db access, services)
    // input: validated and typed by Zod schema
    return result
  })
```

### Procedure Types

| Type | Purpose | Auth Required |
|------|---------|---------------|
| `publicProcedure` | Unauthenticated endpoints | No |
| `protectedProcedure` | Authenticated user access | Yes (session) |

### File Location

Procedures are defined in `src/routers/index.ts` and structured by feature:

```
src/routers/
├── index.ts          # Aggregates all routers, exports appRouter
├── workflow/         # Workflow-related procedures
│   ├── index.ts      # Router aggregation
│   ├── request.ts    # Request CRUD procedures
│   └── approval.ts   # Approval workflow procedures
└── user/             # User-related procedures
    ├── index.ts
    └── profile.ts
```

## Input Validation with Zod

### Schema at Boundaries

All procedure inputs MUST use Zod schemas. Never accept `any` or skip validation.

```typescript
// ✅ Good: explicit schema, typed input
import { z } from "zod"

const createRequestSchema = z.object({
  title: z.string().min(1).max(200),
  description: z.string().optional(),
  priority: z.enum(["low", "medium", "high"]),
})

const createRequest = protectedProcedure
  .input(createRequestSchema)
  .mutation(async ({ ctx, input }) => {
    // input is typed: { title: string; description?: string; priority: "low" | "medium" | "high" }
    return ctx.services.workflow.createRequest(input)
  })

// ❌ Bad: no schema, any input
const createRequest = protectedProcedure
  .mutation(async ({ ctx, input }) => {
    // input is `any` - no type safety
  })
```

### Common Schema Patterns

```typescript
// String constraints
z.string().min(1)                          // Non-empty
z.string().max(500)                        // Maximum length
z.string().regex(/^[a-z]+$/)              // Pattern

// Optional fields
z.string().optional()                      // undefined is valid
z.string().nullish()                       // undefined or null

// Enums for known values
z.enum(["pending", "approved", "rejected"])

// UUID validation
z.string().uuid()

// Date handling
z.string().datetime()                      // ISO 8601

// Records and arrays
z.array(z.string())
z.record(z.string(), z.number())
```

### Error Codes

Use tRPC's built-in error codes appropriately:

| Code | Use When |
|------|----------|
| `BAD_REQUEST` | Invalid input format, missing fields |
| `UNAUTHORIZED` | Not authenticated |
| `FORBIDDEN` | Authenticated but not permitted |
| `NOT_FOUND` | Resource doesn't exist |
| `CONFLICT` | Resource already exists |
| `UNPROCESSABLE_CONTENT` | Valid format but semantically invalid |
| `INTERNAL_SERVER_ERROR` | Unexpected server errors |

## Error Handling Patterns

### Throwing Errors in Procedures

```typescript
// ✅ Good: descriptive errors with context
throw new TRPCError({
  code: "NOT_FOUND",
  message: `Request with ID ${requestId} not found`,
})

// ❌ Bad: generic messages
throw new TRPCError({
  code: "NOT_FOUND",
  message: "Not found",
})
```

### Error Context and Logging

Always log errors before throwing for unexpected cases:

```typescript
protectedProcedure
  .input(requestSchema)
  .mutation(async ({ ctx, input }) => {
    try {
      return await ctx.services.request.create(input)
    } catch (error) {
      ctx.logger.error(
        { error, input, userId: ctx.session.user.id },
        "Failed to create request"
      )
      throw new TRPCError({
        code: "INTERNAL_SERVER_ERROR",
        message: "Failed to create request",
      })
    }
  })
```

### Client-Side Error Handling

The client uses React Query's error callbacks:

```typescript
const { mutate } = useMutation({
  mutationFn: (input) => trpc.request.create.mutate(input),
  onError: (error) => {
    if (error.data?.code === "NOT_FOUND") {
      toast.error("Request not found")
    } else if (error.data?.code === "FORBIDDEN") {
      toast.error("You don't have permission to create requests")
    } else {
      toast.error("Something went wrong", { description: error.message })
    }
  },
})
```

## Router Organization

### Feature-Based Routers

```typescript
// src/routers/workflow/request.ts
import { protectedProcedure, router } from "@/index"
import { z } from "zod"

const requestSchema = z.object({ ... })

export const requestRouter = router({
  create: protectedProcedure
    .input(requestSchema)
    .mutation(async ({ ctx, input }) => { /* ... */ }),
  
  list: protectedProcedure
    .input(z.object({ status: z.enum(["pending", "approved"]).optional() }))
    .query(async ({ ctx, input }) => { /* ... */ }),
  
  getById: protectedProcedure
    .input(z.object({ id: z.string().uuid() }))
    .query(async ({ ctx, input }) => { /* ... */ }),
})
```

### Router Aggregation

```typescript
// src/routers/index.ts
import { router } from "@/index"
import { workflowRouter } from "./workflow"
import { userRouter } from "./user"

export const appRouter = router({
  workflow: workflowRouter,
  user: userRouter,
})

export type AppRouter = typeof appRouter
```

## Output Schemas

For complex responses, use output schemas for documentation and type safety:

```typescript
const getRequestSchema = z.object({
  id: z.string().uuid(),
  title: z.string(),
  status: z.enum(["created", "approved", "in_progress", "completed", "rejected"]),
  createdAt: z.date(),
  user: z.object({
    id: z.string(),
    name: z.string(),
    email: z.string(),
  }),
})

protectedProcedure
  .input(z.object({ id: z.string().uuid() }))
  .output(getRequestSchema)
  .query(async ({ ctx, input }) => {
    const request = await ctx.repo.findRequest(input.id)
    if (!request) throw new TRPCError({ code: "NOT_FOUND" })
    return request
  })
```

## Middleware Patterns

### Auth Middleware

```typescript
// src/middleware/auth.ts
import { initTRPC, TRPCError } from "@trpc/server"

export const t = initTRPC.context<Context>().create()

const isAuthed = t.middleware(({ ctx, next }) => {
  if (!ctx.session?.user) {
    throw new TRPCError({ code: "UNAUTHORIZED" })
  }
  return next({ ctx: { ...ctx, user: ctx.session.user } })
})

export const protectedProcedure = t.procedure.use(isAuthed)
```

### Logging Middleware

```typescript
const timingMiddleware = t.middleware(({ ctx, next }) => {
  const start = Date.now()
  return next().then((result) => {
    const duration = Date.now() - start
    ctx.logger.info({ duration, path: ctx.path }, "tRPC procedure completed")
  })
})
```

## Naming Conventions for Procedures

```typescript
// Use domain-action naming
router.workflow.request.create
router.workflow.request.update
router.workflow.request.list
router.workflow.request.delete

router.user.profile.get
router.user.profile.update

router.approval.create
router.approval.list
```

## Versioning

tRPC does not support traditional versioning. Use procedure naming for versioning if needed:

```typescript
// For breaking changes, create new procedures
router.users.createV2
router.users.create // deprecated
```

## Rate Limiting

Implement rate limiting at the procedure level or middleware:

```typescript
const rateLimiter = t.middleware(async ({ ctx, next }) => {
  const key = `ratelimit:${ctx.session.user.id}`
  const current = await ctx.redis.incr(key)
  
  if (current === 1) {
    await ctx.redis.expire(key, 60) // 60 second window
  }
  
  if (current > 100) { // 100 requests per minute
    throw new TRPCError({ code: "TOO_MANY_REQUESTS" })
  }
  
  return next()
})
```