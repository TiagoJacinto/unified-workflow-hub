# Database Schema

Auto-generated from Drizzle schema introspection at `src/db/schema/`.

## Tables

### `user`

Primary user entity.

| Column | Type | Constraints |
|--------|------|-------------|
| `id` | `text` | primary key |
| `name` | `text` | not null |
| `email` | `text` | not null, unique |
| `email_verified` | `boolean` | default false, not null |
| `image` | `text` | nullable |
| `created_at` | `timestamp` | default now(), not null |
| `updated_at` | `timestamp` | default now() on update, not null |

**Relations**: one-to-many with `session`, one-to-many with `account`

### `session`

User session tracking.

| Column | Type | Constraints |
|--------|------|-------------|
| `id` | `text` | primary key |
| `expires_at` | `timestamp` | not null |
| `token` | `text` | not null, unique |
| `created_at` | `timestamp` | default now(), not null |
| `updated_at` | `timestamp` | on update, not null |
| `ip_address` | `text` | nullable |
| `user_agent` | `text` | nullable |
| `user_id` | `text` | not null, foreign key → `user.id` (cascade delete) |

**Indexes**: `session_userId_idx` on `user_id`

**Relations**: many-to-one with `user`

### `account`

OAuth/provider account linking.

| Column | Type | Constraints |
|--------|------|-------------|
| `id` | `text` | primary key |
| `account_id` | `text` | not null |
| `provider_id` | `text` | not null |
| `user_id` | `text` | not null, foreign key → `user.id` (cascade delete) |
| `access_token` | `text` | nullable |
| `refresh_token` | `text` | nullable |
| `id_token` | `text` | nullable |
| `access_token_expires_at` | `timestamp` | nullable |
| `refresh_token_expires_at` | `timestamp` | nullable |
| `scope` | `text` | nullable |
| `password` | `text` | nullable |
| `created_at` | `timestamp` | default now(), not null |
| `updated_at` | `timestamp` | on update, not null |

**Indexes**: `account_userId_idx` on `user_id`

**Relations**: many-to-one with `user`

### `verification`

Email/identifier verification tokens.

| Column | Type | Constraints |
|--------|------|-------------|
| `id` | `text` | primary key |
| `identifier` | `text` | not null |
| `value` | `text` | not null |
| `expires_at` | `timestamp` | not null |
| `created_at` | `timestamp` | default now(), not null |
| `updated_at` | `timestamp` | on update, not null |

**Indexes**: `verification_identifier_idx` on `identifier`

**Relations**: none

## Relationships Summary

``` mermaid
erdiagram
user {
  text id PK
  text name
  text email
  boolean emailVerified
  text image
  timestamp createdAt
  timestamp updatedAt
}
session {
  text id PK
  timestamp expiresAt
  text token UK
  timestamp createdAt
  timestamp updatedAt
  text ipAddress
  text userAgent
  text userId FK
}
account {
  text id PK
  text accountId
  text providerId
  text userId FK
  text accessToken
  text refreshToken
  text idToken
  timestamp accessTokenExpiresAt
  timestamp refreshTokenExpiresAt
  text scope
  text password
  timestamp createdAt
  timestamp updatedAt
}
verification {
  text id PK
  text identifier
  text value
  timestamp expiresAt
  timestamp createdAt
  timestamp updatedAt
}
user ||--o{ session : "has"
user ||--o{ account : "has"
```
