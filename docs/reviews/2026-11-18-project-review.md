# Perso project review and improvement suggestions

Review date: **2026-11-18, Asia/Tehran**. Scope: the parent project, Go backend, React frontend, API contracts, migrations, ingestion and recovery, matching and analytics, identity and permissions, supervised outreach, deployment, operations, tests, and release documentation.

## Assessment

Perso has a useful foundation for a controlled healthcare marketplace pilot. The live frontend uses the backend; browser sessions are revocable; buyer reads use source assignments; the Telegram session has one owner; and message dispatch, offer history, and outbound delivery have explicit recovery mechanisms. These are substantial improvements over the historical November 14 audit.

The next investment should be **correctness at revision and permission boundaries, followed by reproducible release evidence**. Adding more providers, services, or screens would increase the amount of behavior that depends on unresolved invariants. Keep the current deployment shape while addressing the items below.

This review identifies **18 actionable findings and 8 further improvement proposals**. Findings are source-confirmed unless explicitly described as an inference. Database concurrency, TTL timing, and real Telegram behavior still need disposable or operator-controlled verification. This document does not certify production readiness or claim a complete penetration test.

Recommended gates:

- Before enabling outreach: resolve R01–R03 and verify consent, opt-out, revocation, and delivery recovery with actual database transactions and a consenting test recipient.
- Before relying on ingestion and buyer filters: resolve R04–R08 and verify reordered, empty, deleted, and replayed revisions.
- Before unattended operation: resolve R10–R12, establish the evidence ledger in R18, and measure the workloads described in R16.
- Address the remaining findings in the next product iteration, with explicit limits until then.

## Reviewed baseline and method

| Repository | Full reviewed revision | Initial working tree |
| --- | --- | --- |
| `persop` | `ba276e9d0e1cc51026e48d4e60831228f69ba74b` | Clean |
| `persob` | `adf53787907938875b87150e51e0796b6acb6bba` | Clean |
| `persof` | `c07e61d323d21ab5a142e548b5d106e50b2f91e5` | Clean |

The parent gitlinks match the checked-out child revisions. Both children have their own Git histories and CI. Source links below refer to this local checkout; line numbers describe the revisions above. Follow-up implementations should use new migrations rather than modify previously applied SQL files.

Review work included repository and test inventory, tracing representative request and processing paths, source inspection across the named areas, fresh isolated backend tests, frontend compilation/build, contract regeneration, Python tests, a browser preview check, a ranking benchmark, and an injected backup failure. It was a broad engineering review, not an assertion that every line or every production state was exercised. Private environment files, credentials, and customer data were not inspected.

The older audit and backlog were used as discovery aids. Findings in this document were checked against the current checkout rather than copied forward. Remote CI results and external vulnerability advisories were not refreshed; workflow definitions show intended checks, not their latest execution status.

### Current system and trust boundaries

```mermaid
flowchart LR
    B[Browser] --> N[Frontend Nginx]
    N --> A[Go API]
    A --> I[Password session and CSRF checks]
    I --> P[(PostgreSQL)]
    A --> G[Telegram gateway]
    T[Telegram] --> G
    G --> M[(MongoDB raw messages)]
    G --> Q[(Redis Streams)]
    M --> D[Dispatch reconciliation]
    D --> Q
    Q --> W[Message workers]
    W --> E[Extraction and catalog matching]
    E --> P
    E --> L[Optional configured LLM]
    P --> O[Approved conversation outbox]
    O --> G
    G --> T
```

The browser authenticates an individual account. Marketplace authorization depends on the current source assignment, not a caller-supplied user ID. The machine token is limited to aggregate operations status. Only the gateway owns the MTProto session and sends messages. MongoDB, Redis, and PostgreSQL form separate durability boundaries; retries must remain safe across all three.

### What should be preserved

| Existing strength | Evidence |
| --- | --- |
| Password hashes, hashed session tokens, account revocation, CSRF and origin checks | [identity service](/home/mehdi/Project/leela/persop/persob/internal/identity/identity.go:147), especially middleware and password reset |
| Buyer source scoping on offer list/detail reads | [offer repository](/home/mehdi/Project/leela/persop/persob/internal/storage/postgres/offer_repo.go:153) and `GetByIDForUser` |
| Serialized, checksum-verified migration ledger | [migration runner](/home/mehdi/Project/leela/persop/persob/internal/storage/postgres/db.go:58) |
| Raw first-seen text, immutable queued payloads, dispatch reconciliation, consumer reclamation | [raw message persistence](/home/mehdi/Project/leela/persop/persob/internal/storage/mongodb/messages_repo.go:25), [producer](/home/mehdi/Project/leela/persop/persob/internal/queue/producer.go:39), [consumer](/home/mehdi/Project/leela/persop/persob/internal/queue/consumer.go:30) |
| Offer/history transaction, item keys, and protection against older revisions of existing items | [offer creation](/home/mehdi/Project/leela/persop/persob/internal/storage/postgres/offer_repo.go:35) |
| Explicit preview route and no automatic sample-data fallback in live mode | [app entry](/home/mehdi/Project/leela/persop/persof/src/App.tsx:1), [browser tests](/home/mehdi/Project/leela/persop/persof/tests/workspace.spec.ts:25) |
| Outreach disabled by default, human approval, consent state, persistent send identity | [configuration](/home/mehdi/Project/leela/persop/compose.yaml:31), [conversation manager](/home/mehdi/Project/leela/persop/persob/internal/conversation/manager.go:69), [outbox](/home/mehdi/Project/leela/persop/persob/internal/telegram/outbox.go:56) |
| Private backups with checksums, archive-path validation and empty-target restore checks | [backup and restore](/home/mehdi/Project/leela/persop/scripts/backup.py:75) |

## Prioritized findings

Priority describes when to act, not an externally audited vulnerability rating. **P1** means resolve before the affected pilot capability or unattended use. **P2** means planned improvement with a documented operating limit. Effort is relative: **S** is a focused change, **M** crosses a few components, **L** changes a persistence or workflow invariant. Estimates are not delivery commitments.

All findings are **open; no application fixes were made in this review**.

| ID | Priority | Finding | Suggested owner | Effort | Evidence status |
| --- | --- | --- | --- | --- | --- |
| R01 | P1 | Multiple buyer conversations compete for one seller reply | Backend | L | Source-confirmed routing ambiguity |
| R02 | P1 | Queued outreach omits current offer and filter eligibility | Backend | M | Source-confirmed predicate gap |
| R03 | P1 | Dispatch does not serialize with all revocation writers | Backend | L | Source-confirmed missing shared lock; runtime race untested |
| R04 | P1 | An edited pending raw message can retain its TTL | Backend | M | Source-confirmed lifecycle gap; TTL timing untested |
| R05 | P1 | Older unseen items can survive a newer deletion/revision | Backend | L | Source-confirmed missing message watermark |
| R06 | P1 | Seller revisions with no extracted products leave old offers active | Backend | S | Source-confirmed branch gap |
| R07 | P1 | Partial interest PATCH clears omitted numeric filters | Backend + frontend | M | Source-confirmed request/storage mismatch |
| R08 | P1 | Required interest attributes are stored but not enforced | Backend + product | M | Source-confirmed unused constraint |
| R09 | P2 | Match reads retain obsolete interest and listing state | Backend | M | Source-confirmed query gap |
| R10 | P1 | Redis stream and dead-letter payloads have no bounded lifecycle | Backend + operations | M | Source-confirmed append/ack behavior |
| R11 | P1 | Partial backup shutdown can leave services stopped | Operations tooling | S | Reproduced with injected stop failure |
| R12 | P1 | Frontend dependency audit cannot fail the release job | Release engineering | S | Source-confirmed unconditional success |
| R13 | P2 | Proxy clients share one login IP bucket | Backend + operations | M | Source-confirmed deployment interaction |
| R14 | P2 | Catalog and conversation browsing silently stop at fixed limits | Frontend + backend | M | Source-confirmed truncation |
| R15 | P2 | Newest/freshness ordering uses ingestion time on scored reads | Backend | S | Source-confirmed inconsistent timestamp |
| R16 | P2 | Scored reads and matching multiply full-population work | Backend | L | Source-confirmed; only pure ranking benchmark measured |
| R17 | P2 | Large history gaps repeatedly restart at the newest page | Backend | L | Source-confirmed recovery limitation |
| R18 | P1 | Release status mixes implementation with completed verification | Engineering | M | Source-confirmed conflicting documents |

### R01 — Route seller replies to an explicit seller session

**Observed:** Draft keys include `owner:seller:listing_intake`, so two buyers can have independent active conversations with one seller. Inbound routing calls `FindActiveBySeller`, which selects only the most recently updated active conversation. It does not correlate Telegram reply metadata with an outbound message or a buyer request.

**Evidence:** [draft construction](/home/mehdi/Project/leela/persop/persob/internal/conversation/manager.go:48), [gateway reply callback](/home/mehdi/Project/leela/persop/persob/cmd/perso/main.go:188), [seller lookup](/home/mehdi/Project/leela/persop/persob/internal/storage/postgres/conversation_repo.go:445).

**Impact and reproduction:** Assign buyers A and B to a source containing the same seller; create and approve both drafts. A reply to A's question can advance B's conversation because B was updated last. This can attach a price or consent answer to the wrong inquiry. This scenario was traced in code, not sent through a real Telegram account.

**Suggestion:** Introduce one gateway-account/seller session with explicit buyer requests, or enforce one active session per seller and queue subsequent requests. Prefer exact outbound Telegram message correlation when reply metadata exists. Treat an uncorrelated ambiguous reply as requiring review rather than guessing.

**Acceptance:** A two-buyer integration test proves that consent and collected fields reach only their intended request; duplicated replies advance once; a reply without usable correlation never selects an arbitrary buyer.

### R02 — Recheck complete eligibility immediately before sending

**Observed:** Dispatch checks conversation state, approval, seller opt-out, active buyer, an enabled interest, and an active assigned source. It does not check `offers.listing_status`, offer/product expiry dates, or the current interest's price, quantity, city, and required attributes. `HasCurrentBuyerGrant` has the same limited interest-existence check.

**Evidence:** [dispatch eligibility](/home/mehdi/Project/leela/persop/persob/internal/telegram/outbox.go:82), [approval grant query](/home/mehdi/Project/leela/persop/persob/internal/storage/postgres/conversation_repo.go:298), [existing application policy](/home/mehdi/Project/leela/persop/persob/internal/policy/eligibility.go:19).

**Impact and reproduction:** Queue a message, then retire the offer or reduce the buyer's maximum price below the offer price. The current dispatch predicate still accepts it if the source and enabled interest remain. Outreach remains off by default, so this is an activation gate.

**Suggestion:** Define one complete eligibility decision covering listing validity, current buyer constraints, source grant, consent stage, and seller suppression. Recheck it at approval and dispatch using transactionally loaded state. Record a structured cancellation reason.

**Acceptance:** Before dispatch, independently expire the listing, change each filter, remove the interest, and revoke the source. Each invalid message is cancelled without a transport call. Consent requests remain distinguishable from questions that require granted consent.

### R03 — Make dispatch and revocation share a concurrency protocol

**Observed:** Dispatch locks the outbound row and the conversation row. Eligibility reads users, interests, sources, assignments, and seller profiles through subqueries or an unlocked join. Assignment replacement locks the source and uses the identity administration lock; account changes use user locks; seller opt-out updates the seller profile. These writers do not all share the dispatch locks.

**Evidence:** [outbox transaction](/home/mehdi/Project/leela/persop/persob/internal/telegram/outbox.go:67), [assignment transaction](/home/mehdi/Project/leela/persop/persob/internal/identity/assignments.go:59), [identity lock](/home/mehdi/Project/leela/persop/persob/internal/identity/identity.go:340), [opt-out writer](/home/mehdi/Project/leela/persop/persob/internal/storage/postgres/seller_profile_repo.go:85), [progress transaction](/home/mehdi/Project/leela/persop/persob/internal/storage/postgres/conversation_repo.go:326).

**Impact and reproduction:** With dispatch paused after eligibility is read, another transaction can revoke an assignment or deactivate the buyer and commit before the transport call starts. The earlier eligibility result can still be used. This is a source-grounded concurrency inference; the database interleaving was not executed here. Dispatch also locks outbound-before-conversation, while progress updates conversation-before-outbound, so lock ordering needs explicit coverage.

**Suggestion:** Define a common lock order or advisory lock shared by send, pause, opt-out, source revocation, interest edits, and account deactivation. Document the exact point at which revocation prevents a send. Preserve the stable Telegram random ID across retry; acknowledge that a send already accepted externally cannot be recalled by a database rollback.

**Acceptance:** Real PostgreSQL tests use barriers to exercise both transaction orders. After revocation commits before dispatch's defined send boundary, the transport is not invoked. Pause/send tests also verify no deadlock-induced duplicate delivery.

### R04 — Remove expiry whenever a raw message becomes recoverable work

**Observed:** Retention only assigns `expires_at` to raw messages that are neither pending/processing nor dispatch-pending. However, `UpsertMessage` can turn an already-retained document back into pending work while preserving its existing `expires_at`. The retention filter only considers documents without that field. Setting retention to zero also leaves existing TTL indexes and expiry timestamps in place.

**Evidence:** [retention configuration/filter](/home/mehdi/Project/leela/persop/persob/internal/storage/mongodb/client.go:169), [raw update pipeline](/home/mehdi/Project/leela/persop/persob/internal/storage/mongodb/messages_repo.go:42), [current filter-only tests](/home/mehdi/Project/leela/persop/persob/internal/storage/mongodb/retention_test.go:1).

**Impact and reproduction:** Process a raw message, assign its near-term expiry, then ingest an edit and interrupt Redis dispatch. TTL can delete that pending document before reconciliation or re-extraction recovers it. Existing expiry can also keep deleting data after an operator expects retention to be disabled. MongoDB TTL timing was not exercised here.

**Suggestion:** Make the accepted-revision update atomically remove expiry when work becomes pending; assign expiry only after the relevant revision is complete. Define an explicit retention-disable procedure and policy-change semantics for existing documents/indexes.

**Acceptance:** A disposable MongoDB test starts with an expiring processed document, applies an edit, and verifies expiry is absent while dispatch/processing is pending. Test stale delivery, replay, re-extraction, and disabling retention after it was enabled.

### R05 — Store a message-level revision watermark and tombstone

**Observed:** Offer creation checks revision order only when the particular `(source_message_id, source_item_key)` already exists. Retirement updates existing offers but does not persist a watermark for a source message that has no offers. The advisory lock spans each item's create transaction, not the full message revision and retirement operation.

**Evidence:** [per-item revision check](/home/mehdi/Project/leela/persop/persob/internal/storage/postgres/offer_repo.go:72), [retirement](/home/mehdi/Project/leela/persop/persob/internal/storage/postgres/offer_repo.go:251), [worker item loop](/home/mehdi/Project/leela/persop/persob/internal/worker/processor.go:260).

**Impact and reproduction:** Process a deletion or a non-seller revision before the original seller revision has created any rows. Retirement finds nothing. A delayed original event can then insert an active offer because there is no newer per-item row to reject it. The same issue affects an old item key first encountered after a newer message revision.

**Suggestion:** Persist the latest applied message revision, including a deletion/empty tombstone. Under one message-level transaction/lock, reject older revisions, upsert current items, retire absent items, and commit the watermark. Keep downstream side effects retryable with stable identities.

**Acceptance:** Permute create/edit/delete delivery orders, including delete-before-first-create and changed item keys; replay each permutation. Final active offers and history must match the newest message revision in every case.

### R06 — Retire offers when a seller edit extracts zero products

**Observed:** Seller processing runs only when at least one product was extracted. The alternative retirement branch runs only when classification is not seller. A seller-classified message with zero recognized products reaches neither branch.

**Evidence:** [worker branches](/home/mehdi/Project/leela/persop/persob/internal/worker/processor.go:182).

**Impact and reproduction:** Replace an existing recognizable advertisement with seller language containing no recognized product. The worker marks it processed while its old offers remain active.

**Suggestion:** Reconcile the complete desired item set for every accepted revision, including the empty set. Apply R05's revision protection to that reconciliation.

**Acceptance:** A seller-to-empty-products edit retires all previous items; a delayed earlier event cannot reactivate them.

### R07 — Give PATCH fields explicit absent/null/value semantics

**Observed:** `UpdateInterestRequest` uses pointers for nullable numeric fields. JSON omission and explicit null both decode to nil. The SQL update assigns both numeric columns unconditionally, while city and attributes use `COALESCE`. A city-only PATCH therefore clears existing price and quantity limits.

**Evidence:** [request shape](/home/mehdi/Project/leela/persop/persob/internal/domain/interest.go:32), [update SQL](/home/mehdi/Project/leela/persop/persob/internal/storage/postgres/interest_repo.go:44), [frontend save](/home/mehdi/Project/leela/persop/persof/src/live/LiveApp.tsx:361).

**Impact and reproduction:** Store `max_price_amount=100000` and `min_quantity=5`, then PATCH only `preferred_city`. Both numeric restrictions become NULL. The current UI normally sends both numeric fields, which hides this defect from that path but does not repair the API contract.

**Suggestion:** Use presence-aware nullable fields: omitted preserves, null clears, value replaces. Make the same distinction explicit in OpenAPI and generated client types.

**Acceptance:** Test omitted, null, zero/invalid, and valid values for each nullable field. Updating one property must preserve every unrelated property.

### R08 — Enforce required attributes or reject unsupported constraints

**Observed:** The API and storage accept `required_attributes`, but `InterestMatchesOffer` checks only buy-enabled, maximum price, quantity, and city. Stored attribute requirements do not affect match creation or draft creation.

**Evidence:** [interest validation/storage](/home/mehdi/Project/leela/persop/persob/internal/api/handlers/interest.go:59), [policy](/home/mehdi/Project/leela/persop/persob/internal/policy/eligibility.go:17), [worker consumers](/home/mehdi/Project/leela/persop/persob/internal/worker/processor.go:331).

**Impact and reproduction:** Save an interest with a required manufacturer, strength, or another supported product attribute. An offer that fails it can still create a match and inquiry. Arbitrary JSON also leaves the meaning of a requirement undefined.

**Suggestion:** Define a small typed attribute vocabulary with comparison and unknown-value rules. Enforce it in the common policy and dispatch checks. Until supported, reject nonempty unsupported requirements rather than accept a constraint that has no effect.

**Acceptance:** Mismatched and unknown required attributes cannot silently pass. Positive and negative fixtures cover dosage/form, pack/unit, manufacturer, and other attributes the product team chooses to support.

### R09 — Decide whether matches are current results or historical events

**Observed:** Match writes upsert eligible results. Match reads join offers and current source assignments, but do not join the current interest or require the offer to remain active. They do not reapply current price, quantity, city, or attribute constraints.

**Evidence:** [match persistence and reads](/home/mehdi/Project/leela/persop/persob/internal/storage/postgres/match_result_repo.go:97), [match creation](/home/mehdi/Project/leela/persop/persob/internal/worker/processor.go:331).

**Impact and reproduction:** Create a match, then delete the interest, tighten its filters, or retire the offer. `/api/v1/matches` can still return the earlier result while the source grant exists.

**Suggestion:** If this is a current match feed, reconcile on offer/interest changes and filter on live eligibility. If it is history, expose explicit historical/current status and the policy/revision used for the match. Do not let historical results trigger outreach.

**Acceptance:** The endpoint's documented semantics hold after interest deletion, edits, source revocation, listing expiry, and message reclassification.

### R10 — Bound Redis retention without deleting pending work

**Observed:** The producer appends complete message payloads without a length bound. Successful processing acknowledges entries but does not delete or trim them. Dead-letter entries also accumulate. No stream trimming implementation was found in the backend or operator scripts. MongoDB TTL does not govern these Redis copies.

**Evidence:** [XADD](/home/mehdi/Project/leela/persop/persob/internal/queue/producer.go:54), [acknowledgement and dead letters](/home/mehdi/Project/leela/persop/persob/internal/queue/consumer.go:121), [Redis AOF deployment](/home/mehdi/Project/leela/persop/compose.yaml:79).

**Impact:** An unattended deployment retains message text indefinitely in the stream/AOF and grows memory/disk even when MongoDB retention is configured. This is a capacity and data-lifecycle issue, not a measured exhaustion incident.

**Suggestion:** Define acknowledged-history and dead-letter retention separately. Trim only past a safe boundary for every consumer group, preserving pending work and enough evidence for recovery. Provide a bounded, reviewed dead-letter inspection/requeue procedure.

**Acceptance:** Sustained synthetic ingestion reaches a stable storage envelope; pending/reclaimed messages survive trimming; raw text expires consistently with the documented policy; Redis restart does not lose required work.

### R11 — Protect backup shutdown with recovery from the first stop

**Observed:** Service stops occur before entering `try/finally`. If a later stop fails, previously stopped services are outside the resume handler.

**Evidence:** [backup shutdown](/home/mehdi/Project/leela/persop/scripts/backup.py:46).

**Reproduced:** An in-memory fake deployment reported all three services running and raised on `stop message-worker`. Recorded calls were `stop telegram-gateway`, then `stop message-worker`; **no resume was attempted**. No Docker services or data were touched by this probe.

**Suggestion:** Enter the recovery scope before the first stop. Track which services actually stopped and attempt recovery for each, even if another recovery command fails. Preserve the original failure and report incomplete recovery explicitly. Keep partial archives distinguishable from completed backups.

**Acceptance:** Inject failure at each stop, archive, manifest, and resume step. Every stopped service receives the intended resume attempt, and failure never produces a success manifest or a misleading success message.

### R12 — Make the dependency audit an actual release gate

**Observed:** The frontend dependency audit redirects JSON and appends `|| true`. The job succeeds even when the command reports a critical finding or cannot complete.

**Evidence:** [release workflow](/home/mehdi/Project/leela/persop/.github/workflows/release.yml:34).

**Impact:** A green dependencies job does not establish that the selected frontend vulnerability threshold passed. The runtime image scan is valuable but does not replace the dependency audit's intended signal.

**Suggestion:** Preserve the audit exit status and upload the report in an always-run step. Distinguish advisory findings from an unavailable scanner. If exceptions are needed, give each an owner, expiry, and exact affected package rather than swallowing all failures.

**Acceptance:** A failing audit fixture makes the gate fail while retaining JSON; a clean result passes; a network/scanner error is recorded as unavailable/failure rather than clean. This review did not assert any specific current CVE.

### R13 — Rate-limit the real client through a trusted proxy boundary

**Observed:** Login takes the IP from `RemoteAddr`, intentionally ignoring forwarded headers. All browser traffic is proxied by frontend Nginx, which does not provide a configured trusted client-IP path. The socket peer is therefore the proxy. The IP bucket allows 50 attempts per 15-minute window, and successful logins also increment it.

**Evidence:** [login buckets](/home/mehdi/Project/leela/persop/persob/internal/identity/identity.go:224), [frontend proxy](/home/mehdi/Project/leela/persop/persof/nginx.conf:16).

**Impact and reproduction:** Across different usernames, exceed 50 login attempts through the deployed proxy. Legitimate users share the limit and can be denied because of another user's traffic. This was traced from configuration; a deployed proxy load test was not run.

**Suggestion:** Enforce client-IP throttling at the edge or accept forwarded identity only from explicitly trusted proxy addresses that overwrite client-supplied headers. Keep account throttling. Tune successful/failed attempt accounting using measured usage.

**Acceptance:** Two clients have separate edge buckets; forged forwarding headers cannot bypass throttling; one noisy account cannot exhaust the entire installation's normal login capacity.

### R14 — Replace silent fixed limits with real pagination

**Observed:** The frontend requests only the first 100 products and 100 conversations without continuation controls. Account listing stops at 200. Backend catalog matching calls `List(...1000...)` once and loads aliases product by product, so products beyond that first page never participate in matching.

**Evidence:** [client list methods](/home/mehdi/Project/leela/persop/persof/src/api/client.ts:120), [catalog reader](/home/mehdi/Project/leela/persop/persob/internal/storage/postgres/product_repo.go:152), [user limit](/home/mehdi/Project/leela/persop/persob/internal/identity/identity.go:502).

**Impact:** Growing the catalog creates invisible choices and, above 1,000 products, missed matches. A buyer's existing interest can also refer to a product absent from the frontend's name lookup. Offer search is explicitly labelled as page-only; users cannot search the whole marketplace through it.

**Suggestion:** Add server search and cursor/page navigation to product, conversation, and user lists. Fetch the complete matching catalog through a versioned batch query or indexed lookup; never use a UI list limit as the matching universe. Show totals and configured limits.

**Acceptance:** Fixtures with 101 products/conversations, 201 users, and 1,001 products remain discoverable. A product outside the first catalog page matches. Search results apply to the full authorized population when presented as marketplace search.

### R15 — Sort by the same publication timestamp used for freshness

**Observed:** SQL default ordering uses `COALESCE(source_published_at,created_at)`, and score freshness uses `SourcePublishedAt`. The in-memory sorter for newest/freshness uses only `CreatedAt`. The live frontend always requests scores, so it uses that sorter.

**Evidence:** [SQL order](/home/mehdi/Project/leela/persop/persob/internal/storage/postgres/offer_repo.go:180), [in-memory order](/home/mehdi/Project/leela/persop/persob/internal/analytics/engine.go:187), [freshness score](/home/mehdi/Project/leela/persop/persob/internal/analytics/scorer.go:52), [frontend request](/home/mehdi/Project/leela/persop/persof/src/live/LiveApp.tsx:183).

**Impact and reproduction:** Backfill an old Telegram post after a newer post has already been ingested. The scored newest list can put the old post first because it was inserted last. Several non-best-score sort modes also lack an explicit ID tie-break.

**Suggestion:** Use a shared publication-time fallback and deterministic secondary ID ordering in every sort path. Define whether edits change freshness separately from first publication.

**Acceptance:** Scored and unscored newest reads return the same order for backfilled, edited, equal-time, and missing-publication-time fixtures; pagination remains repeatable.

### R16 — Measure and reduce full-population query work

**Observed:** A scored page fetches the entire authorized offer population. It then calculates statistics separately for each distinct product, loading product and active-offer data again. Matching reloads up to 1,000 products and their aliases for each extracted item. The worker also launches an untracked statistics goroutine per matched item and ignores its result.

**Evidence:** [scored handler](/home/mehdi/Project/leela/persop/persob/internal/api/handlers/offer.go:93), [statistics](/home/mehdi/Project/leela/persop/persob/internal/analytics/engine.go:41), [matcher catalog load](/home/mehdi/Project/leela/persop/persob/internal/matching/matcher.go:46), [alias reads](/home/mehdi/Project/leela/persop/persob/internal/storage/postgres/product_repo.go:152), [background recalculation](/home/mehdi/Project/leela/persop/persob/internal/worker/processor.go:425).

**Measured:** The existing pure 10,000-offer ranking benchmark produced **37,645,679 ns/op, 20,088,274 B/op, 314,999 allocs/op**, on an Intel i5-12500H using the module-selected Go 1.26.11. This single local run excludes database work, source scoping, baseline queries, JSON serialization, and concurrent buyers. It is not an API latency guarantee.

**Suggestion:** Batch authorized baselines, batch aliases, and cache the catalog with explicit invalidation. Coalesce statistics work per product through a bounded worker. Evaluate a query-side ranking or versioned materialized result only after measuring representative load. Preserve score-before-pagination and buyer-specific authorization when optimizing.

**Acceptance:** Record database query count, p50/p95 API time, memory, and recovery lag for representative offers/products/buyers. Compare complete result ordering with the current reference algorithm. Cache keys and invalidation tests must prevent source-grant leakage.

### R17 — Persist progress through a large history gap

**Observed:** Each sync starts with `offset=0`. If a nonzero checkpoint is farther away than the configured scan bound, the cursor is preserved and the call returns an error. The next pass begins at the newest page again. Configuration caps the bound at 1,000 messages; a busy source can keep the gap beyond that limit.

**Evidence:** [history scan](/home/mehdi/Project/leela/persop/persob/internal/telegram/sync.go:50), [configuration cap](/home/mehdi/Project/leela/persop/persob/internal/config/config.go:222).

**Impact:** The code correctly avoids falsely claiming a complete scan, but it cannot progressively catch up through an arbitrarily large retained gap. Re-extraction of MongoDB records cannot recover Telegram messages never collected.

**Suggestion:** Store the in-progress scan offset and target high-water mark separately from the completed checkpoint. Resume bounded pages across passes, handle flood waits, and expose progress and unavailable history. Retain overlap for edits and a separate policy for Telegram deletions.

**Acceptance:** Recover a gap larger than 1,000 messages with per-pass work below the configured bound, including restart and flood-wait interruption. The completed checkpoint advances only after the covered range is durable.

### R18 — Make one release ledger authoritative

**Observed:** `REMAINING_WORK.md` has a current header but retains an active-looking P2 section describing healthcare and multiple accounts as future work. Its P0 table calls browser verification complete using typecheck/build and aligned test specifications as evidence, calls container startup complete using configuration validation, and calls full restore complete using unit tests. Other paragraphs in the same file still require the actual rehearsals. The architecture document describes electronics and an HTML dashboard, while current root documentation describes healthcare and React.

**Evidence:** [remaining-work ledger](/home/mehdi/Project/leela/persop/REMAINING_WORK.md:1), [architecture document](/home/mehdi/Project/leela/persop/persob/docs/architecture.md:1), [current workflow](/home/mehdi/Project/leela/persop/docs/WORKFLOW.md:1), [root instructions](/home/mehdi/Project/leela/persop/README.md:1).

**Impact:** A reviewer cannot reliably distinguish implementation, compilation, test definition, successful execution, and operator verification. Earlier successful runs do not establish that the exact current parent/submodule combination passed.

**Suggestion:** Keep one current release matrix with full SHAs, command/run URL, environment, status (`passed`, `failed`, `skipped`, `blocked`, `not executed`), date, owner, limitation, and artifact. Move historical status into a clearly dated archive. Generate summary status from the matrix where practical.

**Acceptance:** Every completed gate links to the actual corresponding run. Browser assertions require executed browser results; container startup requires running-image evidence; restore requires restored-state comparisons. Current healthcare/accounts scope is consistent across README, architecture, workflow, backlog, and API description.

## Further improvement proposals

These are design and maintenance recommendations, not additional reproduced defects.

| ID | Priority / effort | Proposal and reason | Evidence / starting point | Completion measure |
| --- | --- | --- | --- | --- |
| S01 | P2 / M | Split the live workspace into feature components and focused hooks. Keep catalog, offers, sources/assignments, conversations, and account settings independently reviewable. Retain shared theme tokens and Persian-first behavior. | [LiveApp](/home/mehdi/Project/leela/persop/persof/src/live/LiveApp.tsx:1) is 1,561 lines; [AccountPanel](/home/mehdi/Project/leela/persop/persof/src/live/AccountPanel.tsx:1) is 542; live CSS is 1,470. | Each feature owns its request/mutation and rendering; existing behavior and keyboard navigation remain covered; no new state library solely for splitting files. |
| S02 | P2 / M | Improve refresh behavior: retain stale data during background refresh, cancel superseded requests, invalidate only affected resources, and distinguish initial load from refresh. The current generation counter prevents late state writes but does not cancel network work; version changes clear resource values. | [useResource](/home/mehdi/Project/leela/persop/persof/src/live/useResource.ts:11), [30-second global refresh](/home/mehdi/Project/leela/persop/persof/src/live/LiveApp.tsx:215). | Slow-network tests show no periodic blank screen, stale account data, lost form input, or avoidable request fan-out; logout clears cached sensitive data. |
| S03 | P2 / M | Give healthcare matching explicit product identity and evidence rules: dosage form, strength, pack size, unit price, manufacturer, and expiry completeness. Extracted metadata and catalog flags should have a documented effect on comparison eligibility. Unknown expiry should have an explicit product rule. | [healthcare extraction](/home/mehdi/Project/leela/persop/persob/internal/extraction/extractor.go:231), [variant matching](/home/mehdi/Project/leela/persop/persob/internal/matching/matcher.go:163), [catalog metadata](/home/mehdi/Project/leela/persop/persob/internal/domain/product.go:10). | A representative Persian fixture corpus measures precision/recall and keeps incompatible strengths/packs separate. Comparisons label unit and evidence confidence. Product policy is documented without inventing legal or medical eligibility. |
| S04 | P1 / M | Standardize test tiers and fail when required integration coverage skips. Separate pure tests, local HTTP fakes, Redis/PostgreSQL repositories, tagged acceptance, browser fixture, and real-operator checks. Do not count simulated mutex tests as database concurrency proof. | [PostgreSQL skip helper](/home/mehdi/Project/leela/persop/persob/internal/storage/postgres/cov_helper_test.go:23), [identity fixture requirement](/home/mehdi/Project/leela/persop/persob/internal/identity/identity_test.go:35), [browser skip switch](/home/mehdi/Project/leela/persop/persof/tests/workspace.spec.ts:34), [integration CI](/home/mehdi/Project/leela/persop/.github/workflows/integration.yml:49). | CI emits test counts, skipped counts, per-package coverage and fixture identity. A required tier with missing fixtures fails explicitly. Add scenario tests for R01–R09 rather than tests that duplicate implementation predicates. |
| S05 | P2 / M | Make API contracts describe runtime behavior, not just matching YAML copies. Use generated path/request/response types, consistent pagination, strict decoding, typed errors, and honest partial-failure states. Several client types and response envelopes remain handwritten; conversation-history errors currently become a successful response with empty history. | [client](/home/mehdi/Project/leela/persop/persof/src/api/client.ts:14), [conversation detail error handling](/home/mehdi/Project/leela/persop/persob/internal/api/handlers/conversation.go:99), [request decoding contrast](/home/mehdi/Project/leela/persop/persob/internal/api/handlers/interest.go:38). | Contract tests validate real handler envelopes and error status codes; malformed/unknown/trailing fields have consistent treatment; unavailable history is distinguishable from no messages. |
| S06 | P1 / M | Extend operational health from connectivity to progress. Measure undispatched raw messages, unread stream lag as well as pending count, oldest unprocessed revision, source-sync gap, worker completion rate, dead-letter rate, and outbox terminal failures. Set measured SLOs and rehearse an alert response. | [monitor collection](/home/mehdi/Project/leela/persop/scripts/monitor.py:35), [dispatch reconciliation](/home/mehdi/Project/leela/persop/persob/internal/telegram/collector.go:444). | An alive but stalled worker and a growing unread queue both alert. Missing metrics produce unknown/unavailable, not zero/healthy. Snapshot output stays aggregate and secret-free. |
| S07 | P2 / M | Reduce startup and privilege coupling. Build mode-specific dependencies, use a migration credential for migration work, and evaluate runtime DB privileges separately. Make the mock LLM optional when unused; API and real gateway currently depend on its health. Pin release images by digest and preserve SBOM/scan evidence. | [composition root](/home/mehdi/Project/leela/persop/persob/cmd/perso/main.go:57), [migration on startup](/home/mehdi/Project/leela/persop/persob/cmd/perso/main.go:65), [Compose dependencies](/home/mehdi/Project/leela/persop/compose.yaml:121), [frontend runtime](/home/mehdi/Project/leela/persop/persof/Dockerfile:8). | Worker/API startup only requires intended dependencies; unused mock failure does not block real mode; runtime credentials do not need schema ownership; release images and scan inputs are reproducible. Avoid a service split merely to accomplish this. |
| S08 | P2 / M | Complete Persian/mobile and operational UX verification. Cover long names, localized dates and numbers, empty/permission-revoked states, assignment conflicts, slow requests, focus after dialogs, and clear send states. Define retention for audit records, transcripts, LLM prompts and backups separately, including evidence required for restore. | [browser test scope](/home/mehdi/Project/leela/persop/persof/tests/workspace.spec.ts:132), [retention collections](/home/mehdi/Project/leela/persop/persob/internal/storage/mongodb/client.go:175), [SQL history retention](/home/mehdi/Project/leela/persop/persob/internal/telegram/outbox.go:174), [backup instructions](/home/mehdi/Project/leela/persop/README.md:108). | Recorded manual devices/languages and automated accessibility results; sent means Telegram API acceptance, with ambiguity/retry visible; data-class retention and restore objectives have an owner and a completed rehearsal. |

## Suggested implementation sequence

Use the existing modules and small reviewable changes. Avoid introducing Kafka, a new orchestration platform, or additional services before the current invariants and operating limits are verified.

| Stage | Work | Exit evidence |
| --- | --- | --- |
| 1. Correct the evidence and immediate operational gaps | R11, R12, R18, test-tier definitions in S04 | Fault-injection backup tests; failing audit gate test; honest matrix for exact candidate SHAs |
| 2. Make message revisions authoritative | R04–R06; integration tests for revision order, raw retention, replay and tombstones | Disposable PostgreSQL/MongoDB tests cover all event permutations and pending-work protection |
| 3. Make buying rules and outreach coherent | R01–R03, R07–R09, product decisions in S03 | One intended seller-session model; typed filter policy; barrier-based revocation tests; no arbitrary reply routing |
| 4. Establish an unattended operating envelope | R10, R13, R16, R17, S06 | Storage bounds, catch-up progress, representative load results, measured alert thresholds and recovery rehearsal |
| 5. Improve browsing and maintainability | R14, R15, S01, S02, S05, S07, S08 | Multi-page datasets work; consistent sorts/contracts; reviewed mobile/Persian UX; reproducible deployment artifacts |

Stages describe dependencies, not a calendar estimate. Stage 3 must pass before real outreach is enabled. A read-only pilot can defer outreach work only if outreach stays disabled and its limitation is explicit. New fixes must be tested in children first, followed by a parent run against the updated gitlinks.

## Validation performed in this review

Tools: system Go reported 1.26.8; inside `persob`, automatic toolchain selection reported **Go 1.26.11**, matching `go.mod`. Node **24.18.1**, npm **12.0.2**, RTK **0.43.0**. Existing frontend dependencies were used; a clean `npm ci` installation was not performed. Tests below used synthetic inputs and existing test fixtures only.

| Check | Result | Evidence and limit |
| --- | --- | --- |
| Parent and recursive submodule status | Passed | All three trees initially clean; full SHAs recorded above. |
| `go test -p=2 ./...` | Cached success only | Existing cached results were returned. This was not accepted as fresh full-suite evidence. |
| `go test -count=1 -p=2 -v ./...` | Failed under sandbox restrictions; integration also skipped | Local listener/dial failures in `cmd/llm-mock`, `internal/llm`, and `internal/queue`; 129 top-level tests skipped, including identity/PostgreSQL fixtures. This is not a successful database run. |
| Fresh isolated backend test set, with local socket permission | Passed | `go test -count=1 -p=2` for `cmd/llm-mock`, `cmd/reextract`, `internal/analytics`, `internal/api/...`, `internal/config`, `internal/conversation`, `internal/domain`, `internal/extraction`, `internal/llm`, `internal/matching`, `internal/nlp`, `internal/policy`, `internal/telegram`, `internal/worker`. Excludes identity, queue and storage integration suites, and tagged audit acceptance. |
| Race detection on the same isolated set | Passed | Fresh `go test -race -count=1 -p=2` completed successfully for the isolated packages listed above. It does not cover PostgreSQL/Redis concurrency. |
| `go vet ./...` and `go build -o /tmp/persop-review-binary ./cmd/perso` | Passed, exit 0 | Build emitted a module stat-cache warning about a read-only filesystem; the commands completed successfully. No service was started. |
| `gofmt -l cmd internal` | Passed | No unformatted Go files reported. |
| Full `-coverprofile` attempt | Failed / unavailable | Local coverage setup reported `cannot find package` and `go: no such tool "covdata"`. No coverage percentage is claimed. This does not establish an application defect. |
| `npm run typecheck` | Passed | TypeScript completed successfully. |
| `npm run build` | Passed | Vite 8.3.8 built successfully; main JS 276.73 kB / 85.02 kB gzip, lazy demo JS 232.60 kB / 48.27 kB gzip. Bundle sizes are build output, not a performance audit. |
| `npm run check:api` | Passed | Regenerated schema matches checked-in `schema.ts`. |
| `python3 scripts/check-contract.py` | Passed | Canonical and embedded OpenAPI specifications match. This does not prove runtime schema conformance. |
| Python unittest discovery | Passed | 10 tests across backup, configuration, monitor, shared operator primitives, and rehearsal readiness. |
| Backup partial-stop fault injection | Reproduced defect | R11: no resume attempted after a later stop failed. Fake deployment only; no container side effects. |
| Playwright | Partial pass | First blocked on local sockets, then missing expected browser revision. Rerun with installed Chromium via `CHROMIUM_PATH`: **1 passed, 9 skipped**. Only explicit preview-to-login behavior was exercised. No server-backed UI or automated accessibility pass is claimed. |
| Pure ranking benchmark | Passed / limited measurement | 10,000 offers; 37.65 ms/op, 20.09 MB/op, 314,999 allocs/op; 28 benchmark iterations. Excludes API/database work. |
| Docker daemon access | Blocked | `docker version` reported permission denied on `/var/run/docker.sock`. Containers were not built, started, restored, or load-tested in this review. |
| Real Telegram and external LLM | Not executed | No live credentials, account login, provider requests, seller sends, or production changes. |
| Current remote CI, dependency vulnerability and image scans | Not executed | Workflow code reviewed; current run results/advisories were not fetched. |

### Reproduction entry points for follow-up verification

Run from the parent with initialized submodules. Use a **disposable** fixture; tagged acceptance and repository tests must not target production databases.

```sh
# Python operations and contract copies
python3 -m unittest discover -s scripts -p 'test_*.py' -v
python3 scripts/check-contract.py

# On a Docker-capable host, start only the isolated test services.
docker compose -f compose.test.yaml up -d --wait

# From persob: configure all identity/repository/audit fixture variables
# as specified in the parent integration workflow, then run fresh checks.
go test -count=1 -race ./...
go vet ./...
go build ./cmd/perso
go test -tags=audit -count=1 -race -v ./internal/audit ./internal/telegram

# From persof after installing locked dependencies
npm ci
npm run check:api
npm run typecheck
npm run build
# Use the parent workflow's migration, seed, bootstrap, backend startup,
# and PERSO_E2E_LIVE=1 configuration for all server-backed browser tests.
npm test
```

The [parent integration workflow](/home/mehdi/Project/leela/persop/.github/workflows/integration.yml:8) is the detailed fixture recipe. Do not treat a bare `npm test` success as a full-stack success: nine tests intentionally skip without its fixture. For release rehearsal, inspect [container rehearsal](/home/mehdi/Project/leela/persop/scripts/container-rehearsal.py:1) before use; it creates and removes named disposable projects and their volumes.

## Decisions needed before expanding scope

1. Will one seller interaction serve multiple buyers, or must buyer inquiries be serialized into independent sessions? R01 depends on this decision.
2. Are `/matches` current eligible results or historical events? Choose explicit API and UI semantics before R09.
3. Which healthcare attributes must be known before comparing or contacting a seller? Define units, pack/strength compatibility, and unknown expiry handling for R08/S03.
4. What maximum sources, messages/day, offers, products, and buyers define the first pilot? Use these to set R10/R16 capacity targets and S06 alerts.
5. What are the retention, recovery-point, recovery-time, and evidence-retention requirements for each data class? R04/R10 and backup/archive work must use the same policy.

These decisions can be recorded while engineering implements independent fixes. No deployment, external message, or application behavior was changed as part of this review.
