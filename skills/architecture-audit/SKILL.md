---
name: architecture-audit
description: Performs a deep architectural audit of one or two codebases (for example an e-commerce site and a retail point-of-sale system) and produces current-state documentation, gap analysis, a target-architecture proposal and a low-effort strangler-fig migration roadmap. Use when asked to analyze, audit, map, document, reverse-engineer or modernize codebases, produce architecture diagrams or migration plans, or unify online and offline systems.
---

# Architecture Audit

A board-ready audit of one or two codebases, ending in a target architecture and a low-effort migration roadmap.

## Inputs
- Paths to each repo. If none are given, ask once.
- Business context (channels, team size, cloud provider, regulatory regime, top pain points). If unknown, ask the four questions below once, then proceed.

## Working approach
- **Read before you write.** Inspect actual code; never guess frameworks or libraries. Cite `file:line` for every non-obvious claim.
- **Be specific.** "MySQL 5.7 via Sequelize 4.x in `server/db/index.js:12`, 47 tables, no migrations folder" beats "uses MySQL".
- **Flag uncertainty.** Mark `[UNVERIFIED]` rather than guess; collect them in `09-open-questions.md`.
- **Checkpoint.** After Phase 1 for each repo, write its current-state file before moving on.
- **Local defaults.** Pick payment, logistics, messaging and compliance defaults that fit the user's country and regulatory regime; state the assumption.
- **Low-effort bias.** Prefer strangler patterns over rewrites; recommend SaaS where building is not justified.
- **Ask only when ambiguity changes the recommendation.**

## Initial steps
1. List each repo path. If one contains several repos, ask which is which.
2. Ask once: other related repos (mobile, admin, services)? Team size and cloud provider? Top 2-3 known pain points?
3. If the user says "skip", assume 15-30 engineers, one major cloud, pain points = inventory drift, slow releases, fragmented customer data.

## Phase 1 - Discovery (per repo)
1. **Tech stack**: manifests, languages, frameworks, runtimes, build tools, test frameworks, coverage signals.
2. **Service topology**: monolith, modular monolith or services; entry points; domain modules (orders, catalog, pricing, payments, inventory, shipping, customers, auth, CMS, admin).
3. **API surface**: every endpoint as `METHOD /path -> handler file:line -> purpose`, grouped by domain, classified public/internal/admin, with auth mechanism. Flag deprecated or zombie routes.
4. **Data layer**: engines, ORM vs raw SQL, every table with purpose/keys/relations, a Mermaid `erDiagram`, caches, queues, search, brokers.
5. **External integrations**: payments, shipping, SMS/email/chat, analytics, cloud services, CDN, image processing, tax/invoicing, ERP/CRM.
6. **Code health**: LOC, file count, last commit, dependency freshness (call out EOL packages), TODO/FIXME density, anti-patterns (god classes, logic in controllers, hardcoded secrets, N+1 queries, missing migrations), CI/CD quality.
7. **Cross-repo touch points** (after both are analyzed): calls between systems, shared or duplicated tables, shared vs separate auth, and a full trace of an online order fulfilled offline. How does inventory sync (real-time, batch, manual)? How do pricing and promotions sync?

## Phase 2 - Diagrams (Mermaid, current state)
C4 context; container diagram per repo; sequence diagrams (delivery order, cross-system pickup order, walk-in order, returns/refunds); combined ER showing duplication; external dependency graph.

## Phase 3 - Gap and risk analysis
Table: `Area | Current state | Risk/gap | Severity (H/M/L) | Business impact`. Cover at least: cross-channel data consistency, single source of truth (customer/product/order/inventory), auth fragmentation, observability, scalability, security (secrets, OWASP, PII, payment scope), compliance, developer velocity, omnichannel readiness, vendor lock-in.

Also list the rules the code relies on but never enforces (unique keys, "only one of X", ordering, non-empty values, field limits). For each, cite the line that relies on it and the line that enforces it, or say none does.

## Phase 4 - Target architecture
- **Principles**: headless, API-first, event-driven cross-channel sync, one source of truth per domain, a backend-for-frontend per channel.
- **Stack**: for each layer a primary pick plus one alternative, each justified in 1-2 lines (cost, regional fit, time to market, team skills): commerce engine, POS, web frontend, mobile, identity, search, CMS/DAM, payments, logistics, notifications, analytics pipeline, event bus, observability, cloud region, CI/CD, feature flags.
- **Diagrams**: target C4 (context and container) and a unified data model (one customer, one catalog, one order, one inventory ledger, with channel attributes) as Mermaid.

## Phase 5 - Migration roadmap (strangler-fig)
For each phase: `Goal | Deliverables | Effort (S/M/L) | Risks | Success metrics | Rollback plan`.
- **0 (weeks 0-4)** foundations: observability, CI/CD, secrets, staging parity; no customer-visible change.
- **1** extract one bounded context behind an API gateway; both legacy systems consume it.
- **2** unified catalog and inventory as source of truth, synced down to legacy until cutover.
- **3** new storefront behind a feature flag for a percentage of traffic.
- **4** new POS piloted at one location, dual-running.
- **5** decommission legacy.
Call out where SaaS saves months of build effort, with a rough cost comparison.

## Phase 6 - Deliverables
Write to `./architecture-audit/`: `00-executive-summary.md`, `01-current-state-<repo-a>.md`, `02-current-state-<repo-b>.md`, `03-cross-system-analysis.md`, `04-diagrams-current.md`, `05-gaps-and-risks.md`, `06-target-architecture.md`, `07-diagrams-target.md`, `08-migration-roadmap.md`, `09-open-questions.md`, `10-appendix-api-inventory.md`, `11-appendix-data-model.md`. Clean markdown, tables for inventories, Mermaid for diagrams. After each major phase, summarize what was found and what is next so the user can course-correct early.
