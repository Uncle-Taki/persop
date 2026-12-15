# Astra handoff · Stage 1 discovery

**Audit date:** 2026-12-15, Asia/Tehran. **Scope:** Purchasing-only vision against the actual pinned parent/children, with source tracing and offline/isolated execution. No implementation changes, commits, deployments, live Telegram messages, paid model requests or production database access.

| Repo and checkout | Audited commit | Initial state |
|---|---|---|
| [Uncle-Taki/persop](https://github.com/Uncle-Taki/persop), `main` | `c156317245fc1934e0a58ab30c615fe66c2f4aca` | New clean checkout tracking `origin/main`; no initial project checkout under scratch. |
| [Uncle-Taki/persob](https://github.com/Uncle-Taki/persob), parent gitlink, detached | `9114dd48ad5d8ee0ef8cc49237d8064f82d3aa` | Clean, matches the fetched `origin/main` reference. |
| [Uncle-Taki/persof](https://github.com/Uncle-Taki/persof), parent gitlink, detached | `3b48d3e12970fec92f6a710583778669dacc79c7` | Clean, matches the fetched `origin/main` reference. |

Checkout `/workspace/scratch/bffb65dd6f11/persop-source`. This file is under `docs/audit/2026-12-15-stage-1/`. Final tracked-state and reference checks are recorded in [AUDIT-PROGRESS.md](AUDIT-PROGRESS.md).

## Exact starting point

Read [findings](12-CANDIDATE-FINDINGS.md) for **TG-001**, **SEC-001**, **BUG-003**, **TEST-001** and **SEC-004**, then open EVD-007, 010–013 and 024, 031 in the [evidence register](11-EVIDENCE-REGISTER.md). Start independent code review at [sync.go](../../../persob/internal/telegram/sync.go), [main.go](../../../persob/cmd/perso/main.go) around the reply wiring, and [conversation_repo.go](../../../persob/internal/storage/postgres/conversation_repo.go). Review test outcomes including intentional skips and the browser fixture topology before accepting any readiness statement. Then trace forward from [interest.go](../../../persob/internal/api/handlers/interest.go) and [processor.go](../../../persob/internal/worker/processor.go).

## System and boundary

Perso is a shared, single-workspace healthcare-first buyer application with a separate React admin/buyer surface. One gotd user session is owned by the gateway. Messages are stored and dispatched through MongoDB and Redis Streams; the worker extracts and ranks catalog matches, records offers in PostgreSQL and creates draft conversations for users with active interests and authorized sources. The administrator approves seller outreach. Seller consent and question intake are deterministic; PostgreSQL receipts/outbox hold the active thread. Optional Gemini/OpenAI-compatible enrichment applies only to allowed marketplace-source text. There is no production owner intent interpreter or action-executing AI agent.

The earliest missing stage is **owner text → structured requirement**. Existing progress begins via manual catalog interest. Downstream features include monitored sources, extraction, deduplication, matching, ranking, approval for contact, bounded seller Q&A and comparisons. Verification of product claims is limited to typed seller self-report. Policy-bounded negotiation, purchase approval, sensitive disclosure authorization and outcome tracking are missing.

## Independent questions

| Area | Questions to resolve from the evidence |
|---|---|
| Telegram | What exact history/recovery guarantees should the pilot claim? Can cursor advancement demonstrate coverage for partial pages, offline edits/deletions and linked discussions? Which sender forms are contactable? |
| Authority and dialogue | How should a single seller DM be attributed among multiple buyer-owned drafts? Which checks apply before reading a seller response, mutating a shared offer, and sending? How should cancelled messages behave across paused states? A repeat-seller draft after terminal close was verified. |
| AI | What validation beyond matching evidence substrings is required? Which message fields can be sent to external endpoints, and what use is compatible with Telegram’s content-licensing rules? How should request, token, cost and fallback events be observed? Existing adapters provide no live seller-model bridge. |
| Persistence and operations | Which store is authoritative for each transition? Can the system prove replay, revision monotonicity and retention across Mongo/Redis/SQL? Does the operating process support safe deactivation, rollback and restores with one gateway session? |
| Product decision | Which owner inputs cannot fit current catalog interests? What constitutes independent verification and actionable recommendation, and where are authorization boundaries for terms or disclosure? |
| Verification | Which current-pin checks passed in this audit, and how should CI topology, real Telegram qualification and deployment compatibility be independently certified? |

## Validation and limitations

Go builds, vet, selected race checks, Compose config, fresh/upgrade migration fixtures and mock Telegram-to-browser offer display passed. Playwright reported 29 fixture passes and a separate server-backed run with 7 passes and 3 failed assertions, including one overlapping preview pass. Two tagged analytics assertions failed on fixtures without a price basis. Unix-socket tests were environment-blocked. Go advisory scan identified five call-path advisories. See [08-VALIDATION-REPORT.md](08-VALIDATION-REPORT.md). Prior milestone claims and older audits are historical evidence only. No production Telegram membership, authorization, session filesystem, LLM service behavior, real corpus quality or existing persistence volume was inspected. The audit establishes source behavior and bounded fixture results, while concurrency/privacy hypotheses remain independently reviewable.

## Documentation index

| File | Purpose |
|---|---|
| [AUDIT-PROGRESS.md](AUDIT-PROGRESS.md) | Persistent checkpoints and checkout preservation |
| [00-DISCOVERY-SUMMARY.md](00-DISCOVERY-SUMMARY.md) | Current behavior and main limitations |
| [01-CURRENT-ARCHITECTURE.md](01-CURRENT-ARCHITECTURE.md) | Runtime topology, Telegram, AI and persistence |
| [02-FEATURE-STATUS.md](02-FEATURE-STATUS.md) | Feature statuses and full purchase workflow trace |
| [08-VALIDATION-REPORT.md](08-VALIDATION-REPORT.md) | Commands, outcomes and reproduction |
| [10-REPOSITORY-MAP.md](10-REPOSITORY-MAP.md) | Navigable source and reading order |
| [11-EVIDENCE-REGISTER.md](11-EVIDENCE-REGISTER.md) | Source anchors and result IDs |
| [12-CANDIDATE-FINDINGS.md](12-CANDIDATE-FINDINGS.md) | Reproducible facts, risks and independent review questions |
| [13-ASTRA-HANDOFF.md](13-ASTRA-HANDOFF.md) | Entry point for this audit packet |
