# Current architecture

Source baseline and scope in [13-ASTRA-HANDOFF.md](13-ASTRA-HANDOFF.md). Evidence IDs resolve in [11-EVIDENCE-REGISTER.md](11-EVIDENCE-REGISTER.md). Arrows describe wiring at the pins. Runtime evidence is scoped in [08-VALIDATION-REPORT.md](08-VALIDATION-REPORT.md).

## Stack and process boundaries

| Component and entry | Responsibilities, dependencies and wiring | Current use |
|---|---|---|
| Parent `compose.yaml`, `Makefile` | Owns three repositories' integration. Builds child API/gateway/worker, Nginx UI and optional OpenAI-compatible mock. PostgreSQL 16, MongoDB 7, Redis 7 with passwords and named volumes. Base exposes the frontend on host loopback; HTTPS override adds Caddy. | Primary deployment definition. Demo override has seed data and mock Telegram. Test override has only disposable stores. |
| Go `persob/cmd/perso/main.go` | Go 1.26.11, chi 5.5.0, gotd 0.166.0, pgx 5.13.0, go-redis 9.23.0, Mongo driver 1.17.10. CLI dispatches `api`, `worker`, `gateway`/`collector`, `all`, `migrate`, `bootstrap-admin`, `login`, `login-qr`, `telegram-proxy-relay`. | Compose uses separate commands from one binary. Signal and errgroup context coordinate shutdown. Networked service commands connect to PostgreSQL, run embedded migrations, then connect MongoDB/Redis, initialize indexes/retention and ensure the consumer group. API bootstraps identity; login/proxy modes precede data initialization. |
| Go API `internal/api`, `internal/identity` | JSON REST under `/api/v1`, health/ready/OpenAPI. Cookie, CSRF, origin checks, role and source scope. Users, catalog, interests, source assignments, crawl lifecycle, offers and analytics, seller intake views/actions. Internal token-authenticated gateway client resolves source and gets status. | Live UI uses relative HTTP via Nginx. Machine token limited to operations status. Public health/spec handlers and same-origin proxy configuration are separate. |
| React `persof/src/main.tsx` → `App.tsx` | React 19/Vite 8/TS 5.9/Tailwind 4, Node >=24 <25. Live bilingual healthcare workspace, hash navigation, request wrapper with session cookie/CSRF, role-conditioned account/source/conversation actions, filters and comparisons. Explicit `?mode=demo` lazy-loads separate fixtures. | Live entry relies on API. `src/pages`, `src/data/mockData.ts` chiefly support fixture UI. Backend `persob/web/` is legacy, outside parent routing. |
| Telegram gateway `internal/telegram` | Single encrypted user MTProto session, optional SOCKS5 or Unix relay, source resolver, updates, bounded history/crawl, dispatch reconciliation and optional outbound. Owns connected client and token-protected internal HTTP. | Connected production code, live operation unverified. Mock path supports synthetic message, history and outbound transport. |
| `internal/queue` and `internal/worker` | Redis Streams consumer group/ACK, stale claim, bounded retry/dead-letter. Worker reads revision payload or legacy raw-message reference, normalizes/extracts via NLP, optionally enriches, persists offers/matches, creates drafts and schedules aggregate calculation. | Connected. Redis queue differs from PostgreSQL outbound send queue. |
| `internal/matching`, `policy`, `analytics` | Healthcare catalog aliases/attributes and dosage/variant matching; interest eligibility; rank, confidence/price factors, comparable-unit analytics. Inputs are extracted listings and buyer interests; API exposes results scoped to visible offers. | Connected worker/API. It supports decision review and comparison; no autonomous offer selection or buyer commitment. |
| `internal/conversation` plus PostgreSQL repository | State transition, approval/consent, bounded deterministic questions, typed extraction, receipts and outgoing intents. | Connected from worker, gateway and API. Default outbound switch is off. Provider fields and older Mongo history code exist alongside real SQL-first path. |
| `cmd/llm-mock`, `cmd/reextract` | Standalone local bearer-capable HTTP mock and operator deterministic historical reprocessing CLI. Reextract cursor over Mongo received time/chat/message, read-only scan versus explicit enqueue, which sends retained raw messages through the normal worker. | Optional/profiled mock; reextract is manual and absent from default startup. |
| Parent `scripts/`, CI, `docker/` | Env setup/preflight, backup/restore (includes encrypted session volume), smoke/rehearsal and aggregate monitoring; schema contract check, GitHub integration/release workflows, demo seeds/init, optional HTTPS Caddy. | Tools and workflows, not online app services. JSON slog, health checks, queue metrics and script outputs are present; no deployed trace collector or metrics alerting stack found. |

## 1. High-level

```mermaid
flowchart TD
  Browser["Live React workspace"] --> Edge["Nginx and optional Caddy"]
  Edge --> API["Go API and identity"]
  API --> PG["PostgreSQL"]
  API --> Raw["MongoDB"]
  API --> GW["Telegram gateway"]
  Telegram["Telegram MTProto"] <--> GW
  GW --> PG
  GW --> Raw
  GW --> Stream["Redis Streams"]
  Stream --> Worker["Message worker"]
  Worker --> Raw
  Worker --> PG
  Worker -. permitted enrichment .-> Model["Gemini or OpenAI-compatible"]
```

## 2. Telegram ingestion

```mermaid
flowchart TD
  Admin["Admin source resolution and assignment"] --> Gate["Authorized gateway session"]
  Gate --> Live["New or edited updates"]
  Gate --> History["Bounded history or date crawl"]
  Live --> Class{"Private chat?"}
  Class -->|yes| Inbound["Seller reply path"]
  Class -->|no| Source["Registered peer or legacy watch check"]
  History --> Source
  Gate --> Delete["Channel delete handler"]
  Source --> Adapt["Peer adapter and provenance"]
  Adapt --> Mongo["Revision-aware raw upsert"]
  Delete --> Mongo
  Mongo --> Redis["Publish or retry dispatch"]
  Redis --> Work["Worker or dead-letter"]
```

| Telegram capability | MTProto possibility | Implementation and local evidence |
|---|---|---|
| Account, authorization, credentials | User API ID/hash, phone code, 2FA and QR session authorization. Private data access follows the account. | CLI code/2FA and QR in `login*.go`; AES-GCM session storage, lock and restricted-mode file writes in `session.go`; one configured account per deployment. Production config requires the session key, mount limited to gateway. Session/auth helper coverage is distinct from live login. EVD-005, EVD-009. |
| Sources and historical reads | Accessible peers can expose history; invite metadata does not grant access. | Resolve username/invite and inspect flags; no automatic join found. Normalized registry, legacy fallback, basic group/supergroup/forum/channel/optional linked-discussion adapters. 30s scans and explicitly dated admins' crawl jobs support history with state/progress/cursors. Filtered by exact source for visibility and external processing. EVD-005–008, EVD-020. |
| Live, edits and deletes | Telegram supports live events plus difference recovery. | Direct dispatcher for new and edit callbacks and channel deletes. No basic-group/private delete handler found. Private edits reach seller handler through the same path, no edit-specific receipt semantics. Topic/reply and linkage only where adapter/entity data provides it. EVD-005–007, EVD-022. |
| Seller identity and media | Peer and sender may differ; broadcasts can hide individual author. Media can be retrieved via API with access. | Extract sender ID/name/type from available entities; cache user access hashes. Media is metadata, with no download/OCR/transcription. A broadcast without a usable User peer cannot reliably become a private seller destination. EVD-006, EVD-010, EVD-022. |
| Tolerating downtime and duplicates | Protocol sequencing and difference APIs can fill gaps, subject to server bounds. | gotd client owns client lifecycle; code has dispatch retries, bounded periodic history, independent live/history cursors, dated crawl and revision-aware queue. No application-managed PTS/difference reconciliation wired; deletions while down may not be recovered. Partial-page boundary defect described in TG-001. EVD-005–008, EVD-021. |
| Flood waits and outgoing | RPC errors can specify flood delay. Send needs authorized known peer and access hash. | History/crawl handle waits, with bounded retry paths; outbox rechecks approval, access, source assignment and opt-out, quiet hours and configured cadence. Stable random ID, failed-send retry and max three attempts. No live dispatch performed. EVD-008, EVD-010. |

Secondary protocol references are [user authorization](https://core.telegram.org/api/auth), [history](https://core.telegram.org/method/messages.getHistory), [update sequencing](https://core.telegram.org/api/updates), [channel differences](https://core.telegram.org/method/updates.getChannelDifference), [Telegram API terms](https://core.telegram.org/api/terms) and [gotd v0.166.0](https://pkg.go.dev/github.com/gotd/td@v0.166.0/telegram). The protocol descriptions establish limits and available operations. The repository observations establish app wiring.

## 3. AI decision-making

```mermaid
flowchart TD
  Message["Untrusted marketplace message"] --> Rules["Deterministic classification and extraction"]
  Message --> Permit{"LLM enabled, exact source allowed and quota available?"}
  Permit -->|yes| LLM["Structured provider extraction"]
  LLM --> Ground{"Field and evidence checks pass?"}
  Ground -->|yes| Merge["Merge with deterministic result"]
  Ground -->|no| Rules
  Permit -->|no| Rules
  Merge --> Items["Offer items and catalog match"]
  Rules --> Items
  Items --> Rank["Interest policy and scoring"]
```

| Path | Trigger, model and input | Validation, side effects and permissions |
|---|---|---|
| Deterministic extraction | Worker per message revision, also manual reextract. Persian cleanup, buy/sell rules, domain regexes/catalog, prices and locations. No model or tools. | Writes merged extraction, creates/updates/retire offers, evaluates buyer interest and draft gates. Classifier treats detected buyer posts as stored observations. |
| Optional LLM extraction | `ProcessStreamMessage` requires `LLM_ENABLED`, exact active source opt-in, message ≤6000 runes, and global DB minute quota of 30 logical requests. Gemini model defaults `gemini-2.5-flash`; OpenAI-compatible endpoint/model configurable; default compose OpenAI base points at internal mock when that provider is selected. | Source text enters prompt at `worker/processor.go:128–144`. Prompt in `llm/security.go` delimits untrusted text and asks for structured marketplace JSON. Both adapters validate types, ranges, allowed fields and verbatim evidence substrings, then conservatively merge. No function/tool calls. Failure falls back on rules once provider is called; permission/quota datastore errors cause retry. Stores raw message/response and provider name in Mongo, best effort. Both HTTP adapters return usage metadata; no durable per-request token or cost ledger or explicit price cap located. Config/network code controls timeout, bounded retries, endpoint/DNS options. |
| Seller consent and questions | Incoming private seller reply after supervised intake begins. `ConsentDecision`, templates and typed per-field parsers. | Budget counters, opt-out/cooldown, state guards and typed updates. Raw reply goes to SQL receipts; question goes to SQL outbox. No live external model call for private seller content. Gemini/OpenAI/mock question/consent interface methods are available but the production manager uses local templates and deterministic consent. |
| Missing agent behaviors | No planner, task graph, free-form owner intent parser, persistent LLM conversation memory, retrieval/vector context, model tool execution, approval-aware negotiation or transaction execution. | Persisted dialogue state belongs to intake, with no autonomous commitment capability. |

Evidence-span verification checks presence, not semantic support. No application-wide PII redaction guarantee was found on the optional provider boundary. The application records source-admin opt-in. Telegram’s current terms describe restrictions on use of platform data for AI and a possible exception requiring individualized, context-limited consent. No corresponding participant-level consent record for listing extraction was located. Applicability to this specific inference workflow needs independent review. See AI-001, SEC-002 and EVD-032. [Telegram content terms](https://telegram.org/tos/content-licensing).

## 4. Conversation management

```mermaid
flowchart TD
  Opportunity["Matched offer with missing details"] --> Draft["Buyer-owned awaiting-approval draft"]
  Draft --> Admin{"Admin and current buyer grant?"}
  Admin -->|approve| Consent["Queue disclosed seller consent request"]
  Consent --> Dispatch{"Outreach and send-time checks"}
  Dispatch -->|eligible| Seller["Seller private chat"]
  Dispatch -->|ineligible| Cancel["Cancel or defer"]
  Seller --> Route["Latest eligible-state conversation by seller ID"]
  Route --> State["Deterministic consent or answer handling"]
  State -->|follow-up| Consent
  State -->|stop or complete| Persist["Persist outcome or verified-format fields"]
  Draft -. pause or close .-> Persist
```

After consent, the same SQL outbox queues fixed questions. Pause/close, refusal and opt-out terminate or suspend the current path. The UI renders SQL queue/receipt history; the live handler does not read the passed Mongo history repository. Attribution currently lacks a seller-message-to-outbound-message/thread correlation. The buyer's grant is checked at admin approval and at outbound dispatch, while the inbound path separately routes by seller/state. See EVD-010–013.

## 5. Data storage and retrieval

```mermaid
flowchart TD
  Capture["Gateway capture"] --> Raw["Mongo raw revisions"]
  Raw --> Queue["Redis revision work"]
  Queue --> Worker["Worker extraction"]
  Worker --> Extractions["Mongo derived data"]
  Worker --> Offers["PostgreSQL offers and matches"]
  Identity["Users, sources and buyer grants"] --> Offers
  Offers --> Intake["SQL conversations, receipts and outbox"]
  Offers --> Analytics["Ranked and comparable listings"]
  Intake --> API["Authenticated API"]
  Analytics --> API
  Raw -->|scoped offer provenance| API
```

### PostgreSQL entities

All paths below are under `persob/internal/storage/postgres/`. Go models are under `persob/internal/domain/` except identity API models in `internal/identity`. Embedded migrations are run in version order and recorded in `schema_migrations`; `db.go` owns a PostgreSQL transaction/advisory lock and historical adoption behavior. SQL contains neither vector indexes nor application full-text indexes. Catalog text search uses parameterized ILIKE and normalized lookup. UI search also applies local label filtering. API queries scope offers and source evidence through buyer assignments and active registry; legacy offer ownership is retained where implemented.

| Entity | Schema, keys, indexes and lifecycle |
|---|---|
| Person/identity, workspace | `users.id` UUID, folded unique username, roles/active/password hash/preferences. `user_sessions.token_hash` PK/FK to user, indexes by user/expiry and revocation; rate-limit buckets keyed by bucket. `workspaces.id` fixed one-workspace constraint (004–005), not general tenants. |
| Telegram account, sources, groups and channel provenance | Account is runtime configuration plus an encrypted session file. `telegram_sources` UUID, owner FK, workspace/peer unique, active/status/type indexes, capabilities/peer/access hash, live checkpoint and separate history cursor, soft delete. `source_assignments` composite source/buyer relationships and buyer lookup index. `watch_sources` legacy monitored-chat fallback. `telegram_peer_cache` PK peer; `discussion_post_links` links discussion/message and original channel post. |
| Catalog and product attributes | `products.id`; normalized name, brand/model and category indexes. `product_aliases` FK products, index aliases/product, product-plus-normalized-alias unique. JSON attributes and healthcare unit/pack/expiry/prescription fields. Admin changes, matching deliberately depends on compatible catalog/aliases. |
| Purchase requirement | `interests.id`, user/product FKs and unique user/product, enabled flags, max price, min quantity, city and required attributes. API create/update/remove and source-assigned buyer lookup; free-form general requirements have no model. |
| Advertisement/offer/seller/price | `offers.id`, product/owner/source relationships and source message/item unique. Status, seller reference, price amount/currency/raw/confidence/basis, pack and condition fields; source revisions and hashes. `seller_profiles.seller_id` PK, opt-out/cooldown. `price_observations` offer/product relationships, unique offer+revision where set. `price_aggregates` indexed by product. Source link is a logical reference to Mongo; price normalization is IRR rial/toman-aware. |
| Opportunities | `offer_match_results` FK offer/user/interest/product, unique offer/user and indexes on buyer/offer/product. Derived score and attributes. Generic browse/rank continues from offers; optional match records do not define a full procurement workflow. |
| Conversations and review | `conversations` UUID, buyer/offer/product links, state, version, timestamps, approving user, consent, missing fields, collected JSON, unique draft/origin keys. Terminal state clears the draft key; `conversation_requests` links conversation/buyer/offer through the insert trigger. `inbound_receipts` key peer/message, conversation FK. `outbound_messages` UUID with conversation FK and pending status/time index. `SaveProgress` atomically writes state/receipt/offer updates/outbox under optimistic version check. No independent procurement approvals, terms, negotiated offers or purchase outcome entity. |
| Tasks, auditing and rate accounting | `source_crawls` UUID, FK source/workspace/requester, partial unique active job per source, scheduling/latest indexes, leases, attempts and cursors. `audit_logs` identity/actions/entity/time indexes; `llm_usage_buckets` time bucket quota, not a per-call ledger. Redis pending and dead-letter track pipeline jobs. No general-purpose decision/event ledger with procurement semantics. |

### MongoDB, Redis and retention

| Storage | Behavior |
|---|---|
| `telegram_messages` | Unique chat/message, source/topic/linked-post keys and received/status indexes. Latest revision via atomic upsert and hash; dispatch pending reconciled periodically. Revision queue payload contains text. Read by exact source and match of raw provenance for offer inspection. |
| `extracted_messages`, `llm_extractions` | First unique by message ID with revision-aware update and classification/date indexes. Second permits multiple records per message, indexed by ID/date, stores raw provider response and input. |
| `conversation_messages`, `conversation_events`, `processing_jobs`, `telegram_updates` | Legacy/support repositories and indexes. SQL queue/receipts are primary in live manager. Updates and jobs repos are constructed; live credit for write/replay flow requires call sites beyond construction. |
| Redis | Main JSON revision stream and dead-letter stream, consumer pending entries/in-flight heartbeat/reclaim/retry. Redis AUTH/append-only in base Compose. No cross-store transaction. |
| Lifecycle/privacy | Default retention 0 bypasses scheduling new expirations; positive settings create Mongo TTL and periodically delete eligible terminal SQL history. Pending raw messages are excluded while awaiting dispatch/processing. Already set expiry values are not removed/recomputed by changing retention. Exact-source access and session encryption exist; no scoped erasure/export workflow or cross-store retention proof found. |

Evidence EVD-014–018, EVD-021 and EVD-023. Full component paths in [10-REPOSITORY-MAP.md](10-REPOSITORY-MAP.md).

## Independent current-state amendments · authoritative where earlier descriptions differ

Use EVD-034 for the backend pin. EVD-035–045 qualify the diagrams above. User and source assignments scope reads, but policy is distributed and time-sensitive. A product/variant match and an interest decision are separate. The latter checks buy flag, capped price, minimum quantity and city only. A persisted required_attributes object is not enforced. Administrator approval is permission for intake alone. Current SQL dispatch omits listing validity and current constraint comparison.

```mermaid
flowchart TD
  A["Admin approves intake"] --> B["SQL marks awaiting consent and queues text"]
  B --> C["Dispatcher checks grants and attempts send"]
  B --> D["Seller DM can arrive before delivery"]
  D --> E{"Latest active row for FromID?"}
  E -->|Yes| F["Manager parses reply and may update shared offer"]
  E -->|No| G["Return without evaluating stop"]
  C --> H["Record sent ID or failure"]
```

The receipt protects a peer/message identity after routing. It cannot validate the selected buyer. Consent and cooldown are not atomic with all peer-level decisions. The application stores raw messages in Mongo, delivery work in Redis and decision records in SQL. Message completion lacks the dispatch revision predicate. A seller classification with no item can finish without replacing the SQL view. GET /matches is assignment-scoped but can retain old results. Gateway authorization starts sync, crawl, retention and outbox together. Service readiness does not imply coverage. These are current limitations, separate from [proposed design](05-PROPOSED-ARCHITECTURE.md).
