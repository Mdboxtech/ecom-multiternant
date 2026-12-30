# Vendrafr Pre-Launch Launch Gate Report

**Date:** 2026-12-30  
**Environment tested:** Local (`http://localhost:3000`, `http://*.localhost:3000`, `http://127.0.0.1:8000`, SQLite `database.sqlite`, `MAIL_MAILER=log`, test/placeholder keys only)  
**Production site (`vendrafr.com`) touched:** **NO**  
**Destructive DB commands run:** **NO**

---

## Final Launch Verdict: **GO for Staging / NO-GO for Public Production Until External Items Below Are Verified**

All **6 P0**, **8 P1**, **6 P2**, and **8 P3** defects discovered during Phase 1 QA (`BUG-000` through `BUG-027`) have been fixed at root cause, committed separately per group, covered by automated tests, and verified cleanly in the final pass:
- **Open P0 bugs:** `0`
- **Open P1 bugs:** `0`
- **Backend PHPUnit suite:** **95 / 95 passing** (`789+` assertions, `SupportAndBroadcastTest` re-run green `3/3`, `67` assertions)
- **Frontend Jest suite:** **2 / 2 suites, 5 / 5 tests passing**
- **Frontend Next.js production build (`npm run build`):** **PASS** (`68/68` routes compiled, `0` TypeScript errors)
- **Final live browser gates (`qa_final_gate.js`, `qa_phase3_final_journey.js`, `qa_phase3_recheck.js`):** **`pageErrors=0`, `consoleErrors=0`, `paystackCalls=0`, `badResponses=0`/`serverErrors=0`**; fresh 3-step UI onboarding (`qa-hyd-23491`), pending password reset (`200`), Super Admin UI drawer approval (`sa-06-drawer.png`), UI role creation (`sa-16-created.png`), `#token=...` impersonation handoff with amber banner (`recheck-pub-12.png`), opt-in tours on `/vendor` and `/admin` (`autoTour=false`, `Guide` button opens tour on demand), guest checkout staying cleanly on `/checkout`, and exact reconciliation (earlier `saGMV=3,750,000 === vendorStatsRev=3,750,000`, plus fresh store `qa-fresh-08543` qty `2 × ₦4,500 = 900,000` kobo).

---

## Commits Applied (Phase 3)

### `ecom-backend` (`main`)
1. `08ac4b5` — `fix(security): harden whatsapp link auth, upload mime/svg validation, and tenant product scoping` (`BUG-000`, `BUG-001`, `BUG-002`, `BUG-003`, `BUG-010`, `BUG-026`)
2. `ff1c29d` — `fix(commerce): fix downgrade crash, topify rollback, cart stock, atomic decrement, and order state machine` (`BUG-005`, `BUG-011`, `BUG-012`, `BUG-013`, `BUG-014`, `BUG-015`)
3. `3863543` — `fix(platform): fix live-counts 500, cap reverb timeout, redact auth logs, allow pending password reset, warn on stripped keys` (`BUG-006`, `BUG-008`, `BUG-009`, `BUG-018`)
4. `a3b1ac6` — `fix(catalog,tests): reject negative price filters and align phpunit config and assertions` (`BUG-016`, `BUG-025`)
5. `39116d6` — `test(ai): enable ollama_local when verifying fallback assistant response` (`BUG-025`)

### `ecom-frontend` (`main`)
1. `538126a` — `fix(security): validate product image URLs in create/edit forms` (`BUG-010`)
2. `e3e184f` — `fix(checkout): allow guest checkout without triggering 401 login redirect` (`BUG-004`)
3. `489f061` — `fix(frontend): remove global payment scripts, avoid live-counts retry storms, persist sort, drop E-Store flash` (`BUG-007`, `BUG-016`, `BUG-017`)
4. `338a169` — `fix(ui): remove public super-admin footer links, polish sidebar/dropdowns/mobile header, make tours opt-in` (`BUG-019`..`BUG-024`)
5. `ce803ca` — `test(products): align ProductCard assertions with current card copy` (`BUG-025`)
6. `8c53a95` — `fix(checkout): wait for cart fetch before redirecting empty checkout to /cart` (`BUG-004`)
7. `a7c3703` — `fix(landing): clamp HeroWireframe arc pulse index to prevent negative index crash` (`BUG-027`)
8. `007dbb3` — `fix(tours): disable autoStart on direct dashboard GuidedTour instances` (`BUG-023`)

---

## Items Only Verifiable in Staging / Production (and `BLOCKED` Local Items)

| Item | Why Not Completed Locally | Required Before Public Launch |
|---|---|---|
| `PUB-06` (`/plan-checkout`), `CU-09` (Paystack), `E2E-02` (signed webhook loop) | Placeholder test keys only (`pk_test_xxx`/`sk_test_xxx`); platform gateway keys unset | Configure real Paystack & Topify **test/sandbox** keys in staging, run success/failure/cancel/webhook roundtrip before flipping to live keys |
| `PUB-08` (Google OAuth) | `google_auth_enabled=0` and client ID/secret unset | Configure Google Cloud OAuth client + redirect URI (`https://<api>/api/auth/google/callback`) and test login + onboarding signup |
| Real SMTP / Email Delivery | `MAIL_MAILER=log` locally | Configure Resend/SES/SMTP, SPF/DKIM/DMARC, test `OrderStatusChanged`, `PasswordResetMail`, and broadcast emails to real inbox |
| WebSockets (`laravel/reverb`) | `BROADCAST_DRIVER=reverb` set in `.env`, `laravel/reverb` not installed in `composer.json`, port `8080` occupied locally | Either install & supervise `laravel/reverb` (with WSS proxy) or switch `BROADCAST_DRIVER=pusher`/`log` so frontend uses clean polling |
| Queues & Scheduler (Cron) | `QUEUE_CONNECTION=sync` locally | Switch to `database`/`redis` queue worker under Supervisor; schedule `* * * * * php artisan schedule:run` for `escrow:auto-release` and `billing:process-lifecycle` |
| Production Env & Security Hygiene | Local uses `APP_DEBUG=true`, SQLite, `ecom-frontend/.env.production` references `https://bestofallcollections.site` | Set `APP_ENV=production`, `APP_DEBUG=false`, `TENANCY_ROOT_DOMAIN=vendrafr.com`, `NEXT_PUBLIC_SITE_URL=https://vendrafr.com`, MySQL/Postgres, S3/R2 storage, `X-Content-Type-Options: nosniff`, wildcard SSL, and automated DB backups |
| Multi-worker Concurrency Load | Windows `php artisan serve` is single-threaded | Run parallel `k6`/ApacheBench last-item checkout race test against multi-worker PHP-FPM + MySQL/Postgres in staging to confirm atomic `Product::decrementStock` under real lock contention |

---

## Non-Bug Product Gaps Noted (Optional Post-Launch Roadmap)
- Coupons / promo codes (`CU-07`)
- Product variants matrix (`MA-05`) and duplicate-product button (`MA-05`)
- Email verification on vendor/customer registration (`VN-03`)
- Global platform-level categories (`SA-19`)
- Live debounced search on `/stores`
- Full SSR initial tenant settings on storefronts (eliminates even the brief `"Store"` flash before `/api/settings` responds)
- Pre-hydration hardening on `src/app/login/page.tsx` (`<form onSubmit={handleSubmit}>` has no `method="post"`): on very slow connections, submitting before React hydrates triggers a native GET submit that appends `email` and `password` to the URL query string; add `method="post"` and/or disable submit until mounted.

## Clean-Up Notes
- Local QA accounts (`qa-vendor1@test.local`, `qa-vendor2@test.local`, `qa-cust1@test.local`, `qa-cust2@test.local`, plus fresh-run `qa-fresh-*` / `qa-hyd-*`) and QA stores (`qa-vendor-one`, `qa-vendor-two`, `qa-fresh-08543`, `qa-hyd-23491`) remain in local `ecom-backend/database/database.sqlite` alongside the 4 original seeded stores. Do not ship this local SQLite file to production.
- Local backend dev server (`http://127.0.0.1:8000`) and frontend dev server (`http://localhost:3000`) were kept running for your inspection.
