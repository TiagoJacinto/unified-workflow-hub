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
| TBD | TBD | TBD | TBD | TBD | TBD | TBD | TBD | TBD | TBD | TBD |
