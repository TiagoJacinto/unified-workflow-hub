# Tech Debt Tracker

## Overview

Tracking technical debt items with severity and remediation notes.

## Schema

| Column | Description |
|--------|-------------|
| **Item** | Brief description of the debt |
| **Severity** | P1 (critical), P2 (high), P3 (medium), P4 (low) |
| **Status** | open, in-progress, resolved |
| **Created** | ISO date when debt was added |
| **Resolved** | ISO date when debt was fixed (empty if open) |
| **Finding** | Detailed description of what triggered this debt |
| **Source** | garden, manual, code-review, incident |
| **Auto-fixable** | yes / no — can this be fixed without human judgment |
| **Debt File** | Path to detailed debt doc in docs/exec-plans/debt/ (if applicable) |
| **Related PR** | Link to PR that created or resolved this debt |
| **Last Seen** | ISO date — last time garden confirmed this debt still exists |

## Items

| Item | Severity | Status | Created | Resolved | Finding | Source | Auto-fixable | Debt File | Related PR | Last Seen |
|------|----------|--------|---------|----------|---------|--------|--------------|-----------|------------|-----------|
| observability.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/observability-orphaned-no-incoming-links.md | | 2026-04-30 |
| observability.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/observability-orphaned-no-incoming-links.md | | 2026-04-30 |
| tech-debt-tracker.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/tech-debt-tracker-orphaned-no-incoming-links.md | | 2026-04-30 |
| SECURITY.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/security-orphaned-no-incoming-links.md | | 2026-04-30 |
| QUALITY_SCORE.md | P3 | open | 2026-04-30 | | grade C domains (C) lack improvement plan | garden | no | docs/exec-plans/debt/qualityscore-grade-c-domains-c-lack-improvement-plan.md | | 2026-04-30 |
| new-user-onboarding.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/new-user-onboarding-orphaned-no-incoming-links.md | | 2026-04-30 |
| taste.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/taste-orphaned-no-incoming-links.md | | 2026-04-30 |
| database.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/database-orphaned-no-incoming-links.md | | 2026-04-30 |
| FRONTEND.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/frontend-orphaned-no-incoming-links.md | | 2026-04-30 |
| QUALITY_SCORE.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/qualityscore-orphaned-no-incoming-links.md | | 2026-04-30 |
| code-standards.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/code-standards-orphaned-no-incoming-links.md | | 2026-04-30 |
| doc-garden-tracker.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/doc-garden-tracker-orphaned-no-incoming-links.md | | 2026-04-30 |
| ARCHITECTURE.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/architecture-orphaned-no-incoming-links.md | | 2026-04-30 |
| DESIGN.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/design-orphaned-no-incoming-links.md | | 2026-04-30 |
| architecture.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/architecture-orphaned-no-incoming-links.md | | 2026-04-30 |
| core-beliefs.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/core-beliefs-orphaned-no-incoming-links.md | | 2026-04-30 |
| RELIABILITY.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/reliability-orphaned-no-incoming-links.md | | 2026-04-30 |
| PRODUCT_SENSE.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/productsense-orphaned-no-incoming-links.md | | 2026-04-30 |
| api.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/api-orphaned-no-incoming-links.md | | 2026-04-30 |
| PLANS.md | P3 | open | 2026-04-30 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/plans-orphaned-no-incoming-links.md | | 2026-04-30 |
| observability.md | P3 | open | 2026-05-04 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/observability-orphaned-no-incoming-links.md | | 2026-05-04 |
| tech-debt-tracker.md | P3 | open | 2026-05-04 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/tech-debt-tracker-orphaned-no-incoming-links.md | | 2026-05-04 |
| SECURITY.md | P3 | open | 2026-05-04 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/security-orphaned-no-incoming-links.md | | 2026-05-04 |
| QUALITY_SCORE.md | P3 | open | 2026-05-04 | | grade C domains (C) lack improvement plan | garden | no | docs/exec-plans/debt/qualityscore-grade-c-domains-c-lack-improvement-plan.md | | 2026-05-04 |
| new-user-onboarding.md | P3 | open | 2026-05-04 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/new-user-onboarding-orphaned-no-incoming-links.md | | 2026-05-04 |
| taste.md | P3 | open | 2026-05-04 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/taste-orphaned-no-incoming-links.md | | 2026-05-04 |
| database.md | P3 | open | 2026-05-04 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/database-orphaned-no-incoming-links.md | | 2026-05-04 |
| FRONTEND.md | P3 | open | 2026-05-04 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/frontend-orphaned-no-incoming-links.md | | 2026-05-04 |
| QUALITY_SCORE.md | P3 | open | 2026-05-04 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/qualityscore-orphaned-no-incoming-links.md | | 2026-05-04 |
| code-standards.md | P3 | open | 2026-05-04 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/code-standards-orphaned-no-incoming-links.md | | 2026-05-04 |
| doc-garden-tracker.md | P3 | open | 2026-05-04 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/doc-garden-tracker-orphaned-no-incoming-links.md | | 2026-05-04 |
| ARCHITECTURE.md | P3 | open | 2026-05-04 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/architecture-orphaned-no-incoming-links.md | | 2026-05-04 |
| DESIGN.md | P3 | open | 2026-05-04 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/design-orphaned-no-incoming-links.md | | 2026-05-04 |
| architecture.md | P3 | open | 2026-05-04 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/architecture-orphaned-no-incoming-links.md | | 2026-05-04 |
| core-beliefs.md | P3 | open | 2026-05-04 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/core-beliefs-orphaned-no-incoming-links.md | | 2026-05-04 |
| RELIABILITY.md | P3 | open | 2026-05-04 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/reliability-orphaned-no-incoming-links.md | | 2026-05-04 |
| test-structural.md | P3 | open | 2026-05-04 | | TODO/FIXME found, manual review needed | garden | no | docs/exec-plans/debt/test-structural-todofixme-found-manual-review-needed.md | | 2026-05-04 |
| PRODUCT_SENSE.md | P3 | open | 2026-05-04 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/productsense-orphaned-no-incoming-links.md | | 2026-05-04 |
| api.md | P3 | open | 2026-05-04 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/api-orphaned-no-incoming-links.md | | 2026-05-04 |
| PLANS.md | P3 | open | 2026-05-04 | | orphaned (no incoming links) | garden | no | docs/exec-plans/debt/plans-orphaned-no-incoming-links.md | | 2026-05-04 |
