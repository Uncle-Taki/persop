# Validation report

**Date:** 2026-12-15. The three Git pins are in [13-ASTRA-HANDOFF.md](13-ASTRA-HANDOFF.md). Paths below are relative to the parent unless the working directory specifies the child. Go counts are JSON test events, including named subtests. A failed assertion can reflect test drift; an unavailable fixture or sandbox restriction is tracked separately.

## Commands and outcomes

| ID | Working directory and executed command | Purpose and outcome | Exit and scope |
|---|---|---|---|
| VAL-001 | Scratch then parent. `git -c http.sslCAInfo=<workspace-CA> clone --no-recurse-submodules https://github.com/Uncle-Taki/persop.git persop-source`; same CA for `git submodule update --init`; `git status --short --branch`, `git rev-parse HEAD`, `git submodule status`, `git log`, `git branch -a` | PASSED. Both gitlinks matched connector tree IDs; tracked checkout clean before docs. | 0 for corrected commands. Initial default certificate verification exited 128; corrected with trusted workspace CA. |
| VAL-002 | Parent. `PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s scripts -p 'test_*.py' -v` | PASSED, 10 tests, operator configuration, archive checksum/paths, restore rejection, monitoring and readiness. | 0, temporary files and fakes. No backup/restore against running volumes. |
| VAL-003 | Parent. `python3 scripts/check-contract.py` | PASSED. Canonical backend OpenAPI and embedded copy identical. | 0, byte comparison. |
| VAL-004 | Frontend. `npm ci --ignore-scripts --no-audit --no-fund --fetch-retries=1 --fetch-timeout=30000`; `unshare -Urn npm run typecheck`; `unshare -Urn npm run build` | PASSED, locked install, TypeScript checker/linter equivalent, Vite production build. | 0 each, Node 24.24.0, npm 11.21.3. No package lifecycle scripts. Build output ignored by Git. |
| VAL-005 | Frontend. `./node_modules/.bin/openapi-typescript ../persob/docs/openapi.yaml -o "$AUDIT/schema.ts" && cmp "$AUDIT/schema.ts" src/api/schema.ts`, offline namespace | PASSED, generated frontend types byte-identical. | 0, generated outside repo. |
| VAL-006 | Frontend. `unshare -Urn python3 "$AUDIT/loopback-only.py" env CI=1 PLAYWRIGHT_PORT=30147 CHROMIUM_PATH="$AUDIT/browsers/chrome-headless-shell-linux64/chrome-headless-shell" npm test` | PASSED, 29 browser/utility tests, 9 server-backed tests intentionally skipped here and run in VAL-010. Covers Persian UX, source crawl controls with HTTP mock, theme, preview separation and provenance rendering. | 0. Initial attempt without active isolated loopback exited 1 on Vite readiness; system Chromium wrapper lacked its binary and exited 1 in the next attempt. CDN browser retrieval returned 403; matching Chrome for Testing archive was obtained directly and used successfully. |
| VAL-007 | Backend. `unshare -Urn "$GO" build -p 2 -trimpath -o "$AUDIT/bin/" ./cmd/...`; `unshare -Urn "$GO" vet -p 2 ./...` | PASSED. Built `perso`, `llm-mock`, `reextract`; standard Go static analysis passed. | 0 each, Go 1.26.11, pinned modules prepared from Go proxy beforehand. |
| VAL-008 | Backend, disposable stack. `"$GO" test -p 2 -count=1 -json ./...` | FAILED overall, 636 test pass events. Two top-level tests failed in proxybridge/Telegram on unavailable Unix sockets. The third failure event is a failing child subtest. Eighteen packages passed, two packages had no tests. Identity, SQL/Mongo repos, Redis queue, AI adapters with synthetic HTTP, deterministic extraction, matching, and other local packages passed. | 1. Unix failures classified BLOCKED BY ENVIRONMENT; observed `socket: operation not permitted`. The TCP SOCKS branch passed. |
| VAL-009 | Backend, disposable stack. `"$GO" test -p 2 -tags=audit -count=1 -json ./internal/audit ./internal/telegram` | FAILED overall, 101 test pass events. Fresh/concurrent and upgrade migrations, normalized source pause, synthetic pipeline for basic group/supergroup/forum/broadcast channel, replay/edit/multi-buyer intake, retry/reclaim and consent persistence passed. Two price-statistics checks failed and the Unix socket test failed as above. | 1. `TestStatisticsKnownPrices` and `TestExpiredOfferIsExcludedFromStatistics` returned zero compatible samples. Fixture helper leaves price basis unset; current analytics drops unknown basis. No evidence that an expired listing was included. |
| VAL-010 | Frontend in same isolated mock stack. `CI=1 PERSO_E2E_LIVE=1 PLAYWRIGHT_PORT=30148 CHROMIUM_PATH=<pinned browser> npm test tests/workspace.spec.ts tests/accounts.spec.ts --grep-invert 'sample preview'` | FAILED overall, 7 passed, 3 failed. npm consumed the grep option, so ten tests included one preview test. Go API ran at 3000 deliberately to match pinned Playwright, a harness-only change. Verified readiness and mock Telegram → stores/worker → browser offer; also bad password, API-failure isolation, mobile layout, axe and last-admin guard. | 1 from Playwright. Three assertion failures described below. Database fixtures used the source seed, synthetic account, `TELEGRAM_MOCK_MODE=true`, healthcare mock enabled, LLM and outreach disabled. |
| VAL-011 | Parent. `python3 scripts/setup-env.py --demo --output "$FIXTURE_ENV"`; `PERSO_DOMAIN=audit.invalid "$AUDIT/docker-compose" --env-file "$FIXTURE_ENV" <file flags> config -q` | PASSED for base, base+demo, base+HTTPS, standalone test and backend include. YAML parsing also succeeded when handling include-only child. | 0 for all Compose cases. Compose v2.40.3 checksummed binary, no Docker daemon. Initial auxiliary parser assumption that every Compose file contains a services map ended in KeyError on include-only file; corrected with include handling. |
| VAL-012 | Frontend. `npm audit --omit=dev --json --fetch-retries=0 --fetch-timeout=25000`; `npm audit --json --fetch-retries=0 --fetch-timeout=25000` | PASSED by npm registry, zero advisories reported in each result. | 0 each. Public dependency-metadata requests only; no production data. |
| VAL-013 | Backend. `"$GO" mod verify`; `"$GO" list -m -mod=readonly all`; `"$GO" run golang.org/x/vuln/cmd/govulncheck@v1.1.4 -mode=source ./...` | PASSED module verification and dependency graph after public metadata hydration. FAILED advisory scan, five advisories with call paths in Go stdlib; two advisory entries also mention `golang.org/x/net`. Scanner also reported one import-level and two required module-level findings without call paths. | 0, 0, 1 (scanner exit 3 wrapped by `go run`). Initial offline graph enumeration did not have complete metadata; shell pipe masked its failure, then it was rerun directly. Reachability is scanner evidence, no exploit tests or production exposure claims. |
| VAL-014 | Backend. `"$GO" test -p 2 -overlay "$AUDIT/probe-overlay.json" -count=1 -run '^TestStage1' -v ./internal/storage/postgres` | PASSED both observation probes. The second listing creates a distinct draft after terminal close, disproving initial draft-key retention concern. Pause before dispatch then resume leaves the first consent request cancelled and no eligible outbound row, confirming BUG-003. | 0 on reconciled probe. Corrected the initial setup and assertion after checking terminal SaveProgress. Fresh PostgreSQL schema and production manager/repository code. Overlay path exists only in Go's view; no source changes. |
| VAL-015 | Backend. `"$GO" test -p 2 -race -count=1 ./internal/queue ./internal/analytics` | PASSED targeted queue and analytics race lanes. | 0, narrow test lane in separate namespace with disposable Redis. |
| VAL-016 | Parent and live integrations | BLOCKED BY ENVIRONMENT for live-style Docker builds, image scanner and container rehearsal because no Docker engine. No live account/real outbound, paid or external model execution, production migrations, restore or deploy. | Live restricted actions are UNSAFE TO EXECUTE under audit scope. No process started against an existing DB. |

## Browser assertion details

1. Account test at `persof/tests/accounts.spec.ts:53` used a bare status locator. Playwright found both the persistent buyer status and the newly rendered “Profile saved” status and threw strict-mode. Profile save reached the UI success state; later assertions in this test did not run.
2. Bookmark test at `persof/tests/workspace.spec.ts:79–82` selects a row using a descendant “Add” button, clicks it, then uses the same dynamic locator to assert “Bookmarked”. The old filter no longer selects the changed row. Reload/persistence was not reached.
3. Source test at `persof/tests/workspace.spec.ts:104` requires lowercase `supergroup` while the UI rendered `Supergroup`. Resolution succeeded against the mock; pause/resume in this server-backed browser test was not reached. Local backend source and fixture browser checks are separate.

## Dependency scan detail

Scanner advisory IDs were [GO-2026-7052](https://pkg.go.dev/vuln/GO-2026-7052), [GO-2026-7051](https://pkg.go.dev/vuln/GO-2026-7051), [GO-2026-7049](https://pkg.go.dev/vuln/GO-2026-7049), [GO-2026-7039](https://pkg.go.dev/vuln/GO-2026-7039) and [GO-2026-7037](https://pkg.go.dev/vuln/GO-2026-7037). The local scan gave Go 1.26.12 as a fixed version for the stdlib and `x/net` v0.64.0 where relevant. Review deployed image version and actual request paths independently. Stage 1 made no dependency changes.

## Reproduction and isolation

- `AUDIT=/workspace/scratch/bffb65dd6f11/perso-validation`. Local log names include `go-test.log`, `go-audit.log`, `frontend-browser-fixture.log`, `frontend-live.log`, `conversation-probe-reconciled.log`, `go-race.log`, `govulncheck.log`, `compose-*.log`. The logs and fixture setup scripts are scratch evidence. The durable report summarizes relevant output without test password, token or session material.
- Use newly allocated data directories and a network namespace with loopback only. Exact invocation for VAL-008–010 was `env -i PATH="$PATH" HOME="$AUDIT" LANG=C.UTF-8 unshare --map-current-user --net --keep-caps python3 "$AUDIT/loopback-only.py" bash "$AUDIT/isolated-stack.sh" "$(pwd)" "$AUDIT"` from parent. The helper enabled only loopback via ioctl, checked localhost connectivity and verified an empty IPv4 route table. No application inherited proxy or credential variables. Go module hydration and advisories were separate public-only operations.
- Recreate using `compose.test.yaml` on an isolated disposable host or local PostgreSQL 17.12, MongoDB 7.0.28, Redis 7.0.15 used here. Actual namespace test endpoints were PostgreSQL 55439 (`perso_audit` and separate `perso_browser` DB), Redis 56389 and MongoDB 57039. Set `PERSO_IDENTITY_TEST_DSN`, `PERSO_TEST_PG_DSN`, `PERSO_AUDIT_DATABASE_URL` to the audit Postgres fixture, `PERSO_AUDIT_REDIS_ADDR`/`PERSO_QUEUE_REDIS_ADDR` to Redis and `PERSO_AUDIT_MONGO_URI` to Mongo. PostgreSQL test fixtures used isolated schemas; Mongo/audit collections were disposable. PostgreSQL 16 base image runtime remains unverified.
- For the browser fixture, set local endpoints, `ENVIRONMENT=development`, `AUTH_COOKIE_SECURE=false`, fresh private synthetic bootstrap values, mock flags, temporary Telegram session dir, `LLM_ENABLED=false`, `OUTREACH_ENABLED=false`. Run built `perso migrate`, load `persob/scripts/seed.sql` with psql into browser DB, run `perso bootstrap-admin`, set English preference as CI does, then `perso all`. Set `PORT=3000` on that disposable API to match Playwright's fixed proxy, then run browser cases with `PERSO_E2E_LIVE=1` and synthetic credentials. The first PostgreSQL attempt failed because Unix socket creation was unavailable; it was recovered with TCP-only PostgreSQL in the same no-egress design.
- For the overlay probes, create two eligible synthetic offers for the same buyer/seller. Enter the terminal state via Pause then Close, then initialize the second offer and compare conversation and offer IDs. Separately approve, pause before any dispatch and resume a draft, then inspect `outbound_messages`. The scratch overlay was run against a separate PostgreSQL fixture and calls manager/repository methods only.
- Container image launch and exact production versions, authenticated Telegram collection/delivery, real LLM quality and privacy, backup restoration in a stack, and production throughput remain unverified. Synthetic integration success accredits connected behavior only within this fixture.

## Independent addendum · 2026-12-15 · Stage 2 only

VAL-001 through VAL-016 remain Stage 1 claims. Reviewed the reconciled conversation log (both probes pass, including reproduction of stranded consent), race log and five symbol results in govulncheck.log. The earlier file named conversation-probe-final.log includes a failed run. Use conversation-probe-reconciled.log for the corrected fixture. No rescan or repeat browser run. Stage 1's API override does not certify CI.

**VAL-017** GitHub get_repo and fetch_commit(main) returned main at c156317245fc1934e0a58ab30c615fe66c2f4aca. Direct git ls-remote failed local certificate verification. GitHub connector resolved the ref without disabling verification. Ran git status -sb, git submodule status, git ls-tree HEAD persob persof, child status and source searches. No source drift. EVD-034 supersedes only the malformed handoff hash.

**VAL-018** Go 1.26.11 offline, isolated network namespace, cached Stage 1 modules, fresh test execution. Ran twice, adding the manufacturer case on the second run. Exit 0 means observations collected. No service was started. Reproduce from persob with a temporary file outside Git, Go on PATH, warm caches, W set to an empty absolute temp directory. Go overlay injects only the test.
```bash
cat >"$W/probe.go" <<'EOF'
package policy
import("testing"
"github.com/perso/perso-mind/internal/domain"
"github.com/perso/perso-mind/internal/extraction")
func TestStageTwo(t *testing.T){
 for _,s:=range []string{"فروش","فروش فوری","فروش سرنگ ۵ سی سی","فروش ۲۰۰۰۰۰ تومان"}{
 x:=extraction.NewExtractor().ExtractFromMessage(&domain.TelegramMessage{MessageText:s})
 t.Log(s,x.Classification,len(x.ExtractedProducts))}
 t.Log("attribute mismatch",InterestMatchesOffer(domain.Interest{BuyEnabled:true,RequiredAttributes:[]byte(`{"manufacturer":"A"}`)},&domain.Offer{Manufacturer:"B"}))
 b:=int64(100)
 for _,p:=range []int64{1000,1001,1009,1010}{
 t.Log(p,InterestMatchesOffer(domain.Interest{BuyEnabled:true,MaxPriceAmount:&b},&domain.Offer{PriceAmount:&p,PriceCurrency:domain.CurrencyRial}))}
}
EOF
echo "{\"Replace\":{\"$PWD/internal/policy/stage2_test.go\":\"$W/probe.go\"}}" >"$W/overlay.json"
GOPROXY=off GOTOOLCHAIN=local unshare -Urn go test -mod=readonly -overlay "$W/overlay.json" -count=1 -v -run '^TestStageTwo$' ./internal/policy
```
```text
=== RUN   TestStageTwo
    stage2_test.go:8: فروش seller 0
    stage2_test.go:8: فروش فوری seller 0
    stage2_test.go:8: فروش سرنگ ۵ سی سی seller 1
    stage2_test.go:8: فروش ۲۰۰۰۰۰ تومان seller 0
    stage2_test.go:9: attribute mismatch true
    stage2_test.go:12: 1000 true
    stage2_test.go:12: 1001 true
    stage2_test.go:12: 1009 true
    stage2_test.go:12: 1010 false
--- PASS: TestStageTwo (0.00s)
PASS
ok  	github.com/perso/perso-mind/internal/policy	0.007s
```

This proves the exact predicate and extractor outputs. A stale database row after edit is a source inference, pending full worker integration. No transport, remote model, database or migration called. VAL-019 is the structural packet check described in ASTRA-AUDIT-PROGRESS. Live permission, restore, runtime advisory exposure and race outcomes remain open.

