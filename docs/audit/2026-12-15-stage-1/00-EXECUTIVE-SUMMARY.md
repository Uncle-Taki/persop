# Perso purchasing audit · 2026-12-15

**Decision — hold live effects.** Continue isolated development on the current architecture. The system is a Persian healthcare listing monitor and supervised buyer workspace. It is not yet safe to treat a seller reply as authorization or a ranked card as a purchase decision.

Stage 1 demonstrated a synthetic offer passing from gateway through storage and worker to browser. Source review confirms manual catalog interests, assigned sources, rule extraction, comparison and admin-controlled intake. Stage 2 independently exercised Persian extraction and the matching predicate. No real Telegram account, deployment or paid model was tested. The backend pin in the original handoff has a transcription error. Use [09](09-PROJECT-STATUS.md).

## Five release blockers

| Finding | Why it matters | First remedy |
|---|---|---|
|SEC-001|Seller and recency can assign a reply to the wrong buyer, even before delivery.|Bind to the sent prompt and current grant. Hold ambiguity.|
|SEC-005|A stop message with only paused or terminal cases bypasses opt-out.|Suppress at verified peer level before case lookup.|
|SEC-006|An expired or edited offer can leave queued contact eligible.|Revalidate fresh terms and permissions before effect.|
|BUG-005|Required attributes are ignored and rial conversion admits above-cap matches.|Check typed evidence and exact units.|
|SEC-002|Source configuration cannot demonstrate permitted content use or contact. Raw data can persist.|Document scope, minimize retention and enforce denial by default.|

TG-001/TG-004 can hide missing history. BUG-006 can leave a stale seller item active. BUG-003 can strand an unsent consent request. TEST-001 and release evidence still require repair. These findings describe code paths, not reported incidents.

**Readiness** — about 43/100 toward Phase 1, medium confidence. See [score and unknowns](09-PROJECT-STATUS.md). The first missing product link is an authenticated free-text request becoming a confirmed requirement. The first engineering task is B01 to prevent a private reply changing the wrong case.

Keep one gateway and the existing Go services. Separate deterministic decisions from side effects. Repair recovery and matching, ship a read-only shortlist, then qualify scoped seller claims and bounded nonbinding proposals. Require a distinct owner decision and manual outcome. No selling or autonomous financial transactions. [Backlog](04-REMAINING-WORK.md) · [Next milestone](06-DEVELOPMENT-ROADMAP.md) · [Independent review](14-INDEPENDENT-REVIEW-LOG.md).

CRITICAL BLOCKERS MUST BE RESOLVED
