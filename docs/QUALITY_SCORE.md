# Quality Score

Grades per domain for "quality at a glance" when agents navigate the codebase.

## Grading Rubric

| Grade | Criteria |
|-------|----------|
| **A** | Fully documented, up-to-date, no broken links, follows standards |
| **B** | Minor gaps (1-2 stale sections, 1 broken link, minor formatting) |
| **C** | Notable issues (stale > 30%, broken links present, incomplete sections) |
| **D** | Significant gaps (outdated structure, missing critical docs, broken cross-references) |
| **F** | Missing, severely outdated, or completely broken |

## Domain Grades

| Domain | Grade | Last Updated | Notes |
|--------|-------|--------------|-------|
| **Architecture** | B | 2025-01-26 | Core beliefs defined; DESIGN.md needs examples |
| **Code Standards** | A | 2025-01-26 | Ultracite standards in place, well maintained |
| **Frontend** | C | 2025-01-26 | FRONTEND.md skeleton only, no component docs |
| **Product Sense** | B | 2025-01-26 | Vision defined; needs feature specs |
| **Security** | B | 2025-01-26 | Practices documented; needs threat model |
| **Reliability** | B | 2025-01-26 | SLOs defined; needs incident procedures |
| **Design System** | C | 2025-01-26 | References exist; no live component docs |
| **Database** | B | 2025-01-26 | Schema documented; migration guide needed |
| **Observability** | B | 2025-01-26 | Metrics defined; dashboards not yet created |
| **Product Specs** | C | 2025-01-26 | Onboarding spec exists; other specs skeletal |
| **Exec Plans** | A | 2025-01-26 | Active/completed structure working well |

## Grade Updates

Doc-gardening agent updates grades when it finds issues:
- **Lint-fix related** → Downgrade by 1 letter
- **Stale > 60 days** → Downgrade by 1 letter
- **Broken links found** → Downgrade by 1 letter
- **Critical missing content** → Downgrade by 2 letters

## Quality Gates

Before merging documentation changes:
- `bun x ultracite check` must pass (or have explicit suppressions)
- No broken internal links (use `markdown-link-check` or equivalent)
- Frontmatter present and valid on all docs

## Goals

- [ ] Raise Frontend from C → B by adding component documentation
- [ ] Raise Design System from C → B by adding live component inventory
- [ ] Raise Product Specs from C → B by completing feature specs for v1
