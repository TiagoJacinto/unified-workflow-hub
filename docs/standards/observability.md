# Observability Standards

This document covers logging standards (structured JSON), metric naming conventions, and log file locations for the unified-workflow-hub project.

## Structured Logging

All logs MUST be structured JSON for machine parsing and log aggregation systems.

### Log Format

```json
{
  "timestamp": "2024-01-15T10:30:00.000Z",
  "level": "info",
  "message": "Request approved",
  "service": "unified-workflow-hub",
  "requestId": "req_abc123",
  "userId": "usr_xyz789",
  "duration_ms": 45,
  "metadata": {}
}
```

### Log Levels

| Level | Use When |
|-------|----------|
| `error` | Operation failed, requires attention |
| `warn` | Degraded operation, may need review |
| `info` | Normal operation milestones |
| `debug` | Detailed debugging information |

### Required Fields

| Field | Type | Description |
|-------|------|-------------|
| `timestamp` | ISO 8601 | When the event occurred |
| `level` | string | error, warn, info, debug |
| `message` | string | Human-readable description |
| `service` | string | Always "unified-workflow-hub" |

### Context Fields (when applicable)

| Field | Type | Description |
|-------|------|-------------|
| `requestId` | string | Workflow request ID |
| `userId` | string | User performing action |
| `sessionId` | string | Auth session ID |
| `duration_ms` | number | Operation duration |
| `error` | object | Error details (on error level) |

### Node.js Logging

Use pino for structured logging:

```typescript
import pino from "pino"

const logger = pino({
  level: process.env.LOG_LEVEL ?? "info",
  base: {
    service: "unified-workflow-hub",
  },
  timestamp: () => `,"timestamp":"${new Date().toISOString()}"`,
})

// Usage
logger.info({ requestId: "req_123", userId: "usr_456" }, "Request created")
logger.error({ error, requestId }, "Failed to process request")
```

## Metric Naming Conventions

### Naming Format

Use `snake_case` with three-part naming:

```
{category}_{name}_{unit}
```

| Category | Description |
|----------|-------------|
| `http` | HTTP request metrics |
| `db` | Database operation metrics |
| `workflow` | Workflow state metrics |
| `auth` | Authentication metrics |

### HTTP Metrics

| Metric | Type | Description |
|--------|------|-------------|
| `http_request_duration_ms` | histogram | Request latency |
| `http_request_total` | counter | Total requests by status |
| `http_request_body_bytes` | histogram | Request body size |

### Database Metrics

| Metric | Type | Description |
|--------|------|-------------|
| `db_query_duration_ms` | histogram | Query latency |
| `db_connection_pool_size` | gauge | Active connections |
| `db_connection_pool_available` | gauge | Available connections |

### Workflow Metrics

| Metric | Type | Description |
|--------|------|-------------|
| `workflow_request_created_total` | counter | Requests created |
| `workflow_request_completed_total` | counter | Requests completed |
| `workflow_state_transition_total` | counter | State transitions by type |
| `workflow_approval_duration_ms` | histogram | Time to approval |

### Auth Metrics

| Metric | Type | Description |
|--------|------|-------------|
| `auth_login_total` | counter | Login attempts by result |
| `auth_session_duration_ms` | histogram | Session length |

### Labels

Use labels (tags) to enable filtering:

```typescript
// Good: detailed labels
metrics.histogram("http_request_duration_ms", duration, {
  method: "POST",
  path: "/api/trpc/workflow.request.create",
  status: "200",
})

// Avoid: overly generic
metrics.histogram("http_duration", duration)
```

## Log File Locations

| Environment | Location | Rotation |
|-------------|----------|----------|
| Development | `stdout` (pino dev) | N/A |
| Production | `/var/log/unified-workflow-hub/app.log` | Daily, 7 files retained |
| Error logs | `/var/log/unified-workflow-hub/error.log` | Same as above |

### Log Rotation Config (Production)

```bash
# /etc/logrotate.d/unified-workflow-hub
/var/log/unified-workflow-hub/*.log {
    daily
    rotate 7
    compress
    delaycompress
    missingok
    notifempty
    create 0640 www-data www-data
}
```

## Environment-Specific Logging

### Development

```typescript
// Development: pretty-printed to stdout
const logger = pino({
  level: "debug",
  transport: {
    target: "pino-pretty",
    options: { colorize: true },
  },
})
```

### Production

```typescript
// Production: JSON to file
const logger = pino({
  level: "info",
  base: { service: "unified-workflow-hub" },
  timestamp: () => `,"timestamp":"${new Date().toISOString()}"`,
})
```

### Test

```typescript
// Test: silent by default
const logger = pino({ level: "silent" })
```

## Error Logging

Always include error details for errors:

```typescript
logger.error(
  {
    error: {
      message: error.message,
      stack: error.stack,
      name: error.name,
    },
    requestId,
    userId,
    operation: "create_workflow_request",
  },
  "Workflow request creation failed"
)
```

## Trace Context

Include trace IDs for distributed tracing:

```typescript
// Generate or extract trace ID
const traceId = headers["x-trace-id"] ?? generateId()

logger.info(
  { traceId, spanId: generateId(), requestId },
  "Processing request"
)
```

## Health Check Logging

```typescript
app.get("/health", (req, res) => {
  const checks = {
    database: checkDatabase(),
    redis: checkRedis(),
    externalServices: checkExternal(),
  }

  const healthy = Object.values(checks).every(c => c.status === "healthy")

  logger.info(
    { checks, healthy, duration_ms: performance.now() },
    healthy ? "Health check passed" : "Health check failed"
  )

  res.status(healthy ? 200 : 503).json({ status: healthy ? "healthy" : "unhealthy", checks })
})
```

## Sensitive Data Handling

Never log:

- Passwords or tokens
- API keys or secrets
- PII (emails, names) without consent
- Full authentication tokens in headers

```typescript
// Sanitize before logging
function sanitizeHeaders(headers) {
  const sanitized = { ...headers }
  delete sanitized["authorization"]
  delete sanitized["x-api-key"]
  delete sanitized["cookie"]
  return sanitized
}

logger.info({ headers: sanitizeHeaders(req.headers) }, "Incoming request")
```
