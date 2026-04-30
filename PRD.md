# Product Requirements Document (PRD)
## Unified Workflow Hub (MVP)

---

# 1. Overview

Unified Workflow Hub is a lightweight internal workflow system that allows organizations to create, approve, assign, and track work requests across multiple tools. It integrates with Slack, Jira, Google Docs, and Okta to connect workflow events across existing enterprise systems.

The goal of this MVP is to demonstrate a simple but realistic workflow orchestration product that connects common business tools without introducing complexity such as analytics dashboards or workflow builders.

---

# 2. Goals

## Primary Goals
- Enable creation and management of structured work requests
- Support a simple deterministic workflow lifecycle
- Integrate with Slack, Jira, Google Docs, and Okta
- Demonstrate cross-tool workflow automation via events

## Secondary Goals
- Keep system architecture simple and extensible
- Provide a clean and understandable UI for non-technical users

---

# 3. Non-Goals (Explicitly Out of Scope)

- No analytics or metrics dashboards
- No workflow builder UI
- No complex role-based access control (beyond authentication)
- No billing or multi-tenancy
- No AI automation or recommendations
- No reporting or KPI tracking features exposed to users

---

# 4. Users

## Primary Users
- Internal employees submitting requests (HR, IT, Ops, Admin)
- Managers approving or reviewing requests
- Assigned executors completing tasks

## Secondary Users
- System administrators configuring integrations

---

# 5. Core User Workflow

1. User logs in via Okta
2. User creates a request
3. Request enters "Created" state
4. Manager approves or rejects request
5. Approved requests move to "In Progress"
6. System assigns request to a user
7. Request completion triggers finalization

---

# 6. Workflow States

Requests must follow this deterministic state machine:

## Main Flow
- Created
- Approved
- In Progress
- Completed

## Alternate Flow
- Created → Rejected

State transitions must be validated server-side.

---

# 7. Functional Requirements

## 7.1 Request Management
- Create request with:
  - title
  - description
  - type (HR / IT / General)
  - priority (Low / Medium / High)
- View list of all requests
- View request details
- Update request state
- Assign request to user

---

## 7.2 Assignment System
- Assign a single user per request
- Allow reassignment
- Track current assignee

---

## 7.3 Integrations

### Slack Integration
Trigger notifications for:
- Request created
- Request approved
- Request completed

Message format should include:
- request title
- current state
- assignee (if present)

---

### Jira Integration
- When request enters "In Progress":
  - Create Jira issue
  - Store Jira issue ID in request
- Sync completion state back to Jira (mark as done)

---

### Google Docs Integration
- On request creation:
  - Generate Google Doc using template
  - Attach document URL to request

---

### Okta Integration
- Authenticate all users via Okta SSO
- Map Okta user identity to internal user model

---

# 8. Event Model (Core Architecture)

The system is event-driven internally.

## Events
- request_created
- request_approved
- request_rejected
- request_assigned
- request_in_progress
- request_completed

## Event Handling Pattern
Each event triggers integration handlers:
- SlackNotifier
- JiraSync
- GoogleDocsHandler

Example:
request_in_progress → Jira issue creation
request_completed → Slack notification + Jira closure

---

# 9. Data Model

## Request
- id (UUID)
- title (string)
- description (text)
- type (enum: HR, IT, General)
- priority (enum: Low, Medium, High)
- status (Created, Approved, In Progress, Completed, Rejected)
- assignee_id (nullable)
- created_at (timestamp)
- updated_at (timestamp)
- jira_issue_id (nullable)
- google_doc_url (nullable)

## User
- id (UUID)
- name (string)
- email (string)
- okta_id (string)

---

# 10. API Specification (Minimal)

## Requests
- POST /requests → create request
- GET /requests → list requests
- GET /requests/:id → get request
- PATCH /requests/:id → update request

## Actions
- POST /requests/:id/approve
- POST /requests/:id/reject
- POST /requests/:id/assign
- POST /requests/:id/start
- POST /requests/:id/complete

---

# 11. UI Requirements (Simple)

## Pages

### 1. Login Page
- Okta login button

### 2. Request List Page
- Table of requests
- Status indicator
- Assignee

### 3. Request Detail Page
- Full request details
- State transition buttons
- Integration links (Slack context, Jira link, Doc link)

### 4. Create Request Page
- Simple form

---

# 12. System Architecture

## Frontend
- Web UI (React or similar)

## Backend
- REST API service
- Event dispatcher layer
- Integration services (Slack, Jira, Docs)

## Storage
- Relational database (PostgreSQL preferred)

---

# 13. Integration Design

Each integration is implemented as an event handler:

- SlackService.handle(event)
- JiraService.handle(event)
- GoogleDocsService.handle(event)

Handlers must be idempotent.

---

# 14. Error Handling

- Integration failures must not block request state transitions
- Failed integrations should be retried (simple retry, max 3 attempts)
- Log all integration errors for debugging

---

# 15. Security

- All endpoints require authenticated user via Okta
- No public endpoints
- Basic input validation required

---

# 16. Milestones (2-Week Plan)

## Week 1
- Core data model
- Request CRUD
- Workflow state machine
- Okta authentication
- Basic UI

## Week 2
- Slack integration
- Jira integration
- Google Docs integration
- Event system implementation
- UI polish and demo preparation

---

# 17. Acceptance Criteria

MVP is complete when:

- A user can log in via Okta
- A request can be created and moved through all states
- Slack receives notifications for state changes
- Jira issue is created when request enters In Progress
- Google Doc is generated at request creation
- System remains stable even if integrations fail

---

# 18. Key Design Principle

This system is intentionally simple in user-facing functionality but complex in integration behavior. The primary engineering challenge is reliable orchestration across external systems via events.

---
