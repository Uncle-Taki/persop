# Feature status and Phase 1 workflow

**VERIFIED** applies to the described fixture and successful check. **IMPLEMENTED** means wired source available without sufficient execution evidence. **PARTIAL** covers a smaller capability than requested. **BROKEN** means a failure is established in code or by validation, scoped to the failure. **MISSING** means capability absent in relevant paths. **BLOCKED** means unresolved dependency/decision. **LEGACY**, **OUT OF SCOPE** and **UNKNOWN** retain their ordinary scope distinctions. No production-readiness credit follows from a local build or fixture. Evidence and exact test scope are in [11-EVIDENCE-REGISTER.md](11-EVIDENCE-REGISTER.md) and [08-VALIDATION-REPORT.md](08-VALIDATION-REPORT.md).

| ID and feature | Status | Wiring, location and evidence | Coverage, dependency and remaining work | Phase 1 |
|---|---|---|---|---|
| F-01 Live workspace and demo split | VERIFIED | React `App`/LiveApp + API client; explicit local fixtures separate. EVD-004, 028. | Typecheck, build and contract pass. Verified preview, live login and synthetic offer display. Three server-backed assertions remain red. | High |
| F-02 Identity, sessions, RBAC | VERIFIED | `identity` + chi cookie/CSRF and roles; same-origin proxy. EVD-003. | Unit and disposable DB integration tests; deployment auth and account recovery outside local evidence. | High |
| F-03 Product catalog/search | IMPLEMENTED | Admin CRUD, buyer visibility, aliases, healthcare attributes; React catalog and product picker. EVD-004, 015–017. | Depends on seeded/maintained products and variants; ILIKE plus normalized fields. Coverage in repo and browser fixtures. | High |
| F-04 Catalog-based buyer interests | IMPLEMENTED | CRUD from selected product and filters through `InterestHandler`, PostgreSQL and marketplace policy. EVD-004, 015. | Product/assignment required. Does not capture an open-ended request or start a historical matching sweep on every change. | High |
| F-05 Free-form owner request | MISSING | No text/Telegram owner intake or natural-language requirement parser. EVD-003, 014–015. | First stop for intelligent workflow. Manual interest remains a functioning entry path when configured. | High |
| F-06 Authorized source resolution and governance | IMPLEMENTED | Registry, overrides, capability check, normalized peer, admin grants, status/soft deletion. EVD-005–008, 020. | Local resolver/assignment fixtures; real account membership and exact peer accesses unverified. | High |
| F-07 MTProto CLI auth, session protection | IMPLEMENTED | Terminal code/2FA, QR, AES-GCM protected session and proxy. EVD-005, 009. | Local helpers/storage; real sign-in and multi-account lifecycle unverified. | High |
| F-08 New/edit ingestion and historical crawl | PARTIAL | Live dispatcher, registry, adapters, Mongo/Redis, bounded/dated history with lease and controls. EVD-005–008, 018, 021–022. | Synthetic pipelines and adapter coverage exist; credentialed integration remains unverified; gap clipping in F-09. | High |
| F-09 History gap/cursor accuracy | BROKEN | Partial-budget page wrongly judged as exhausted in `syncSource`. EVD-007/TG-001. | Source proof, no real account run. Date crawl separate. | High |
| F-10 Delete/reconnect coverage | PARTIAL | Channel deletes, process/client lifecycle, history/reconcile; no full delete set or app PTS catch-up. EVD-005–007, 021–022. | Test update fixtures; outage coverage conditional. | High |
| F-11 Sender identity, threads, media | PARTIAL | Adapters and entity cache; exact peer, forum/topic and discussion linkage, media metadata only. EVD-006, 010, 022. | No private seller resolution for anonymous identity or media understanding. | High |
| F-12 Persian extraction/classification | VERIFIED | `nlp`, `extraction`, worker and optional LLM; product, variant, condition, quantity, money, location, price basis. EVD-014–019. | Check deterministic fixtures, separate model-quality and real corpus calibration. | High |
| F-13 LLM extraction adapters | VERIFIED | Gemini/OpenAI-compatible, optional development mock; explicit source permission, grounding, quota and fallback. EVD-019. | Local HTTP/mock and output checks passed. Actual provider/model quality and policy compatibility unverified. | Medium |
| F-14 Deduplication and replay | PARTIAL | Mongo revision/hash, Redis retry/DLQ, SQL source/item keys and price observations; manual reextract enqueues. EVD-014, 016–018, 021, 027. | Uses separate transactions, with revision/concurrency and retention questions. Cross-post/seller product dedup is absent. | High |
| F-15 Interest matching, ranking, recommendations | PARTIAL | Catalog+variant+source grant and constraints; scores/analytics plus buyer-scoped list and comparisons. EVD-014–016, 020. | No proactive owner notification or decision explanation session; ranking and comparison exist. | High |
| F-16 Outreach approval | IMPLEMENTED | Buyer drafts, administrator grants/approval, send-time checks and seller consent disclosures. EVD-010–013, 020. | Disallowed by default; mock-only validation permitted. No binding-purchase approval policy. | High |
| F-17 Seller questions and private dialogue | PARTIAL | Deterministic consent, templates, bounded budget, opt-out, cooldown, receipt/outbox, inbox controls. EVD-010–013. | No verified real deliveries, reply identities ambiguous for shared seller. Pre-send pause/resume issue. A later offer from the same seller obtained a fresh draft after terminal closure in VAL-014. | High |
| F-18 Resume after queued pause | BROKEN | Cancelled outbox without replacement on resume. EVD-012–013, 029 / BUG-003. | Disposable probe verified the stranded consent request. | High |
| F-19 Product verification | PARTIAL | Seller self-report parser adds typed price/location/condition/manufacturer/warranty/expiry to offer. EVD-012–016. | No independent authentication, availability proof, seller reputation or authenticity validation. | High |
| F-20 Negotiation, final approval, outcome | MISSING | No policy-bounded negotiation, counteroffer, selected offer/commitment, sensitive-information approval workflow or purchase outcome. EVD-003, 012–017. | Pause/completion ends information gathering only. | High |
| F-21 Audit and lifecycle tooling | PARTIAL | Health/readiness/JSON logs, audit and retention, backup/restore/monitor/rehearsal scripts, scoped queue metrics. EVD-002–003, 017–018, 021, 023. | Python fixtures pass; Docker/retention assurance limited. No complete procurement decision ledger or in-app global emergency stop. | High |
| F-22 Legacy and disconnected pieces | LEGACY | Legacy watch source fallback, static backend UI, Mongo event/update/job APIs, provider question interface methods not called in live manager. EVD-006, 012–014, 018–019. | Legacy watch lookup is still reachable in collector; simple code existence is not evidence of integrated functionality. | Low |
| F-23 Selling, publishing, inventory, buyer discovery, transactions | OUT OF SCOPE | Some historical sell flags/data fields and classifier labels remain. No credit as Phase 1 capability. EVD-014–017. | No sales/payment action exercised. | None |
| F-24 Deployment fit and account access | UNKNOWN | Cannot infer operator account/peers/data, installed versions, worker health or policies from source. EVD-001, 009, 023, 026. | No real credentials, remote environment or live telemetry accessed. | High |

## Workflow trace

```mermaid
flowchart TD
  Owner["Owner request"] --> Missing["Free-form intake missing"]
  Owner --> Manual["Manual catalog interest"]
  Manual --> Monitor["Assigned source watch"]
  Monitor --> Detect["Ingest, deduplicate and extract"]
  Detect --> Match["Match and rank offers"]
  Match --> Compare["Buyer review and comparisons"]
  Match -->|missing fields| Approval["Admin contact approval"]
  Approval --> Intake["Consent and supervised questions"]
  Intake --> Compare
  Compare -. terminates before .-> Terms["Negotiation, purchase approval and outcome missing"]
```

| Stage | Current input → output and next connection | Status / evidence / failure |
|---|---|---|
| 1. Owner purchasing request | Owner can operate authenticated workspace. No natural-language owner input route; independent manual product picker starts F-04. | MISSING · EVD-003–004, 014–015. If manually choosing a catalog item, proceed to 2. |
| 2. Requirement creation | Product UUID and filters → `interests`; `POST /interests` or React bookmark then PATCH. Worker joins matching product and assigned source on future ingests. | IMPLEMENTED · EVD-004, 015. Unknown/missing variants or unassigned sources prevent matching. |
| 3. Telegram monitoring | Account + resolved source + enabled status → authorized MTProto callback or history request. | PARTIAL · EVD-005–009. Unjoined, paused or unsupported peer and recovery gap terminate. |
| 4. Message ingestion | Type adapter and peer identity → raw revision in Mongo → Redis stream. | VERIFIED · EVD-006, 018, 021. Stream failure can reconcile or exhaust retries. |
| 5. Ad detection | Raw text → deterministic seller/buyer/other classification, optionally provider enrichment. | VERIFIED · EVD-014, 019. Buyer/other or ambiguous content stops listing path. |
| 6. Structured extraction | Classified content → extracted products and prices per item, optional link metadata. | VERIFIED · EVD-014–019. Unmatched product yields offer without canonical product when extractable, no interest fan-out. |
| 7. Deduplication | Peer/message revision hash and source/message/item keys → canonical raw message, offer and distinct price revisions. | PARTIAL · EVD-016–018, 021, 027. Starts at ingestion, continues at offer write. Cross-source repost matching and stale status races remain. |
| 8. Requirement matching | Product + assigned source + enabled interests/constraints → match rows. | IMPLEMENTED · EVD-014–016, 020. Missing price/package/variant or changed grants can change eligibility. |
| 9. Opportunity ranking | API/dashboard query and comparable price stats → scored offer list for buyer. | IMPLEMENTED · EVD-016. Deterministic scores/median; not an auto-selection gate. |
| 10. Seller contact authorization | Matched missing-field offer → draft → administrator approval → consent prompt enqueue conditional on outreach/settings. | IMPLEMENTED · EVD-010–013. Draft may be suppressed by cooldown, opt-out or an existing active buyer/seller draft, no access hash or grant at dispatch. |
| 11. Conversation management | Incoming private reply + seller identity → current SQL conversation → typed response or queued next question. | PARTIAL · EVD-010–013. Seller-only correlation is ambiguous; pause/resume can strand first send. |
| 12. Product verification | Consenting seller responses → format-validated values update offer. | PARTIAL · EVD-012–013. Independent verification and stock proof absent. |
| 13. Negotiation | No state or policy for proposing or accepting purchase terms. | MISSING · EVD-012–013, 019. No next automated negotiation action. |
| 14. Offer comparison | Visible listing subset and price normalization → condition, city and brand analytics plus side-by-side UI review. | IMPLEMENTED · EVD-004, 016. Available independently of negotiation. |
| 15. Owner recommendation | Ranked cards, filters and comparison provide decision support. | PARTIAL · EVD-004, 016. No proactive recommendation workflow or owner notification. |
| 16. Human approval for binding action | Existing approval applies to seller-contact initiation. | MISSING · EVD-010–013. No binding action or separate approval record for terms, money or data sharing. |
| 17. Purchasing outcome tracking | Conversation state records only supervised intake. | MISSING · EVD-013, 017. No transaction or durable outcome model. |

## Independent acceptance overlay · supersedes conflicting statuses

F-04 persists custom requirements but their enforcement is BROKEN (EVD-035). F-08 also has swallowed errors (040). F-14/15 can expose stale projections (036/039). F-16 is PARTIAL for safe authorization (037). F-17 does not provide reliable opt-out while paused (038). F-19 records claims only. F-24 remains UNKNOWN. The first missing link for natural-language use is authenticated request → confirmed record. Manual product selection is a valid alternate starting point today.

| Stage above | Required exit evidence for the next stage | Work |
|---|---|---|
|1|Only owner-originated text produces a clarification or preview|B18|
|2|Confirmed product, quantities, basis and limits versioned without silent replacement|B04 B18|
|3|Authorized source has declared horizon and visible recovery state|B05 B09 B11|
|4|Every eligible event durable or explicitly quarantined before checkpoint|B10 B25|
|5|Labeled Persian sale, request and ambiguous fixtures separated|B12 B19|
|6|Per-item evidence and unit retained, no unsupported price attachment|B12 B19|
|7|Reordered revisions and tombstones converge to one visible version|B13|
|8|All hard conditions true, unknowns separated and prior offers re-evaluated|B04 B19|
|9|Only comparable current candidates ranked with reproducible tie order|B19|
|10|Exact account, peer, terms, grant and stop state checked before send|B02 B03 B05 B14|
|11|Replies bind to sent prompts once, uncertain deliveries reviewed|B01 B15 B16 B17 B24|
|12|Private evidence distinguished from seller claims and human review|B20|
|13|Only reviewed nonbinding proposals within authorized rounds|B21 B22|
|14|Scoped versioned quotes compared using common quantities and conditions|B19 B20 B22|
|15|Owner receives explanation, risks and abstention when evidence is weak|B19|
|16|A fresh, exact, single-use owner decision or no sensitive effect|B21|
|17|Owner records a dated result independently of conversation closure|B22|

Shortlist comparison can precede outreach. Quote comparison repeats after answers. No sale-side stage belongs to this workflow.
