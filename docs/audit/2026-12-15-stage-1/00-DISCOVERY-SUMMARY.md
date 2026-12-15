# Discovery summary

Perso is a Persian-first, healthcare-specific Telegram marketplace monitor and buyer workspace. It assembles a Go API, collection gateway and asynchronous worker; a React workspace; PostgreSQL marketplace and identity state; MongoDB ingestion records; and Redis Streams. It has a substantial supervised purchasing-support path for comparing healthcare listings. The project vision includes natural-language procurement requests and negotiation beyond the paths evidenced at this baseline.

## What the source and checks establish

- The mock full-stack run displayed a synthetic healthcare listing after gateway, worker, storage and API processing. Fresh and upgrade migration fixtures, local identity, synthetic multi-source ingestion, local LLM adapters and targeted race checks passed. Browser and audit-suite assertion failures remain listed in the validation report.
- Buyers can work from catalog interests with constraints, source assignments, ranked offers and comparisons. Telegram ingests configured peers through gotd and can normalize, deduplicate and extract listings. A mock Telegram path and explicit demo UI exist. Refer to the validation report for which parts were exercised locally.
- Ads conditionally create buyer-owned seller intake drafts. Administrator approval and outbound settings gate the disclosed seller-consent request. Subsequent questions use fixed templates and typed input parsing. AI enrichment can be enabled for selected Telegram sources, while seller conversation execution is deterministic.
- Source registration, bounded periodic history, dated crawl, edits, channel deletion and retry infrastructure are present. Coverage is incomplete for downtime gaps, some deletion classes and seller identity/thread attribution. Day-to-day operation against Telegram remains unverified.
- The first missing workflow step is converting an owner's free-form purchasing request into a durable purchasing requirement. Manual catalog interests provide an alternate entry. The first serious downstream monitoring defect is the bounded history cursor condition in TG-001.
- Independent product verification, proactive recommendations, negotiation, approval for binding terms/payment or sensitive disclosure, and purchasing outcome tracking have no complete connected implementations.
- The highest-priority evidence spans TG-001 (history gaps), SEC-001 (seller-only reply attribution), BUG-003 (paused send stranded on resume), TEST-001 (CI proxy mismatch) and SEC-004 (Go advisory scan). The discovery [findings dossier](12-CANDIDATE-FINDINGS.md) keeps code facts and production uncertainty explicit.

## Audit boundaries

The source baseline is pinned in [13-ASTRA-HANDOFF.md](13-ASTRA-HANDOFF.md). The architecture, workflows and validations are in [01-CURRENT-ARCHITECTURE.md](01-CURRENT-ARCHITECTURE.md), [02-FEATURE-STATUS.md](02-FEATURE-STATUS.md) and [08-VALIDATION-REPORT.md](08-VALIDATION-REPORT.md). The evidence here supports independent verification of architecture and priorities. It does not establish live Telegram delivery, production health, policy compliance or buyer outcomes.
