# Database Standards

This document covers Drizzle ORM schema conventions and query patterns for the unified-workflow-hub project.

## Schema Conventions

### Table Definition

Use `pgTable` for PostgreSQL tables with descriptive names:

```typescript
import { pgTable, text, timestamp, boolean, index } from "drizzle-orm/pg-core"

export const user = pgTable("user", {
  id: text("id").primaryKey(),
  name: text("name").notNull(),
  email: text("email").notNull().unique(),
  emailVerified: boolean("email_verified").default(false).notNull(),
  image: text("image"),
  createdAt: timestamp("created_at").defaultNow().notNull(),
  updatedAt: timestamp("updated_at")
    .defaultNow()
    .$onUpdate(() => new Date())
    .notNull(),
})
```

### Naming Conventions

| Element | Convention | Example |
|---------|-----------|---------|
| Table names | plural, snake_case | `workflow_request` |
| Column names | snake_case | `created_at`, `user_id` |
| Index names | descriptive, snake_case | `session_userId_idx` |
| Primary keys | `id` (UUID text) | `text("id").primaryKey()` |
| Foreign keys | `{table}_id` | `userId text("user_id")` |
| Timestamps | `{name}_at` | `created_at`, `updated_at` |

### Required Fields

Every table must have:

1. `id` — UUID primary key
2. `created_at` — timestamp with `defaultNow()`
3. `updated_at` — timestamp with `$onUpdate()` for auto-update

```typescript
export const exampleTable = pgTable("example", {
  id: text("id").primaryKey(),
  createdAt: timestamp("created_at").defaultNow().notNull(),
  updatedAt: timestamp("updated_at")
    .defaultNow()
    .$onUpdate(() => new Date())
    .notNull(),
  // ... other columns
})
```

### Optional Fields

Use `.optional()` for nullable columns:

```typescript
description: text("description").optional()
endDate: timestamp("end_date").optional()
```

### Defaults

Use `.default()` for default values:

```typescript
active: boolean("active").default(true).notNull()
priority: text("priority").default("medium").notNull()
```

## Index Conventions

### Index Naming

Use pattern `{table}_{column}_idx` or `{table}_{columns}_idx`:

```typescript
// Single column index
(table) => [index("session_userId_idx").on(table.userId)]

// Multi-column index
(table) => [index("request_status_created_idx").on(table.status, table.createdAt)]
```

### When to Add Indexes

- Foreign key columns (always add for performance)
- Columns used in WHERE clauses frequently
- Columns used in ORDER BY
- Columns with high selectivity for filtering

### Example: Auth Schema Indexes

```typescript
export const session = pgTable(
  "session",
  {
    id: text("id").primaryKey(),
    expiresAt: timestamp("expires_at").notNull(),
    token: text("token").notNull().unique(),
    userId: text("user_id")
      .notNull()
      .references(() => user.id, { onDelete: "cascade" }),
    // ... other fields
  },
  (table) => [
    index("session_userId_idx").on(table.userId),
    index("session_token_idx").on(table.token),
    index("session_expiresAt_idx").on(table.expiresAt),
  ],
)
```

## Relations Conventions

### Define Relations Explicitly

```typescript
import { relations } from "drizzle-orm"

export const userRelations = relations(user, ({ many }) => ({
  sessions: many(session),
  accounts: many(account),
}))

export const sessionRelations = relations(session, ({ one }) => ({
  user: one(user, {
    fields: [session.userId],
    references: [user.id],
  }),
}))
```

### Relation Patterns

| Pattern | Use |
|---------|-----|
| `many()` | One-to-many, many-to-many |
| `one()` | Foreign key ownership |

## Query Patterns

### Basic CRUD Operations

```typescript
// Create
const [newUser] = await db.insert(user).values({
  id: generateId(),
  name: "Tiago",
  email: "tiago@example.com",
}).returning()

// Read - find by ID
const foundUser = await db.query.user.findFirst({
  where: eq(user.id, userId),
})

// Read - find many with conditions
const activeRequests = await db.query.request.findMany({
  where: eq(request.status, "active"),
  orderBy: desc(request.createdAt),
  limit: 10,
})

// Update
await db.update(user)
  .set({ name: "Updated Name" })
  .where(eq(user.id, userId))

// Delete
await db.delete(user)
  .where(eq(user.id, userId))
```

### Query Building Patterns

```typescript
import { and, or, eq, ne, inArray, like, desc, asc } from "drizzle-orm"

// Combining conditions with AND
const requests = await db.query.request.findMany({
  where: and(
    eq(request.status, "pending"),
    eq(request.priority, "high")
  ),
})

// OR conditions
const result = await db.query.request.findMany({
  where: or(
    eq(request.status, "approved"),
    eq(request.status, "completed")
  ),
})

// IN clause
const specificUsers = await db.query.user.findMany({
  where: inArray(user.id, ["id1", "id2", "id3"]),
})

// LIKE for pattern matching
const searchResults = await db.query.request.findMany({
  where: like(request.title, "%workflow%"),
})
```

### Pagination

```typescript
// Offset-based pagination
const page = await db.query.request.findMany({
  limit: 20,
  offset: (page - 1) * 20,
  orderBy: desc(request.createdAt),
})

// Cursor-based pagination (preferred for large datasets)
const cursorResult = await db.query.request.findMany({
  limit: 20,
  where: lt(request.createdAt, cursor),
  orderBy: desc(request.createdAt),
})
```

### Transactions

```typescript
import { transaction } from "@/db"

await db.transaction(async (tx) => {
  const [request] = await tx.insert(request).values({
    id: generateId(),
    title: "New Request",
    status: "created",
  }).returning()

  await tx.insert(auditLog).values({
    id: generateId(),
    action: "request_created",
    requestId: request.id,
    createdAt: new Date(),
  })
})
```

## Schema Structure

### File Organization

```
src/db/
├── index.ts          # Database client export
├── schema/
│   ├── index.ts      # Aggregates all schemas
│   ├── auth.ts       # User, session, account schemas
│   └── workflow.ts   # Request, approval, audit schemas
└── migrations/       # Drizzle migration files
```

### Schema Index Export

```typescript
// src/db/schema/index.ts
export * from "./auth"
export * from "./workflow"
// Note: Avoid barrel files for schema aggregation when possible
```

## Ground Truth Rule

The database schema is the **single source of truth** for request state. Do not:

- Cache workflow state in memory or Redis
- Store request state in application memory
- Duplicate state across tables

Any state query must go to the database.

## Migration Conventions

### Running Migrations

```bash
bun run db:migrate     # Apply pending migrations
bun run db:push        # Push schema changes (dev only)
bun run db:studio      # Open Drizzle Studio
```

### Migration File Naming

```
migrations/
├── 0000000000001_initial_schema.ts
├── 0000000000002_add_workflow_indexes.ts
└── 0000000000003_add_audit_table.ts
```
