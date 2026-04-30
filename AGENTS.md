# AGENTS.md

Navigation map to project knowledge sources. This is NOT a rules document—see `docs/standards/code-standards.md` for code standards.

## Quick Links

- [Code Standards](./docs/standards/code-standards.md) - Detailed coding conventions
- [Design Docs](./docs/design-docs/index.md) - Architecture and design decisions
- [Product Specs](./docs/product-specs/index.md) - Feature specifications
- [Tech Debt](./docs/exec-plans/tech-debt-tracker.md) - Technical debt tracking
- [ARCHITECTURE.md](./ARCHITECTURE.md) - High-level architecture and code map

## Project Structure

```
/
├── apps/              # Application packages
├── packages/          # Shared libraries
├── docs/              # Documentation
│   ├── design-docs/  # Architecture decisions
│   ├── exec-plans/   # Active & completed plans
│   ├── generated/    # Auto-generated docs
│   ├── product-specs/# Feature specs
│   ├── references/   # External references for LLMs
│   └── standards/    # Coding standards
└── ...
```

## Key Docs

| Doc | Purpose |
|-----|---------|
| [DESIGN.md](./docs/DESIGN.md) | System design overview |
| [FRONTEND.md](./docs/FRONTEND.md) | Frontend architecture |
| [PRODUCT_SENSE.md](./docs/PRODUCT_SENSE.md) | Product vision |
| [SECURITY.md](./docs/SECURITY.md) | Security practices |
| [RELIABILITY.md](./docs/RELIABILITY.md) | SLOs and incident response |
| [QUALITY_SCORE.md](./docs/QUALITY_SCORE.md) | Quality metrics |

## References for AI Agents

- [Design System Reference](./docs/references/design-system-reference-llms.txt)
- [Nixpacks Reference](./docs/references/nixpacks-llms.txt)
- [UV Reference](./docs/references/uv-llms.txt)
- [Turborepo Reference](./docs/references/turborepo-llms.txt)

# ExecPlans

When writing complex features or significant refactors, use an ExecPlan (as described in [PLANS.md](./docs/PLANS.md)) from design to implementation.

## Workflow

This project uses RPI (Research → Plan → Implement → Validate) workflow. See `.claude/CLAUDE.md` for full workflow details.

## Tech Debt

See [Tech Debt Tracker](./docs/exec-plans/tech-debt-tracker.md) for current items.

## Directory Details

### `docs/design-docs/`

Architecture and design decision records.

- [Core Beliefs](./docs/design-docs/core-beliefs.md) - Fundamental principles guiding technical decisions
- [Index](./docs/design-docs/index.md) - Design docs overview

### `docs/exec-plans/`

Execution tracking and retrospective documents.

- [Active](./docs/exec-plans/active/) - In-progress plans
- [Completed](./docs/exec-plans/completed/) - Finished plans
- [Tech Debt Tracker](./docs/exec-plans/tech-debt-tracker.md) - Technical debt items

### `docs/product-specs/`

Feature specifications and user journey documents.

- [Index](./docs/product-specs/index.md) - Product specs overview
- [New User Onboarding](./docs/product-specs/new-user-onboarding.md) - Onboarding flow

### `docs/standards/`

Coding and quality standards.

- [Code Standards](./docs/standards/code-standards.md) - Ultracite-powered code standards

### `docs/references/`

External library and tool references for AI agents.

- Design System Reference - UI component patterns
- Nixpacks Reference - Build configuration
- UV Reference - Python package management
- Turborepo Reference - Monorepo orchestration
