# Proposed purchasing architecture · decision record

Status proposed, no implementation. Current state is in [01](01-CURRENT-ARCHITECTURE.md). Assumptions are one workspace, one authorized gateway account, multiple isolated buyers, an operator administrator and a buyer acting as owner of each request. No delegated spending. Unknown permissions deny effects.

## ADR 1 · retain processes, change decision boundaries

| Option | Gains and costs | Migration, MVP and maintenance |
|---|---|---|
| Keep unchanged | Lowest immediate work, preserves demo. EVD-035–041 remain blockers. | No migration. Fastest replay, no safe MVP. More duplicated checks over time. |
| Incremental change, selected | Reuse deployment, login, adapters, catalog and queue. Medium to high effort focused on message commits and authorized effects. | Add versions and scoped records, shadow compare, switch readers then writers under flags. Faster credible MVP, moderate ownership cost. |
| Replace gateway, storage or whole agent | Could consolidate stores and recovery. Loses tested Persian pipeline and adds new session and data risks. | High effort, dual run and replay reconciliation. Slowest MVP. Revisit only after measured operating cost or failed qualification. |

### 1. Logical topology

```mermaid
flowchart TD
 U["Owner and administrator UI"] --> A["Go API and identity"]
 A --> R["Requirements, reviews and inbox"]
 G["One authorized gotd gateway"] --> M["Mongo raw revisions"]
 M --> Q["Redis work and retry"]
 Q --> W["Go worker and catalog intelligence"]
 W --> S["PostgreSQL decision records"]
 R --> S
 G --> C["Conversation and negotiation workflow"]
 C --> S
 S --> P["Policy, approval and dispatch claim"]
 P --> G
 S --> O["Redacted audit, metrics and alerts"]
```

These are logical modules in the current API, gateway and worker. Only the gateway holds a session or sends. SQL owns authoritative requests, eligibility, prompts and decisions. Mongo owns retained raw evidence. Redis transports recoverable work. API reads scoped projections and exposes reviewed commands. Worker cannot send. Put orchestration in explicit transition functions called by the existing services. Do not add a general-purpose planner.

## ADR 2 · qualify gotd incrementally

[API terms](https://core.telegram.org/api/terms) §§1.4–1.5 and [content licensing](https://telegram.org/tos/content-licensing) restrict content use and AI activity. Review legitimacy of the full acquisition, aggregation and retention purpose before even rules-only collection. AI use requires separate review of the precise processing and any applicable exception. A source administrator flag does not establish continued, individual, context-specific consent or an exception. Do not assume local inference is exempt. Default to synthetic fixtures. [Spam guidance](https://telegram.org/faq_spam) makes unsolicited contact unsafe. Only expected, specifically permitted contact may enter the queue. A consent question is itself contact. Owner approval cannot override platform restrictions.

| Mechanism | Boundaries and decision |
|---|---|
| [Bot API](https://core.telegram.org/bots/api) | Token, polling or webhook, group privacy/admin and channel access determine updates. [Bot introduction](https://core.telegram.org/bots) and [FAQ](https://core.telegram.org/bots/faq) describe ordinary private initiation and visibility limits. Useful for opted-in owner notifications later. No substitute for general user history. |
| [User MTProto](https://core.telegram.org/method/messages.getHistory) with gotd | User login, authorized peers, permitted history, updates, replies, media references and private conversations subject to restrictions. Retains Go and existing CLI/session. Identity can be absent or a channel. No inferred seller. |
| [TDLib](https://core.telegram.org/tdlib) | Client with local encrypted state, update and connection management. Same account constraints. Native integration and additional local state require requalification. Fallback if gotd recovery fails agreed tests. |
| [Telethon](https://docs.telethon.dev/en/stable/) | Python MTProto client. Similar user permissions and event handling, separate session owner and runtime to operate. No requirement warrants porting. |
| [Pyrogram](https://github.com/pyrogram/pyrogram) | Python MTProto alternative. Upstream archived and unsupported. Avoid migration. |

Compare [Telegram update sequencing](https://core.telegram.org/api/updates) with [gotd updates manager](https://pkg.go.dev/github.com/gotd/td/telegram/updates). Check pinned v0.166.0 interfaces before adoption. Library availability does not wire recovery. EVD-005–010/040 show a direct dispatcher, auto scan, separate dated crawl, metadata and local session lock. VAL-009/010 exercise synthetic paths only. Actual history depth, channel identity, offline deletion, connection recovery and DM capability remain unverified.

### 2. Ingestion and marketplace intelligence

```mermaid
flowchart TD
 A["Live update or recovery page"] --> B{"Authorized peer and supported event?"}
 B -->|No| C["Skip by policy or stop on uncertainty"]
 B -->|Yes| D["Persist revision or tombstone"]
 D --> E["Advance only covered range"]
 D --> F["Dispatch recoverable work"]
 F --> G{"Classify and extract with evidence"}
 G -->|Unclear| H["Withdraw stale projection and review"]
 G -->|Resolved| I["Apply versioned item set and match intents"]
 H --> J["Commit watermark then acknowledge"]
 I --> J
```

Persist account update position, channel positions and history boundary separately. On reconnect fetch differences, then reconcile gaps with bounded overlap. A history scan cannot prove absence of deleted messages. Unrecoverable gaps freeze affected recommendations and contact until reviewed. Track first-run horizon explicitly. Validate forum topic, reply and linked discussion identities separately. Keep media as untrusted metadata pending explicit scope. Never infer a user from a broadcast. Honor server flood waits via shared account cooldown, per-peer quotas and bounded jitter. EVD-010 shows row delay and three attempts, not an account-wide guarantee. A second process must not open a copied session.

## ADR 3 · reuse storage and make replay explicit

Use a logical event envelope (account, peer, message, revision time, content hash, kind, source, topic, evidence reference). Reject stale work under a message-level SQL lock. Equal timestamp with conflicting payload requires ordered update evidence or review. Tombstone dominates ambiguous replay. Keep Mongo pending through publication, repair aged pending against SQL, commit SQL result then conditional raw status then ACK. A stage crash repeats idempotently. SQL delivery intents and outcome events share a transaction. Redis contains minimal references where immutable evidence is retrievable. No cross-store two-phase commit.

| Owner | Minimum model and migration |
|---|---|
| Gateway | Reference one session by opaque account ID. Scope peer access cache and checkpoint by account. Keep session secrets outside business tables. Preserve source assignment and topic provenance. |
| Worker | Preserve catalog, source message/item keys and observations. Add message watermark and item history, active/withdrawn/uncertain flags and evidence. Retain original currency, exact rial amount, package quantity and price basis. |
| API | Add buyer-owned requirement ID and immutable versions with catalog reference, typed constraints, consent scope, expiry and input provenance. Backfill existing interests as manual versions. Retain shortcut, prevent silent overwrite. |
| Matching | Unique opportunity by requirement version, offer revision and buyer. Store check results, cohort, rank explanation and exclusion reasons. Index active product/source and buyer/status/updated time. |
| Conversation | One peer exchange lease, distinct buyer case, prompt sequence, sent Telegram ID and deduped inbound receipt. Private claims and quote revisions belong to that case. Store evidence, availability, terms, counter rounds and deadlines. Never publish private answers by default. |
| Policy and operations | Append decision ID, actor, versions, reason, action digest, expiry, stop generation and one-use consumption. Unique action ID, indexed due tasks, outcome, notification and audit. Avoid raw prompts in logs. Separate protected suppression record from ordinary text retention. |

Check schema compatibility before deploy, add nullable fields, backfill in batches and reconcile counts. Preserve unknown legacy origin in review. Test mixed versions with sending disabled. Flip one authority at a time. Roll back readers with sends frozen, preserve consumed approvals and tombstones. Coordinate Mongo TTL, SQL history, Redis dead letters, logs and restored backup deletion schedules. Test restoration against replay before resuming.

Start with indexed conventional SQL for hard filters and aliases. Use measured query plans and stable tie ordering. Add Persian-normalized full-text or trigram candidates only if labeled recall is low. Semantic/vector retrieval introduces model permission, cost, stale embeddings and privacy issues. A hybrid may rerank authorized candidates after hard filters if offline lift warrants it. No new vector service now.

### 3. Purchase workflow

```mermaid
flowchart TD
 A["Owner text or catalog"] --> B{"Clear constraints?"}
 B -->|No| C["Ask targeted clarification"]
 C --> B
 B -->|Yes| D["Owner confirms version"]
 D --> E["Match current and incoming offers"]
 E --> F["Explain comparable shortlist"]
 F --> G{"Information missing?"}
 G -->|Yes| H["Authorized inquiry and scoped claims"]
 H --> I["Verify evidence and compare quotes"]
 G -->|No| I
 I --> J["Review bounded proposal or abstain"]
 J --> K["Owner decision and manual handoff"]
 K --> L["Record outcome"]
```

Use a three-way rule for each condition. False excludes, unknown flags for review, true qualifies. Unknown price cannot pass a hard ceiling. A separate owner-authorized information request may ask for it without making a bid. Compare total quantity and normalized price only on compatible terms. Include evidence freshness, missing costs and uncertainty. An empty shortlist is valid. Re-evaluate on requirement change and seller reply. Deliver an idempotent in-app recommendation keyed by decision version.

## ADR 4 · deterministic workflow with optional language help

| Design | Reliability, cost, latency and operation |
|---|---|
| General agent | Flexible interpretation but variable loops, difficult audit, unpredictable cost and recovery. |
| Specialized agents | Multiple prompts and handoffs compound latency, duplicated context and failure attribution. No independent planning need shown. |
| Rules and targeted calls, selected | Testable transitions and zero mandatory provider spend. Requires explicit exception handling. |
| Hybrid planner plus tools | Consider advisory planning only if evaluation shows benefit. Approval and action code stay outside model control. |

EVD-019/043 show provider abstraction, guarded optional extraction, bounded HTTP reads, validation and deterministic fallback. No persistent reasoning agent, seller model execution or negotiation tools. Keep rules for access, queries, math, limits, deduplication, retries, scheduling, state and all external effects. If explicitly permitted, route difficult extraction or intent to a small schema model, conversational summaries to a mid-tier model and rare contradictory quote analysis to a stronger advisory model. Escalate only under measured confidence, budget and latency thresholds. Prefer owner clarification on conflict. Never send raw seller threads by default.

Use versioned templates, typed output, item-aligned evidence reparsed for amounts and units, minimum necessary isolated context and a per-case structured memory. Untrusted messages, attachments and retrieved text cannot alter identity, tools, hard limits or private memory. Existing substring checks can still let misleading content affect missing prices or classification. No direct model tool path identified. Measure precision, recall, false eligible rate, abstentions, tokens, latency and cost by attempt, including retries. Reserve budget before attempts, cap context and timeout below job lease. On failure return to rules or review. Only evaluate on synthetic or separately authorized material.

### 4. Conversation and negotiation lifecycle

```mermaid
stateDiagram-v2
 [*] --> Draft
 Draft --> Pending: Contact authorized
 Pending --> Review: Delivery unknown
 Pending --> Consent: Sent ID recorded
 Consent --> Questions: Explicit yes
 Consent --> Closed: Decline
 Questions --> Review: Ambiguous reply or pause
 Review --> Pending: Fresh approved unsent prompt
 Review --> Questions: Existing delivery reconciled
 Questions --> Quote: Evidence reviewed
 Quote --> Proposal: Within limits
 Proposal --> Quote: Approved counter and seller reply
 Proposal --> Decision: Owner review
 Decision --> Closed: Manual result
 Closed --> [*]
```

Stop takes precedence in every state, even without a case. Establish identity before parsing. Match explicit reply to an outstanding sent prompt on that account and peer, verify owner/source and expected step. Hold unthreaded or conflicting replies in a restricted review path without attributing personal DMs. Prefer a dedicated authorized account. Persist deduplication and state mutation together. Cap rounds, expiry and total including known fees. No automatic acceptance. On resume distinguish unsent, sent, uncertain and exhausted. Do not replay an uncertain external effect.

## ADR 5 · deterministic authorization at the last responsible point

### 5. Approval and effect

```mermaid
flowchart TD
 A["Proposed action and immutable terms"] --> B{"Current policy, identity and stop checks pass?"}
 B -->|No| X["Deny and audit reason"]
 B -->|Yes| C{"Requires human approval?"}
 C -->|Yes| D{"Correct actor, digest, expiry and unused grant?"}
 D -->|No| X
 D -->|Yes| E["Consume grant and persist unique intent"]
 C -->|No| E
 E --> F{"Recheck generation and scope at dispatch"}
 F -->|Changed| X
 F -->|Valid| G["Execute allowed effect once or hand off"]
 G --> H["Receipt or uncertain review"]
```

Automatic actions are internal normalization, deduplication and ranking of already permitted inputs. Configured policies cover approved-source monitoring and bounded template questions after explicit contact permission and consent. Require administrator approval plus owner mandate for first contact. Owner personally reviews counters, binding language and every sensitive disclosure separately. For MVP keep commitment, disclosure and payment execution manual outside the application. Prohibit unsolicited bulk messages, unsupported data use, autonomous payment and cap overrides.

Bind user, workspace, peer, payload hash, amount, unit, requirement and quote versions, action type, expiry and nonce. Use one transaction to consume approval and insert a unique intent. A retry reuses that intent and stable transport identity. Serialize claim against cancellation per peer. No new call after effective stop. A call already in flight cannot be recalled. Freeze uncertain outcomes, alert operator, reconcile remote receipts and require fresh review before resuming. Emergency procedure disables new claims and provider calls, pauses ingestion if necessary, revokes affected sessions, preserves minimal audit and reconciles pending work. Log actor, decision, versions, time and result without raw conversations. Monitor oldest pending, cursor lag, dead letters, blocked actions, opt-outs and unknown sends.
