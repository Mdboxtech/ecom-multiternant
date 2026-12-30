# Vendrafr Pre-Launch QA — Fix Plan (Phase 2)

> [!IMPORTANT]
> **Awaiting approval before editing any application code.**
> Once approved, each group will be fixed at its root cause, covered by automated tests (for every P0 and P1), verified by re-running browser/API reproduction steps, and committed separately.

---

## Dependency-Ordered Fix Groups

### Group 1 — **P0: Critical Security & Data Isolation** (`BUG-000`, `BUG-001`, `BUG-002`, `BUG-003`, `BUG-010`)
- **Root cause:**
  - `WhatsAppController::generateLink` skips authorization when `$authUser === null` (unauthenticated PII exposure on `paid` orders).
  - `UploadController::store` trusts filename extension only, allowing HTML/JS disguised as `.png` and unsanitized `<script>`/`.svg` uploads on Enterprise plan.
  - `Admin\ProductController` uses unscoped `exists:categories,id` on `store`/`update` and unscoped `exists:products,id` on `bulk*`, plus accepts arbitrary strings in `images.*` (including `javascript:`).
- **Files affected:**
  - `ecom-backend/app/Http/Controllers/Api/WhatsAppController.php`
  - `ecom-backend/app/Http/Controllers/Api/Admin/UploadController.php`
  - `ecom-backend/app/Http/Controllers/Api/Admin/ProductController.php`
  - `ecom-backend/database/seeders/PlanSeeder.php` (remove `svg` from default allowed types or sanitize)
  - `ecom-frontend/src/app/admin/products/create/page.tsx` (and `edit/page.tsx` URL validation helper)
- **Proposed fix:**
  1. Require `auth:sanctum` (or signed ephemeral token for guest success page) in `WhatsAppController::generateLink`; strictly verify `user_id === auth->id || isAdmin()` and matching `tenant_id`.
  2. In `UploadController::store`, inspect actual file bytes with `finfo`/`getimagesize()` (reject spoofed images/videos where detected MIME doesn't match allowed extension), reject executable/HTML content, and block active `svg` uploads (or sanitize with strict whitelist + serve via `Content-Disposition: attachment` & `X-Content-Type-Options: nosniff`). Also verify server nginx sets `X-Content-Type-Options: nosniff`.
  3. Scope `category_id` validation to current `tenant_id` (`Rule::exists('categories', 'id')->where('tenant_id', $tenantId)`) on both `store` and `update`, and scope `bulkDelete`/`bulkActivate`/`bulkDeactivate` `ids.*` to `tenant_id` (`BUG-026`).
  4. Validate `images.*` (and frontend `addImageByUrl`) to allow only `http://`, `https://`, or safe relative `/storage/` paths (reject `javascript:`, `data:`, `vbscript:`).
- **Risk:** Low. Existing legitimate PNG/JPG/WebP/PDF uploads and URLs continue to work; only spoofed/cross-tenant/unsafe inputs are blocked.
- **Verification:** Re-run `qa_e_adversarial.js` & `qa_h_final.js` + add PHPUnit feature tests covering unauth WhatsApp PII block, spoofed PNG block, SVG XSS block, cross-tenant `category_id` 422, bulk ID scoping, and `javascript:` image URL 422.

---

### Group 2 — **P0: Guest Checkout Broken** (`BUG-004`)
- **Root cause:** `CheckoutPage` unconditionally calls `api.getAddresses()` on mount even when logged out; the backend returns `401`, and `api.ts`'s global `401` interceptor unconditionally redirects every page except `/login` and `/impersonate` to `/login`, kicking guests out of checkout (and losing subdomain tenant context during navigation).
- **Files affected:**
  - `ecom-frontend/src/app/checkout/page.tsx`
  - `ecom-frontend/src/lib/api.ts`
- **Proposed fix:**
  1. In `CheckoutPage`, only call `fetchSavedAddresses()` when an auth token is actually present; otherwise set `useNewAddress(true)` immediately with zero 401 request.
  2. In `api.ts`, add an opt-out flag (`skipAuthRedirect?: boolean`) and/or avoid hard-redirecting to `/login` on public storefront routes (`/`, `/products`, `/product/*`, `/cart`, `/checkout`, `/contact`) when no token was sent.
  3. Ensure tenant subdomain is preserved whenever redirecting to `/login`.
- **Risk:** Low. Logged-in users with expired tokens still get redirected cleanly from protected routes (`/account`, `/admin`, `/vendor`, `/super-admin`).
- **Verification:** Browser test in guest context on `qa-vendor-one.localhost:3000`: add item -> `/cart` -> `/checkout` -> confirm zero `401` requests, guest stays on `/checkout`, completes WhatsApp order end-to-end. Add Jest/unit or Cypress check.

---

### Group 3 — **P0/P1: Billing Downgrade Crash & Checkout / Inventory Integrity** (`BUG-005`, `BUG-011`, `BUG-012`, `BUG-013`, `BUG-014`, `BUG-015`)
- **Root cause:**
  - `BillingLifecycleService::downgradeToFree` omits `$bonusKeepMb` from the `DB::transaction` `use (...)` clause -> HTTP 500 on downgrade & grace-period expiry.
  - `TopifyService::initializePayment` never checks `$response->successful()`, creating orphan orders & stealing stock when the gateway call fails.
  - `CartService::addToCart` and `mergeSessionCart` don't enforce `(existing_qty + incoming_qty) <= stock`.
  - `Product::decrementStock` uses non-atomic PHP check instead of conditional SQL update.
  - `Admin\OrderController::updateStatus` lacks transition guards, doesn't restore stock on `cancelled`, and skips guest `customer_info['email']`.
  - `PaystackService::verifyPayment` returns data without marking the payment/order paid; webhook checks use `<` instead of `===` and ignore currency.
- **Files affected:**
  - `ecom-backend/app/Services/Billing/BillingLifecycleService.php`
  - `ecom-backend/app/Services/TopifyService.php`
  - `ecom-backend/app/Services/PaystackService.php`
  - `ecom-backend/app/Http/Controllers/Api/CheckoutController.php`
  - `ecom-backend/app/Services/CartService.php`
  - `ecom-backend/app/Models/Product.php`
  - `ecom-backend/app/Http/Controllers/Api/Admin/OrderController.php`
- **Proposed fix:**
  1. Add `$bonusKeepMb` to `use (...)` in `BillingLifecycleService::downgradeToFree`.
  2. In `TopifyService::initializePayment`, verify `$response->successful()` and presence of `access_code` or `checkout_url`; otherwise log (without secrets) and throw so `CheckoutController` rolls back DB transaction and returns error without consuming stock or clearing cart.
  3. In `CartService::addToCart` & `mergeSessionCart`, validate `($existingQty + $quantity) <= $product->stock`.
  4. Replace `Product::decrementStock` with atomic conditional SQL: `return self::where('id', $this->id)->where('stock', '>=', $quantity)->decrement('stock', $quantity) === 1;`.
  5. Add explicit allowed order status transition map (blocking `completed → pending` except admin override if needed, and atomically restoring stock inside transaction when transitioning to `cancelled` once); email guest `customer_info['email']` when `$order->user` is null.
  6. Update `PaystackService::verifyPayment` to reconcile payment/order status (idempotent, exact amount + currency match), and tighten webhook checks in both Paystack and Topify services (`(int) $data['amount'] === (int) $payment->amount` and currency match).
- **Risk:** Medium (touches checkout/order lifecycle). Mitigated by existing PHPUnit suite + new targeted regression tests.
- **Verification:** Re-run `BillingLifecycleAndBackupTest` (green!), `WebhookTest`, `CheckoutTest`, `CartTest`, plus new PHPUnit tests for Topify failure rollback, cumulative cart stock, atomic decrementStock, order cancel stock restore, state transitions, and Paystack verifyPayment.

---

### Group 4 — **P1: Super Admin Live Counts 500, Broadcast 30s Hang & Pending-Store Password Reset** (`BUG-006`, `BUG-008`, `BUG-009`, `BUG-018`)
- **Root cause:**
  - `StoreController::liveCounts` references nonexistent `\App\Models\AppNotification` -> HTTP 500 every 12s, multiplied 3× by `api.ts` 5xx retry storm.
  - `config/broadcasting.php` passes `client_options.timeout` instead of Pusher's `curl_options` / `timeout`, so every broadcast hangs **30s** when Reverb isn't running (`laravel/reverb` also missing from `composer.json`). And `AppNotificationService` logs raw Pusher exception message containing signed `auth_key`/`auth_signature`.
  - `ResolveTenant.php` omits `api/forgot-password` and `api/reset-password` from `$isAllowedPendingRoute`, blocking password resets for pending/rejected/suspended vendors.
  - `VendorPortalController::updatePaymentSettings` silently strips keys for unapproved gateways and returns `200`.
- **Files affected:**
  - `ecom-backend/app/Http/Controllers/Api/Platform/StoreController.php`
  - `ecom-backend/config/broadcasting.php`
  - `ecom-backend/app/Services/Notifications/AppNotificationService.php`
  - `ecom-backend/app/Http/Middleware/ResolveTenant.php`
  - `ecom-backend/app/Http/Controllers/Api/VendorPortalController.php`
  - `ecom-frontend/src/lib/api.ts` (avoid retrying 500 storms on background polls or cap retries cleanly)
- **Proposed fix:**
  1. Replace `\App\Models\AppNotification::where('user_id', $user->id)...` with `$user->unreadNotifications()->count()` (matching `NotificationController`).
  2. Configure short cURL timeouts in `config/broadcasting.php` (`timeout => 2`, `curl_options => [CURLOPT_CONNECTTIMEOUT => 1, CURLOPT_TIMEOUT => 2]`), redact query strings from broadcast error logs (`preg_replace('/\?.*$/', '', $msg)`), and document using `BROADCAST_DRIVER=log` when Reverb isn't installed/running (or queue broadcasts asynchronously).
  3. Add `'api/forgot-password'` and `'api/reset-password'` to `$isAllowedPendingRoute` in `ResolveTenant.php`.
  4. Return a clear `warning` or `403` when a vendor submits secret keys for an unapproved gateway (aligning with `VendorPortalTest` expectations or updating test once contract is chosen).
- **Risk:** Low. Huge immediate latency and stability win across `/super-admin`, `/vendor`, and `/onboarding`.
- **Verification:** Reload `/super-admin/*` and verify `live-counts` returns `200`, `POST /platform/vendor/tickets` completes in `<2s`, pending store `luxe-atelier` can request a password reset (`200`). Re-run `qa_a2_superadmin_full.js` cleanly with all modals + `SA-16` role CRUD.

---

### Group 5 — **P1/P2: Global Payment Script Errors, Brand Flash & Catalog Query Polish** (`BUG-007`, `BUG-016`, `BUG-017`)
- **Root cause:**
  - `layout.tsx` loads Paystack & Topify inline `<Script>` globally on every route instead of lazy-loading on checkout/wallet/plan-checkout pages.
  - Storefront `ThemeContext` renders hardcoded `"E-Store"` defaults before `/api/settings` responds.
  - `ProductController::index` allows negative `min_price`/`max_price`; `/products` `syncUrl` omits `sort`.
- **Files affected:**
  - `ecom-frontend/src/app/layout.tsx`
  - `ecom-frontend/src/lib/paystack.ts` & `ecom-frontend/src/lib/topify.ts` (ensure scripts load on demand only on payment pages)
  - `ecom-frontend/src/contexts/ThemeContext.tsx` / `TenantStorefront.tsx` (SSR initial tenant settings or neutral skeleton instead of `"E-Store"`)
  - `ecom-backend/app/Http/Controllers/Api/ProductController.php`
  - `ecom-frontend/src/app/products/page.tsx`
- **Proposed fix:**
  1. Remove global Paystack and Topify `<Script>` tags from `src/app/layout.tsx`; rely on `loadPaystackScript()` / Topify loader solely when opening checkout or wallet funding.
  2. Pass SSR-fetched public store settings into `ClientLayout` / `ThemeProvider` (or show a clean neutral skeleton while hydrating) so storefronts never flash `"E-Store"`.
  3. Validate `min_price` / `max_price` as `nullable|numeric|min:0` in `ProductController::index`, and preserve `sort` in `/products` URL query string.
- **Risk:** Low. Paystack/Topify still load smoothly when users actually reach `/checkout`, `/account/wallet`, or `/plan-checkout`.
- **Verification:** Confirm **0** `pageerror`s and **0** `paystack.co` calls across `/`, `/stores`, `/super-admin`, `/vendor`, `/admin`, `/products`. Confirm zero `"E-Store"` flash on `qa-vendor-one.localhost:3000/`.

---

### Group 6 — **P3: UI, UX, Hygiene & Test Suite Alignment** (`BUG-019`, `BUG-020`, `BUG-021`, `BUG-022`, `BUG-023`, `BUG-024`, `BUG-025`)
- **Root cause:** Minor layout/UX/hygiene defects + missing `tests/Unit` folder & 3 stale PHPUnit assertions.
- **Files affected:**
  - `ecom-frontend/src/components/platform/PlatformFooter.tsx` (remove public links to `/super-admin/*`)
  - `ecom-frontend/src/app/super-admin/layout.tsx` (add bottom padding/scroll cue so `Roles & Permissions` isn't clipped)
  - `ecom-frontend/src/app/super-admin/notifications/page.tsx` (widen `Category` select / stack cleanly on narrower cards)
  - `ecom-frontend/src/app/super-admin/roles/page.tsx` (disable `New Role` / `Add Staff` while loading)
  - `ecom-frontend/src/components/common/RouteSpotlightTour.tsx` (make tab tours opt-in via the `Guide` button, or single intro tour, and fix tooltip overlap on `/vendor/profile`)
  - `ecom-frontend/src/components/common/Header.tsx` (tighten mobile announcement bar copy / allow wrap or marquee cleanly)
  - `ecom-backend/phpunit.xml` + `tests/Feature/SuperAdminControlTowerTest.php`, `SupportAndBroadcastTest.php`, `VendorPortalTest.php`
- **Proposed fix:** Clean targeted UI polish + sync `phpunit.xml` (remove non-existent `tests/Unit` or create `.gitkeep`) and update the 3 test assertions to match the intended hardened behavior (CDN `s-maxage=30`, `ai_enabled=1` setup in AI test, approved gateway or explicit warning check in `VendorPortalTest`).
- **Risk:** Very low.
- **Verification:** Re-capture screenshots of every affected page at `1440×900`, `768×1024`, `375×812`, run full PHPUnit suite (`0 errors, 0 failures`), Jest tests, and Next.js production build (`npm run build`).

---

## Separate List: Missing Features & UX Suggestions (Not Bugs)

These were referenced in the QA checklist or observed as product gaps, **not defects in existing code**:
1. **Coupons / Promo Codes:** No model, controller, API route, or checkout UI exists yet.
2. **Product Variants (size/color/SKU matrix):** Products currently have a single SKU, price, and stock count (discounts via `compare_at_price` metadata *are* supported on create).
3. **Product Duplicate Action:** No "Duplicate" button in `/admin/products`.
4. **Vendor / Customer Email Verification:** Signups issue auth tokens immediately without requiring email verification (`email_verified_at` is only populated via Google OAuth).
5. **Global / Platform Categories:** Categories are tenant-scoped only.
6. **Live Search on `/stores`:** Directory search currently requires clicking the `Search` button rather than debounced live filtering.
7. **Admin Route Stealth / Rate Limiting:** Unauthenticated `POST /api/contact`, `POST /api/newsletter/subscribe` work cleanly, and `auth` routes are rate-limited — good baseline; consider confirming `APP_DEBUG=false`, `TENANCY_ROOT_DOMAIN=vendrafr.com`, `api_strict_origin_guard=true`, real SMTP, queue worker (`database`/`redis`), cron (`schedule:run`), backups, and SSL/domain DNS before launch.
8. **Production Reverb WebSockets:** Either install `laravel/reverb` (with Supervisor process on a free port) or switch `BROADCAST_DRIVER=pusher`/`log` so real-time notifications use polling cleanly with zero console WebSocket warnings.
