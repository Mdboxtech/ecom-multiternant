# Vendrafr Pre-Launch QA — Bug Log (Post-Phase 3 Status)

Severity definitions:
- **P0:** security, money or data loss, or the app is unusable
- **P1:** a core feature is broken
- **P2:** feature works partly or has a workaround
- **P3:** visual or wording

| ID | Severity | Status | Summary | Fix Commit / Verification |
|---|---|---|---|---|
| BUG-000 | **P0** | **FIXED & VERIFIED** | Unauthenticated `GET /api/orders/{id}/whatsapp-link` leaked full customer PII on `paid` orders. | `ecom-backend@08ac4b5` · `SecurityHardeningTest` · live `unauth=401, owner=200` |
| BUG-001 | **P0** | **FIXED & VERIFIED** | `POST /api/admin/upload` accepted HTML/JS spoofed as `.png` (`201`). | `ecom-backend@08ac4b5` · `finfo` + `getimagesize` · live `spoofedPng=422, validPng=201` |
| BUG-002 | **P0** | **FIXED & VERIFIED** | Enterprise plan allowed active `.svg` XSS uploads (`201`). | `ecom-backend@08ac4b5` + local DB plan updated · live `svg=422` |
| BUG-003 | **P0** | **FIXED & VERIFIED** | Cross-tenant `category_id` IDOR on `POST`/`PUT /api/admin/products`. | `ecom-backend@08ac4b5` · tenant-scoped `Rule::exists` · live `postCross=422, putCross=422` |
| BUG-004 | **P0** | **FIXED & VERIFIED** | Guest `/checkout` redirected to `/login` (`401 /api/user/addresses`) and then prematurely to `/cart` before cart fetch finished. | `ecom-frontend@e3e184f`, `ecom-frontend@8c53a95` · live `final-guest-checkout.png` stayed on `/checkout`, `0` 401s |
| BUG-005 | **P0** | **FIXED & VERIFIED** | `BillingLifecycleService::downgradeToFree` threw HTTP `500` (`Undefined variable $bonusKeepMb`). | `ecom-backend@ff1c29d` · `BillingLifecycleAndBackupTest` passed |
| BUG-006 | **P1** | **FIXED & VERIFIED** | `config/broadcasting.php` Reverb timeout ignored by Pusher -> 30s hang per recipient (`cURL error 28`). | `ecom-backend@3863543` · capped `timeout`/`curl_options` · ticket creation dropped from 120s+ hang to `8.9s` (4 notifications) — note: `laravel/reverb` is still not installed in `composer.json` (see launch report) |
| BUG-007 | **P1** | **FIXED & VERIFIED** | Global Paystack/Topify inline `<Script>` tags threw 29× `pageerror`s and `400 api.paystack.co` on every page. | `ecom-frontend@489f061` · live `paystackCalls=0` across all pages |
| BUG-008 | **P1** | **FIXED & VERIFIED** | `GET /api/platform/admin/live-counts` crashed `500` (`Class "App\Models\AppNotification" not found`) + 3× retry storm. | `ecom-backend@3863543`, `ecom-frontend@489f061` · live `status=200`, badges rendered (`7`, `2`, `1`, `2`) |
| BUG-009 | **P1** | **FIXED & VERIFIED** | Pending/rejected/suspended vendors blocked (`403`) from `/forgot-password` & `/reset-password`. | `ecom-backend@3863543` · live `luxe-atelier` `status=200` |
| BUG-010 | **P1** | **FIXED & VERIFIED** | Product `images[]` accepted `javascript:alert(1)` (`201`). | `ecom-backend@08ac4b5`, `ecom-frontend@538126a` · live `jsImg=422` |
| BUG-011 | **P1** | **FIXED & VERIFIED** | `TopifyService::initializePayment` ignored API failure, created orphan orders, and stole stock (`201`). | `ecom-backend@ff1c29d` · live `status=500`, `orders=5->5`, `stock=1` preserved |
| BUG-012 | **P1** | **FIXED & VERIFIED** | Cumulative cart adds (`1+1` on `stock=1`) and session merge bypassed stock checks. | `ecom-backend@ff1c29d` · live `add1=200, add2=400` |
| BUG-013 | **P2** | **FIXED & VERIFIED** | No order state machine (`completed → pending` `200`) and cancelling never restored stock. | `ecom-backend@ff1c29d` · live `paidToPending=422, cancel=200, stock=4->5, cancelToComp=422` |
| BUG-014 | **P1** | **FIXED (code + unit test)** | Non-atomic `Product::decrementStock` read-then-decrement (multi-worker race `unverified` on single-threaded dev server). | `ecom-backend@ff1c29d` · replaced with atomic conditional SQL `where('stock', '>=', $qty)->decrement(...) === 1` · `CheckoutInventoryIntegrityTest` passed |
| BUG-015 | **P2** | **FIXED (code + unit test)** | `PaystackService::verifyPayment` did not reconcile order/payment status; webhooks used `<` and skipped currency check. | `ecom-backend@ff1c29d` · `CheckoutInventoryIntegrityTest` passed (live sandbox payment still `BLOCKED`) |
| BUG-016 | **P2** | **FIXED & VERIFIED** | Negative `min_price`/`max_price` accepted (`200`); `/products` `syncUrl` dropped `sort`. | `ecom-backend@a3b1ac6`, `ecom-frontend@489f061` · live `negMinPrice=422` |
| BUG-017 | **P2** | **FIXED** | Storefront flashed hardcoded `"E-Store"` before tenant theme hydrated. | `ecom-frontend@489f061` · replaced default with neutral `"Store"` (full SSR tenant settings optional future polish) |
| BUG-018 | **P2** | **FIXED** | `laravel.DEBUG` logged signed Pusher URL query string (`auth_key`/`auth_signature`); `VendorPortalController` silently stripped unapproved keys. | `ecom-backend@3863543` · query strings redacted; `warnings[]` returned and tested in `VendorPortalTest` |
| BUG-019 | **P3** | **FIXED & VERIFIED** | Public footer exposed `/super-admin/*` links. | `ecom-frontend@338a169` · live `footerExposesSuperAdmin=false` |
| BUG-020 | **P3** | **FIXED & VERIFIED** | Super Admin sidebar clipped `Roles & Permissions` above user card at `1440×900`. | `ecom-frontend@338a169` · `final-sa-dash.png` shows `Roles & Permissions` fully visible |
| BUG-021 | **P3** | **FIXED & VERIFIED** | `/super-admin/notifications` Category dropdown truncated (`Announcem...`). | `ecom-frontend@338a169` · `final-sa-notif.png` shows `Announcement` cleanly |
| BUG-022 | **P3** | **FIXED** | `/super-admin/roles` `New Role` / `Add Staff` enabled while loading. | `ecom-frontend@338a169` · buttons disabled while `loading` |
| BUG-023 | **P3** | **FIXED & VERIFIED** | Auto-launching blocking spotlight tours across `/vendor/*` and `/admin/*` tabs (overlapping text on `/vendor/profile`). | `ecom-frontend@338a169` + `007dbb3` · `recheck-vendor-no-tour.png`, `recheck-vendor-guide-open.png`, `recheck-admin-no-tour.png` (`autoTour=false`, `Guide` button opens on demand) |
| BUG-024 | **P3** | **FIXED & VERIFIED** | Mobile trust banner truncated awkwardly at `375×812`. | `ecom-frontend@338a169` · `verify-mob-store.png` clean |
| BUG-025 | **P3** | **FIXED & VERIFIED** | `phpunit.xml` missing `tests/Unit` dir + 3 stale PHPUnit assertions + 3 stale `ProductCard.test.tsx` assertions. | `ecom-backend@a3b1ac6`, `ecom-backend@39116d6`, `ecom-frontend@ce803ca` · PHPUnit `95/95`, Jest `5/5` |
| BUG-026 | **P2** | **FIXED & VERIFIED** | `Admin\ProductController::bulk*` accepted cross-tenant IDs returning `200 count=0`. | `ecom-backend@08ac4b5` · live `bulkCross=422` |
| BUG-027 | **P2** | **FIXED & VERIFIED** | `HeroWireframe.tsx` `drawGlobe` threw `TypeError: Cannot read properties of undefined (reading '0')` when `u` went negative on first frame. | `ecom-frontend@a7c3703` · live `pageErrors=0` |

**Open P0 bugs:** `0`
**Open P1 bugs:** `0`
**Open P2/P3 bugs:** `0` (note: pre-existing orphan test Order #1 created during Phase 1 `BUG-011` reproduction remains in local SQLite dev DB — harmless test record; clean before staging export if reusing DB).
