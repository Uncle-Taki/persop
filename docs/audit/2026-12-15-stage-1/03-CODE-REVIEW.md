# Independent code review · 15 December 2026

Read the handoff first, compared the packet with GitHub main, examined pinned implementation and selected tests, then exercised two pure Go paths offline. This is a defensive design and correctness review. [Evidence register](11-EVIDENCE-REGISTER.md) expands every EVD ID to paths, lines and boundaries. [Review log](14-INDEPENDENT-REVIEW-LOG.md) distinguishes inherited observations. No live incident, exploitability, SLA or platform eligibility inferred. P0 is a stop for real actions, not proof of a breach.

## Findings in severity order

### P0 · SEC-001 · Correlate private answers

Risk · high confidence in the stated issue · EVD-011, EVD-012, EVD-013, EVD-038, EVD-041 · cmd/perso/main.go, conversation_repo, manager.

Latest active seller row wins even before delivery. Two buyers can receive each other's answers and a shared offer can change.

B01 — Require exact sent prompt, account, peer, reply ID and live grant in the write transaction. Quarantine ambiguity. Limit to one active exchange per peer. **Validation** — Two buyers, reversed replies, unknown ID, pre-send, revoked grant and replay. Only correct thread changes once.

### P0 · SEC-005 · Honor stop outside active threads

Defect · high confidence in the stated issue · EVD-038, EVD-010 · collector, main, manager, seller_profile_repo.

Paused or closed thread → no selector result → explicit stop ignored. Later outreach may resume.

B02 — Record recognized peer stop before routing with verified identity. Atomically suppress peer work across buyers and cover missing FromID safely. **Validation** — Pause, stop, resume, reopen and duplicate stop with fake sender. Zero subsequent sends. No unrelated DM body retained.

### P0 · SEC-006 · Revalidate before effects

Risk · high confidence in the stated issue · EVD-037, EVD-010, EVD-013 · conversation_repo, outbox, policy.

After approval, expiry, deletion, price change or a new cooldown can leave the old queue eligible. A seller could be contacted for obsolete terms.

B03 — Bind approval to immutable revision, recipient, policy, purpose and deadline. Recheck listing, buyer, consent stage, source, stop and budget at dispatch and intake. Cancel stale work. **Validation** — Retire, edit, lower cap, deactivate, revoke and pause before claim. No transport call. Changed terms need fresh approval.

### P0 · BUG-005 · Enforce buyer constraints

Defect · high confidence in the stated issue · EVD-035, EVD-015, EVD-014 · policy/eligibility.go, interest handler, worker.

Required attributes persist but are ignored. Integer division accepts excess rials. Missing price fails a cap and prevents a price question. A match can misrepresent buyer intent.

B04 — Define typed allowed fields, explicit basis and exact rial comparisons with checked arithmetic. Reject unsupported keys. Separate unknown review from eligible and excluded. **Validation** — VAL-018 mismatches must fail. Test 1000/1001, pack vs unit, unknowns, overflow, and same decision for draft and match.

### P0 · SEC-002 · Gate content use and contact

Risk · high confidence in the stated issue · EVD-019, EVD-032, EVD-043, EVD-046 · config, collector, worker, llm, compose.

Source permission alone cannot evidence allowed reuse or individual consent. Raw prompts, responses and error details can leave storage boundaries.

B05 — Keep external processing and outreach off. Require approved source-purpose register, retention and contact basis before real data. Deny missing or revoked permissions and redact provider errors. **Validation** — Synthetic denied, revoked and allowed fixtures with stub HTTP. Zero denied calls or sensitive log markers. Document platform review before activation.

### P1 · TEST-001 · Unify API origin

Defect · high confidence in the stated issue · EVD-024, EVD-042 · integration.yml, playwright.config.ts, vite.config.ts.

8080 readiness and forced 3000 target split browser from API. Exhausted loop continues and obscures cause.

B06 — Set one target consumed by both checks and dev server. Fail on timeout and verify proxied health. **Validation** — Boot actual CI topology with isolated backend. Direct and proxied ready agree. Wrong target fails before suite.

### P1 · TEST-002 · Repair live assertions

Defect · high confidence in the stated issue · EVD-030, EVD-024 · F/tests/accounts.spec.ts, workspace.spec.ts.

Ambiguous status, changing bookmark filter and case assumptions obscure real regressions.

B07 — Scope status, use stable row identity and verify agreed localized source label. Separate preview selection. **Validation** — Run all server tests with mock Telegram, record selected and skipped counts. No unexpected skips or failures.

### P1 · TEST-003 · Restore statistics contract

Defect · high confidence in the stated issue · EVD-030, EVD-044 · audit/release_test.go, analytics/engine.go.

Unknown basis fixtures yield zero samples so expiration assertions lack a valid control.

B08 — Specify known basis on test rows and keep independent unknown-basis exclusion. **Validation** — Run both tagged statistics tests plus active, expired and unknown controls. Assert sample IDs or exact values.

### P1 · TG-001 · Prove history coverage

Defect · high confidence in the stated issue · EVD-007, EVD-040, EVD-042 · telegram/sync.go, telegram_source_repo, crawl_test.

With checkpoint 10, newest 160 and limit 50, IDs 160–111 can mark complete and skip 11–110. A full default page can instead stall repeatedly.

B09 — Persist contiguous boundary and resumable offset. Finish on proven boundary or exhaustion. Require advancing offsets including service events. Declare initial horizon. **Validation** — Stub 0/1/50/100/150, short nonterminal, service-only, restart and flood. No skipped checkpoint and eventual catch-up under finite load.

### P1 · TG-004 · Separate skip from ingest failure

Defect · high confidence in the stated issue · EVD-040, EVD-006 · telegram/collector.go, sync.go.

Registry error → fallback or legacy error → nil. Adapt failure also returns nil. A scan may acknowledge unseen input.

B10 — Return typed skip, durable quarantine or retry. Propagate transient lookup and conversion failures. No fallback on registry error. **Validation** — Inject registry, adapter and legacy failures mid-page. No cursor advance until durable outcome. Intentional exclusions remain skipped.

### P1 · TG-002 · Recover supported updates

Gap · high confidence in the stated issue · EVD-005, EVD-006, EVD-008, EVD-046 · telegram/collector.go, crawl.go, gateway.

Direct dispatcher and overlap cannot certify missing offline edits or deletes. Stale listings survive disconnection.

B11 — Persist per-account and channel update positions via compatible gotd manager. Mark gaps, reconcile, suspend stale actions. Explicitly exclude unqualified peers. **Validation** — Simulate restart, missing ranges, long gap, delete, linked discussion and revoked source. Recover or visibly block.

### P1 · BUG-006 · Invalidate stale listings and matches

Defect · high confidence in the stated issue · EVD-036, EVD-027, EVD-039 · worker/processor.go, offer_repo, match_result_repo.

Seller edit with zero products skips both branches and marks processed. Expired offers can still join matches while assignment remains.

B12 — Move ambiguous revision to review, withdraw old active items, invalidate matches and drafts. Require live match version on reads. **Validation** — Replay VAL-018 sequence on one ID, delete and reprice. No old active match, contact or ranking. Preserve prior evidence.

### P1 · BUG-002 · Fence revision completion

Risk · high confidence in the stated issue · EVD-018, EVD-027, EVD-039 · mongodb/messages_repo, worker, postgres/offer_repo.

Old job may mark newer raw processed. Per-item lock protects existing items only. A late older unseen item can appear after retirement.

B13 — Condition completion on dispatch hash. Use SQL message watermark and one transaction for items, retirement, matches and draft intents. Resolve equal-time conflicts explicitly. **Validation** — Interleave v2 before v1 including new key, crash mid-write and replay. Only latest complete result visible, one intent.

### P1 · TG-003 · Qualify contactable sellers

Risk · medium confidence in the stated issue · EVD-005, EVD-009, EVD-010, EVD-022 · telegram/adapter.go, outbox, worker.

Broadcast or anonymous identity and absent hash may leave an offer readable but impossible to contact.

B14 — Distinguish display-only, authorized user and unavailable peer. Recheck peer binding and permitted contact before queuing. **Validation** — Use anonymous, channel, missing hash and valid synthetic users. Only eligible peer reaches fake transport.

### P1 · BUG-003 · Reconcile prompt delivery

Defect · high confidence in the stated issue · EVD-012, EVD-013, EVD-029, EVD-041 · conversation/manager.go, conversation_repo, outbox.

Pause cancels pending row. Resume saves empty text. Failed third attempt also strands waiting. Premature answers can enqueue extra questions.

B15 — Track pending, sent, uncertain and exhausted. Recreate only provably unsent authorized action once. Review uncertain sends. **Validation** — Pause before and after send, repeated resume, failed third attempt, restart after RPC. Exactly one eligible prompt or explicit review.

### P1 · BUG-004 · Align cancellation control

Defect · high confidence in the stated issue · EVD-033, EVD-012 · F/LiveApp, conversation/state_machine.go.

UI Close during consent requests an illegal completed transition. Operator cannot reliably end contact.

B16 — Expose only valid actions and a cancellation without implied success. Cancel queued work atomically. **Validation** — UI/API state matrix and concurrent cancel. No dispatch after effective cancellation.

### P1 · PERF-001 · Bound dispatch contention

Risk · medium confidence in the stated issue · EVD-025, EVD-014, EVD-045 · outbox, conversation_repo.

Outbox then conversation locks invert pause order. RPC holds transaction up to its call deadline. Deadlock or ambiguous delivery can delay stop.

B17 — Use consistent ordering, short claim with generation and stable action ID. Serialize final policy check and start per peer. Reconcile unknown results. **Validation** — Slow fake transport with concurrent pause, revoke and worker crash. No lock cycle or duplicate effect. In-flight boundary recorded.

### P1 · ARCH-001 · Capture owner request

Gap · high confidence in the stated issue · EVD-004, EVD-014, EVD-015, EVD-035 · F/LiveApp, interest handler, interest_repo.

Owner needs catalog UUID. Classified buyer text never creates a requirement. Same user/product upsert can replace previous intent.

B18 — Add authenticated Persian text preview, clarify product, quantity, units, location and deadline. Confirm version before activation. Keep catalog shortcut. **Validation** — Ambiguous two-product input, edits, duplicate submit and another user. Exactly one confirmed version, no automatic activation from group text.

### P1 · BUY-001 · Compare compatible opportunities

Risk · medium confidence in the stated issue · EVD-016, EVD-035, EVD-044 · analytics/engine.go, scorer, offer handler, F/LiveApp.

Fallback basis groups can mix pack sizes and choose ties inconsistently. A median alone cannot convey compatibility. Ranked cards lack requirement-specific rationale.

B19 — Return comparable cohort key, sample size and evidence. Rank eligible current items only, flag unknowns, explain alternatives and notify in owner inbox. **Validation** — Two pack sizes, mixed currencies, tied cohorts, expired edits, new requirement over old offers. Deterministic shortlist or abstention.

### P1 · BUY-002 · Record verification evidence

Gap · high confidence in the stated issue · EVD-012, EVD-013, EVD-037 · manager, conversation_repo, owner UI.

Seller answers update shared offer columns. A private statement is neither independent proof nor necessarily public pricing.

B20 — Store scoped claims separately with provenance, unresolved fields and human evidence review. Add approved availability question. Require review of conflicting data. **Validation** — Two buyers and divergent quotes, stale evidence, unavailable product. No private overwrite or verified label without reviewer.

### P1 · BUY-003 · Authorize exact decisions

Gap · high confidence in the stated issue · EVD-003, EVD-012, EVD-017, EVD-037 · identity, policy, SQL actions, owner UI.

Contact approval cannot authorize a commitment or sensitive field. No granular approval ledger or central emergency halt.

B21 — Add owner-only one-use digest approval for exact terms or disclosure with expiry, revocation, audit and global stop. Keep payments external and disabled. **Validation** — Reject changed bytes, wrong actor, replay, expiry, racing stop and restart. At most one accepted action. No payment tool.

### P1 · BUY-004 · Bound negotiation and record result

Gap · high confidence in the stated issue · EVD-012, EVD-017, EVD-035 · conversation, policy, SQL quotes, F/LiveApp.

No counteroffer lifecycle or purchase result. Completed intake does not mean bought.

B22 — Version seller quote, compute nonbinding counter within limits, require review, cap rounds and capture owner-reported outcome or abandonment. **Validation** — Replay a two-seller synthetic purchase and decline. Over-cap blocked, changed quote invalidates approval, one final outcome.

### P1 · SEC-004 · Rebuild scanned dependencies

Risk · medium confidence in the stated issue · EVD-031 · B/go.mod, go.sum, Dockerfiles, release.yml.

Five symbol paths in Stage 1 scan. Runtime reachability unknown. Release assurance is incomplete.

B23 — Select supported patched toolchain and modules verified against current advisories. Align images and CI, retain build manifest. **Validation** — Repeat scan on source and built binary, compare five IDs and regression suite. Resolve or document independently reviewed nonapplicability before release.

### P1 · SEC-003 · Unify access decisions

Risk · medium confidence in the stated issue · EVD-003, EVD-020, EVD-038, EVD-039 · identity, shared_source_repo, conversation_repo, offer handler.

GetByIDForUser joins assignment while other paths require active source. Disabled source history visibility is unresolved.

B24 — Define live versus archive policy. Check workspace, active role and source consistently on reads, writes and queued tasks. Audit admin reads. **Validation** — Buyer A/B, removed assignment, paused source, disabled account, legacy provenance. Reject or explicitly classify archive access.

### P1 · DB-001 · Reconcile durable work

Risk · medium confidence in the stated issue · EVD-018, EVD-021, EVD-023, EVD-045 · queue/consumer.go, collector, reextract, monitor.py.

Dispatch recovery covers pending publication but loss after marked dispatch can leave pending raw without work. DLQ contains original data.

B25 — Reconcile aged raw revisions against committed SQL watermark and queue. Bound retries and expose dead letters with audited replay. **Validation** — Drop synthetic stream after mark, crash before ACK, restart. Converge once or alert with reason. No duplicate action.

### P2 · DB-002 · Align retention changes

Risk · high confidence in the stated issue · EVD-017, EVD-018 · mongodb/client.go, outbox, backup.py, queue.

Existing expiry survives policy switch to zero. Queue and backups can retain independent copies.

B26 — Define prospective vs retroactive semantics, preview TTL changes and coordinate purge across queues, logs, claims and backups. **Validation** — Disposable positive→zero and extension fixtures, restored backup. Confirm expiry policy and pending-work protection.

### P2 · ARCH-002 · Separate startup duties

Debt · high confidence in the stated issue · EVD-002, EVD-017, EVD-026, EVD-045 · cmd/perso, compose, migrations, gateway.

Runtime DDL and authorized-only maintenance couple database privileges and cleanup to service health.

B27 — Make migration a release job with checksum and compatibility gates. Use least-privilege runtime and independent scheduled maintenance. **Validation** — Boot with restricted role, mismatched schema and disconnected gateway. Maintenance still runs. Upgrade and rollback rehearsal.

### P2 · OPS-001 · Prove recovery and rollout

Gap · medium confidence in the stated issue · EVD-021, EVD-023, EVD-026, EVD-045 · scripts, compose, gateway, identity.

No current container, real account, restore or sustained-load qualification. Unjoined stats work and unbounded ranked queries may saturate stores.

B28 — Bound/coalesce calculations, measure backlog and percentiles, alert on gaps, stop and uncertain sends. Rehearse restore, key rotation and shutdown with one gateway. **Validation** — Isolated restore and loss drill plus load and SIGTERM. Require owner-approved service objectives, zero duplicate sends, signed separate authorized pilot results before release.

### P3 · AI-001 · Qualify optional enrichment

Risk · high confidence in the stated issue · EVD-019, EVD-043, EVD-046 · llm/security.go, adapters, worker.

Substring proof cannot bind amount to item. Logical quota hides retry cost. Content can distort scores.

B29 — Require field-level evidence parsing, versioned prompts, per-attempt budget and labeled evaluation before enabling any model. Abstain on conflict. **Validation** — Synthetic Persian corpus with conflicting units and injected instructions. Zero policy actions or budget escapes. Compare accuracy and cost with rules.

### P3 · PERF-002 · Remove redundant matching work

Debt · high confidence in the stated issue · EVD-014, EVD-016, EVD-045 · worker/processor.go, offer handler.

Duplicated predicate and interest reads raise work per item. Ranked API fetches full candidates.

B30 — Use one snapshot for draft and match computation, retain final grant recheck. Profile bounded SQL shortlist against exact reference. **Validation** — Trace query counts, compare complete ranking including ties and verify revoked grants still block.

## Boundaries and test quality

The HTTP session middleware checks revocation, origin and CSRF (identity/identity.go:168–199). The route invokes admin approval (api/handlers/conversation.go:111–129). Buyer control and visibility are separate paths at 132–206. Securing the UI cannot substitute for backend checks. Session file locking and encryption (telegram/session.go:26–160) protect a local copy. Key distribution, proxy termination, runtime filesystem ownership and backup isolation were outside this sample.

Signal cancellation and HTTP shutdown exist. Worker leases, 45 s job contexts, bounded retries, 2 s ACK budget and atomic dead lettering reduce stuck work. Reclaimed batches are iterated sequentially while the renewal loop protects work already under processing (queue/consumer.go:46–128). Measure idle reclaim of later entries with two slow workers. Detached ten-second stats tasks ignore errors, creating a burst risk. No sustained leak or deadlock measured. Ordered row acquisition alone cannot undo an RPC accepted before SQL rollback. Preserve remote ID, action identity and an uncertain state.

conversation/step7_test.go:343–466 models keys and eligibility in test-local code. It cannot demonstrate dispatchOne transaction behavior. telegram/crawl_test.go:158–278 covers the dated runner, a distinct loop. policy/eligibility_test.go:26 covers normalization but VAL-018 exposes untested boundaries. Stage 1 race checks cover queue and analytics only. UI, deployment scripts and lower-severity repository paths were sampled. No exhaustive call graph, legacy-client audit, production data examination or provider assessment.

Within the Go modules, extraction and policy are testable separately. Worker owns too many effects and duplicated interest logic. Manager injects dependencies beyond its deterministic reply path. Legacy static UI and watch fallback increase maintenance surface. Inventory consumers before removing either. Avoid parallel conversation authority in Mongo. See 05 for alternatives and 07 for sequencing.
