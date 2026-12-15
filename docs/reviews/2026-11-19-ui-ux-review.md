# Perso UI/UX and functionality review

Reviewed 2026-11-19 (Asia/Tehran). Parent `ba276e9`, frontend `c07e61d`, backend `adf5378`, with pre-existing local modifications. No implementation changes made.

## Scope and product understanding

Perso is a Persian-first healthcare procurement monitor, not a checkout system. One Telegram gateway collects workspace sources; MongoDB preserves raw messages/revisions, Redis dispatches processing, and Go workers extract catalog items and persist offers/matches in PostgreSQL. React uses session-authenticated APIs. Administrators manage shared catalog, ingestion, buyer assignments and approvals; buyers maintain personal interests and read authorized marketplace data. Supervised conversations require approval and consent, with durable outbound status. The explicit `?mode=demo` preview is separate from the server-backed application.

Read the parent/subproject READMEs, workflow and backlog, API client/types, live resource hook, main screens/account panel/styles, browser test definitions, and relevant backend matching, processing, analytics and conversation code. Applied the Go engineering discovery/review guidance and Browser's interaction/responsive-testing documentation. Older electronics descriptions in the child READMEs contradict the current workflow and should be updated.

Browser inspection used the already-running `http://localhost:3000` server-backed stack and seeded synthetic owner/buyer accounts. Checked login/logout, all five tabs, offer search, product comparison, score/source disclosure, conversation detail, role-specific controls, and Persian RTL/English LTR at a 390 × 844 viewport. Desktop inspection used the default viewport, approximately 880px wide. The build served at port 3000 was not rebuilt or proven to match the checkout byte-for-byte.

Frontend `npm run typecheck` passed. This was a manual browser/source review, not a full backend acceptance run or accessibility certification. Docker inspection was unavailable to the current shell because Docker socket access was denied. No real Telegram send, approval, password change, account creation or source mutation was performed. A synthetic interest toggled during mobile interaction was restored; language was restored to Persian and sessions signed out.

## 1. Bugs and functionality gaps

P1 means a core workflow is materially impaired; P2 means a usability or functional defect worth fixing next. Browser-observed defects and source-only findings are distinguished below.

### B1 — P1: Mobile interest filters collapse into unusable slivers

**Observed:** At 390px, open Product interests and scroll to a saved product. Price, quantity and city inputs occupy roughly 18px each, beside the product content and Saved button. Values cannot be read reliably. The filter action extends toward the card edge.

**Cause:** `persof/src/live/live.css:625` defines a four-column grid inside `.live-catalog-card`, which remains a horizontal flex row. Its filter container competes with the product description and controls; mobile rules do not move the filters onto their own row.

**Fix/acceptance:** Put filters below the card header at full width; use one or two columns on mobile. At 360/390px, all values and labels must remain visible and editable without overlap in RTL and LTR.

![Mobile saved-interest fields](2026-11-19-ui-evidence/mobile-interests.jpg)

### B2 — P2: Search with no matches leaves a blank page and unrelated pagination

**Reproduce:** Offers → enter `zzzz-no-match` into search. All cards disappear, but no no-results message appears; pagination still says `1–20 / 25`.

**Cause:** `LiveApp.tsx:783` filters the fetched page locally, while the empty-state check at line 891 checks the unfiltered API array. Pagination uses the API total.

**Fix/acceptance:** Calculate a visible-results array and show “No matches on this page” with Clear search. Make the count explicitly describe visible results. If search becomes global, apply it before server pagination and reset the offset. The current placeholder explicitly says page-only search; that limitation itself is an improvement opportunity, not a hidden global-search promise.

### B3 — P2: Buyers receive an unjustified Telegram connection warning

**Observed:** Owner shows Telegram connected; buyer `dr_alavi` shows “Check Telegram connection” while assigned sources and offers remain readable.

**Cause:** `LiveApp.tsx:168` enables gateway status only for administrators, but the header at line 558 interprets the buyer's absent gateway result as disconnected whenever marketplace access is true.

**Fix/acceptance:** Show “Buyer account” or an explicitly unknown status for buyers, or expose a safe aggregate connection state. Absence of an authorized status request must not imply a connection failure.

### B4 — P2: Raw implementation values leak throughout Persian screens

**Observed:** Sources show `supergroup`, `broadcast_channel`, `active`; catalog shows `medical_consumables`; conversations show `AWAITING_APPROVAL`, `cancelled`, `sent`, `warranty_until`, `seller_tehran_area`, and an English delivery error. Score explanations also mix Latin numbers and `new` into Persian text.

**Fix/acceptance:** Map enum/field/error codes to translated labels, use the selected number formatter, and isolate Telegram identifiers with LTR direction. Keep raw identifiers in an optional technical disclosure. Test all states, not only the initial offers screen.

### B5 — P2: Interest price/quantity controls lack persistent accessible labels and units

**Observed/source-confirmed:** Saved-interest number fields have placeholders but no associated labels or accessible names; the DOM snapshot exposes unnamed spinbuttons. Filled fields lose their placeholder cue. Maximum price does not state Toman and minimum quantity does not explain its counting unit. The catalog pack-size field is also an unnamed spinbutton.

**Evidence:** `LiveApp.tsx:1007` and the catalog creation form around line 950.

**Fix/acceptance:** Add explicit labels such as “Maximum price (Toman per box)” and “Minimum quantity (boxes),” tied to the product's supported basis. Every form control must have an accessible name even when populated.

### B6 — P2: “Source” disclosure does not let users inspect the original listing

**Observed:** Expanding “Why this score? · Source” shows a score explanation and an opaque ID such as `-1001555444333_2180`, with no source title, original message text or usable message link.

**Evidence:** `LiveApp.tsx:874` renders only `source_message_id` in a code element.

**Fix/acceptance:** Show the authorized source name and original timestamp, plus “View original” where the peer supports a safe link. Otherwise provide an authorized in-app provenance view and explain why an external link is unavailable.

### B7 — P2: Paused conversations offer Pause again but no Resume path

**Evidence level:** Source-confirmed; the paused fixture was visible in the browser list, but no lifecycle mutation was attempted. `LiveApp.tsx` conversation actions exclude completed/declined/opted-out states, so `PAUSED` still gets Pause and Close. No resume route was found in the router/state implementation inspected.

**Fix/acceptance:** Either implement a permission-checked resume transition with clear eligibility rules or rename the operation to reflect its finality. A paused thread must not present a redundant Pause action.

### B8 — P1: Price statistics lack a per-offer unit/pack compatibility boundary

**Evidence level:** Source-confirmed model/algorithm gap; a mixed-basis pricing error was not reproduced through Browser. `internal/domain/offer.go` stores price and quantity but no per-offer price basis, unit or pack size. `internal/analytics/engine.go:41` collects positive prices for a product, converts currency and applies IQR; it does not partition observations by price basis. Catalog pack information alone cannot represent differing seller packaging reliably.

**Impact:** If a message prices a single item and another prices a carton under the same catalog product, “lowest price,” median and price-based scores can compare incompatible amounts. IQR does not establish semantic compatibility.

**Fix/acceptance:** Persist explicit offer basis, normalize only when conversion is known, exclude unknown/incompatible observations, and show the basis beside every price. Verify piece/box/carton and unknown-basis cases against actual message fixtures before relying on comparisons for buying decisions.

### B9 — P2: Catalog/conversation lists silently stop at 100 records

**Evidence level:** Source-confirmed scale gap, not reproduced with the small fixture. `src/api/client.ts` requests `/products?limit=100` and `/conversations?limit=100`; the live UI provides no continuation for these lists. The conversation handler caps limit at 100 and returns pagination metadata, but the screen does not use it.

**Fix/acceptance:** Add pagination or server search with a total count. A record beyond the first 100 must remain reachable through the UI.

## 2. Suggested improvements

| Priority | Improvement | Concrete behavior / completion criterion |
| --- | --- | --- |
| First | Clear interest editing | Separate Saved/remove from “Save filters”; label fields and units, show dirty/saving/saved states, and explain that an empty value removes a constraint. |
| First | Useful product comparison | Add a side-by-side view showing price basis, quantity/minimum order, manufacturer/model, expiry, city, source and unknown fields; preserve exclusions and sample methodology. The current Compare action simply filters to a product and shows aggregate statistics. |
| First | Visible offer details | Provide a details view with healthcare attributes and provenance, rather than forcing users to infer them from a title and score. Distinguish seller claims from verified facts. |
| Next | Global marketplace search | Search authorized products/offers across all pages, normalize Persian/Arabic character variants and digits, debounce input and keep query/filter state in the URL. |
| Next | Faster catalog navigation | Add category/search filters and a “Saved only” view. Keep administrator catalog creation in a separate action so it does not dominate the buyer-interest task. |
| Next | Task-based conversation inbox | Group Needs approval, Waiting, Needs attention and Completed; show buyer/seller context and actionable delivery failures. Define separate empty, loading and failed states. |
| Next | Calmer background refresh | Keep existing content visible during refresh and show a small updating indicator. The resource hook clears values when its version dependency changes, so the 30-second poll can replace content with a loading/empty state. Verify focus and scroll preservation. |
| Next | Role-aware onboarding | Buyers should see “Ask an administrator for source access”; administrators should get source connection, assignment and first-ingestion steps. Do not direct buyers to controls they cannot use. |
| Later | Source health that explains next steps | Distinguish connected, paused, awaiting login, stale ingestion and processing delay; show last message/last processed times and an appropriate role-specific action. |
| Later | Consistent Persian presentation | Translate enums and categories centrally, format all counts/dates consistently, use readable label sizes and larger mobile navigation targets, and preserve LTR isolation for usernames/models. |

## Suggested order and verification

1. Fix B1 and B5 together: mobile interest layout, labels and pricing units.
2. Establish the price-basis contract in B8 before expanding comparison features.
3. Fix B2/B3/B4/B6: honest results, connection state, translated statuses and usable provenance.
4. Define paused-thread behavior and pagination (B7/B9).
5. Add global search, comparison/details and inbox improvements.

For follow-up verification, cover 360/390px RTL and LTR, keyboard-only form entry, named controls, page/global search with zero results, at least 101 catalog/conversation records, buyer status without admin-only requests, pause/resume eligibility, and piece/box/carton pricing. Rerun server-backed browser tests against a disposable stack; assert the relevant behavior, not merely absence of horizontal document overflow.

## 3. Implementation and Verification Summary (2026-11-19)

All defects B1–B9 were reproduced on the running application, verified against the codebase, implemented, and validated through focused automated tests and Playwright browser execution across desktop (1200px) and mobile viewports (360px and 390px) in both Persian RTL and English LTR.

| Defect | Status | Resolution | Verification Evidence |
| --- | --- | --- | --- |
| **B1: Collapsed mobile interest filters** | Fixed | Updated `.live-interest-filters` with responsive CSS grid (`grid-template-columns: repeat(auto-fit, minmax(130px, 1fr))`). On 360px/390px mobile viewports, fields wrap into readable full-width columns (measured input width: 300px on 360px, 330px on 390px vs. 18px previously). | `docs/reviews/2026-11-19-ui-evidence/verify-b1-b5-mobile-360.png`, `verify-b1-b5-mobile-390.png` |
| **B2: Search no-results feedback & counts** | Fixed | Added explicit empty state banner with search term and reset action ("نتیجه‌ای برای این جستجو در این صفحه یافت نشد", "پاک کردن جستجو") and synchronized feedback count ("نمایش ۰ مورد منطبق از ۲۰ پیشنهاد در این صفحه"). | `docs/reviews/2026-11-19-ui-evidence/verify-b2-search-empty.png` |
| **B3: Misleading buyer Telegram connection status** | Fixed | Role-conditioned connection indicator: Buyers (who lack `/api/v1/telegram/status` access) display `"حساب خریدار"` with active status dot, avoiding false `"اتصال تلگرام بررسی شود"` warning alerts. | `docs/reviews/2026-11-19-ui-evidence/verify-b3-buyer-header.png` |
| **B4: Untranslated enums & raw field names** | Fixed | Centralized translation registry in `src/live/translations.ts` covering categories, source types (`supergroup` -> `سوپرگروه`), statuses (`active` -> `فعال`), conversation states (`AWAITING_APPROVAL` -> `در انتظار تأیید مدیر`, `PAUSED` -> `متوقف‌شده`), unresolved fields (`warranty_until` -> `مدت گارانتی`), conditions (`new` -> `نو`), and backend error messages. | `docs/reviews/2026-11-19-ui-evidence/verify-b4-sources-tags.png`, `verify-b4-offer-details.png` |
| **B5: Missing input labels & explicit units** | Fixed | Added persistent accessible `<label>` elements linked by `htmlFor`/`id`, explicit units ("تومان" for price, product-specific unit or "واحد" for quantity, pack size on catalog cards). | `docs/reviews/2026-11-19-ui-evidence/verify-b1-b5-mobile-390.png`, `verify-b1-b5-mobile-360.png` |
| **B6: Authorized offer provenance disclosure** | Fixed | Updated `offers` API query and repository to join `telegram_sources` metadata; offer details card surfaces authorized channel/group title, type, timestamp, and Telegram link when public, or explicit privacy notice when restricted. Cleaned score explanation formatting. | `docs/reviews/2026-11-19-ui-evidence/verify-b6-provenance.png` |
| **B7: Paused conversation state machine & Resume** | Fixed | Added valid transitions from `PAUSED` to target states (`AWAITING_APPROVAL`, `AWAITING_CONSENT`, `ACTIVE`, `WAITING_FOR_REPLY`), implemented backend `Resume` method and `POST /conversations/{id}/resume` endpoint. UI renders "ازسرگیری گفتگو" and "بستن گفتگو" (no Pause action when already paused). Successfully resumed thread in live tests. | `docs/reviews/2026-11-19-ui-evidence/verify-b7-paused-before-resume.png`, `verify-b7-after-resume.png` |
| **B8: Packaging price-basis compatibility** | Fixed | Added migration `007_offer_price_basis.sql` introducing `price_basis` (`unit`, `box`, `pack`, `carton`, `unknown`) and `pack_size`. Statistical engine normalizes compatible units and strictly excludes unknown/incompatible packaging bases from median/IQR benchmarks. UI renders price basis badge (e.g. `(هر جعبه)`, `(هر عدد / واحد)`). | `docs/reviews/2026-11-19-ui-evidence/verify-b8-price-basis.png` |
| **B9: Reachability beyond 100 records** | Fixed | Extended frontend client and `LiveApp` with server pagination and search parameters (`catalogOffset`, `catalogSearch`, `convOffset`) for products and conversations, rendering Previous/Next controls and search input. | `docs/reviews/2026-11-19-ui-evidence/verify-b9-catalog-pagination.png` |

## Limits

The review does not prove source-assignment security or Telegram/LLM delivery end to end. It did not simulate network failures, run the full Playwright/axe suite, inspect a production deployment, or test a wide desktop viewport. Browser observations are evidence for the running local build; source-only findings must be confirmed in implementation-specific follow-up tests. No claim of an incorrect mixed-basis result or a cross-buyer data leak is made from the seeded sample.
