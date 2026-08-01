# Way2News Agency Agents

Specialized AI agents from [agency-agents](https://github.com/msitarzewski/agency-agents) (MIT), curated for this monorepo.

## How to use

In Cursor chat, reference an agent with `@`:

```
@mobile-app-builder Review the Flutter feed pagination in apps/flutter_user
@frontend-developer Optimize the admin dashboard Vite bundle split
@api-tester Design integration tests for the content-service articles endpoint
```

Rules live in `.cursor/rules/*.mdc`. Enable **always-on** for a rule by editing its frontmatter (`alwaysApply: true`, optional `globs`).

## Installed agents (35)

### Engineering — build & ship

| Agent | Use for |
|-------|---------|
| `frontend-developer` | React admin-dashboard & editor-cms (Vite, TanStack Query) |
| `mobile-app-builder` | Flutter user & reporter apps (iOS/Android) |
| `backend-architect` | NestJS microservices under `services/*` |
| `cms-developer` | Editor CMS workflows, content publishing |
| `software-architect` | Cross-app architecture, API contracts, domain design |
| `senior-developer` | Complex features, patterns, refactors |
| `minimal-change-engineer` | Small, focused diffs — fix only what's asked |
| `code-reviewer` | PR reviews, quality gates |
| `database-optimizer` | Postgres schemas, queries, migrations |
| `devops-automator` | CI/CD, Docker, Firebase distribution scripts |
| `sre-site-reliability-engineer` | SLOs, observability, production reliability |
| `incident-response-commander` | Outages, post-mortems, on-call playbooks |
| `technical-writer` | API docs, READMEs, runbooks |
| `codebase-onboarding-engineer` | Onboarding devs to this repo |

### Testing — quality & performance

| Agent | Use for |
|-------|---------|
| `test-automation-engineer` | Vitest, Flutter tests, golden tests, CI |
| `api-tester` | REST API contract & integration testing |
| `performance-benchmarker` | Feed pagination, image caching, Vite chunks |
| `accessibility-auditor` | WCAG, screen readers, inclusive UI |
| `reality-checker` | Sanity-check plans before shipping |

### Security

| Agent | Use for |
|-------|---------|
| `application-security-engineer` | Auth, JWT, input validation, OWASP |
| `cloud-security-architect` | Docker, secrets, infra hardening |
| `compliance-auditor` | Privacy, data handling, audit trails |

### Design

| Agent | Use for |
|-------|---------|
| `ui-designer` | News cards, admin tables, CMS layouts |
| `ux-architect` | Reader flows, editor workflows, IA |
| `ux-researcher` | User research, usability testing |
| `brand-guardian` | Way2News visual identity consistency |

### Marketing & growth

| Agent | Use for |
|-------|---------|
| `content-creator` | Regional news copy, headlines, push text |
| `seo-specialist` | Article SEO, metadata, discoverability |
| `app-store-optimizer` | App Store / Play Store listings |
| `social-media-strategist` | Distribution, community engagement |
| `growth-hacker` | Acquisition, retention experiments |

### Product & project

| Agent | Use for |
|-------|---------|
| `product-manager` | Roadmap, requirements, prioritization |
| `feedback-synthesizer` | User/reporter feedback → actionable items |
| `sprint-prioritizer` | Sprint planning, backlog ordering |
| `senior-project-manager` | Cross-team coordination, delivery |

## Repo mapping

```
apps/flutter_user/       → mobile-app-builder, performance-benchmarker
apps/flutter_reporter/   → mobile-app-builder, cms-developer
apps/admin-dashboard/    → frontend-developer, ui-designer
apps/editor-cms/         → frontend-developer, cms-developer
services/*               → backend-architect, api-tester, database-optimizer
scripts/, .github/       → devops-automator, test-automation-engineer
```

## Add or update agents

```bash
git clone https://github.com/msitarzewski/agency-agents.git /tmp/agency-agents
cd /tmp/agency-agents && ./scripts/convert.sh --tool cursor

cd /path/to/way2news
/tmp/agency-agents/scripts/install.sh --tool cursor --no-interactive \
  --agent frontend-developer,mobile-app-builder   # add more slugs as needed
```

List all slugs: `/tmp/agency-agents/scripts/install.sh --list agents`
