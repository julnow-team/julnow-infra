# JulNow: project state

Read this file first in every new session. Update it at the end of every session (see the last section).
Last update: 2 Jan 2027. Demo: 9 Jan 2027, one laptop.

Never write a secret, password, token, card number or OTP code in this file, in a chat, or in a commit.

## 1. Roles

- **Lead** (Claude Code, this window): writes code, opens PRs, reports.
- **Reviewer**: a fresh agent (Opus) with the local agent file `.claude/agents/reviewer.md` (not in Git), for auth, security, payment, DB and secrets. It must not be the agent that wrote the code.
- **Planner** (Claude chat, with Sopheak): plans, reviews PRs and decisions, writes prompts. Sopheak pastes reports between the two.
- **Sopheak (TUN Sopheak)**: team leader, backend lead, owns the admin web. Reads Khmer and English. Reply in Khmer (technical terms in English) or English.
- **Team (8 members)**: UI polish, Khmer/English text check, test checklist, bug reports, Figma-based UI on the phone and web. Members do **not** do backend, auth, payment, DB or secrets work unless Sopheak says so.

## 2. Standing rules (always)

- Code must not look AI-generated. Write it like a human, follow the existing structure, short comments in simple words on the main parts only.
- No Claude or AI mention and no co-author line in commits or PRs.
- PowerShell commands given to Sopheak must also copy the output to the clipboard: `| Tee-Object -Variable out; $out | Set-Clipboard` (wrap several statements in `& { ... }`).
- Token saving: max 2 or 3 agents, Sonnet writes, one Gradle or Docker build at a time, no emulator, agent reports max 5 lines.
- Every Proposal feature (FR-01 to FR-22) must really exist (real API, DB, screens). Only money is simulated (Mock Payment Gateway). Where a feature is not built yet, show a "Coming soon" marker. Never hide the button and never show fake data.
- Members' PRs: Lead reads them and Sopheak approves. Do not bypass with `--admin` for a member's PR. There is no CI yet (section 9).
- No direct push to `main`. Branch `feature/<ID>-short-name`, one task per branch, PR.
- Do not run `docker compose down -v` or delete volumes, photos, branches or the database without asking.

## 3. Architecture

Spring Boot microservices with MyBatis and Flyway: auth 8081, listing 8082, booking 8083, gateway 8090 (the only entry to the services). React admin web. Flutter mobile app. Postgres. Repos are under `julnow-team` (auth-service, listing-service, booking-service, gateway, admin-web, mobile, infra). Docs are in `julnow-infra/docs/` (SETUP, WORKFLOW, RULES, CONVENTIONS, DB-MAP, DEMO, FIGMA-GAP). The API contract is `julnow-admin-web/docs/api-contract.md`. BACKLOG and the task plans are local on the Lead laptop (`.claude/plans/`), not in Git.

- Internal calls use `X-Internal-Secret` (`INTERNAL_API_SECRET`, at least 32 bytes). `/internal/**` is not routed by the gateway.
- The gateway checks the token and sets the `X-User-*` headers. Only the gateway may be reachable from outside.
- Emails are simulated by the `outbox` table.

## 4. Decisions taken

Billing:
- Plans: TRIAL (14 days, limit 5, no card), STARTER $15/month (limit 5), PRO $29/month (limit 10). Statuses TRIALING, ACTIVE, PAST_DUE, EXPIRED.
- Yearly PRO is cut (periods are fixed 30 days). Write it as future work in the defense documents.
- Mock test cards: one number succeeds, one is declined, one has no funds, any other number gives 400 `TEST_CARD_ONLY`. Only brand and last 4 digits are stored.
- Late payment: 3 days of grace, billing job charges days 0 to 2, then EXPIRED and the owner's listings are paused (reason BILLING).
- Admin billing (S3): 7 read endpoints with `PAYMENTS_VIEW`, actions with `PAYMENTS_MANAGE`. Every one of them re-checks in the DB that the caller is an active admin with that permission.
- S3b (planned, not built): retry-payment, extend-grace, change-plan (at next renewal, `next_plan_code`), cancel, reactivate, edit plan, migration V15. Reactivate only if the newest closed invoice is FAILED with `attempt_count` of 1 or more. Retry-payment and reactivate share one limit: 2 admin charges per subscription in 24 hours, counted from `audit_logs`, declined ones count too (409 `RETRY_LIMIT`). The contract still says retry-payment only, it is fixed in the S3b docs PR. Its SQL is on a local branch only as V14, never run, never pushed, and gets the number V15: auth V14 is for the profile photos (UI2). V11 and V12 stay unused: V13 has run, so Flyway refuses a lower number. Next free numbers: auth V16, listing V7, booking V3.
- Audit logs: `detail` JSON built with Jackson; money as BigDecimal; list search with `#{}` and escaped LIKE.

Other:
- Admin 2FA (TOTP), reviews, chat, notifications, report/block, tenant roster, audit log page: not built. Decide at the 3 Jan meeting what to cut.
- Members get demo accounts; the demo data is seeded by `DemoUserSeeder` (profile `dev`, never staging or prod). With Docker the demo password comes from `.env`, without Docker from `application-dev.yaml` of auth-service. Never write it here.

## 5. Status on 2 Jan 2027

Done and merged to `main`: auth, profile, users API, listings, wishlist, photos API, bookings, stats, plans and mock payments (S0 to S2), admin billing read side (S3a), team demo accounts (D1), mobile screens for auth, home, detail, booking, My Booking, owner mode, favorites, profile, plans, release APK, "Coming soon" markers for features without an API, Home like Figma (picked province, newest properties carousel, Near You), side menu with profile and dark mode, profile photo and cover (UI2, not tested on a phone yet, flow 21 of TEST-CHECKLIST), floating tab bar for tenant and owner, one icon set, admin pages for Users, Listings, Overview, Subscriptions, Invoices, Plans, Docker for the whole demo (one command), only open on this laptop (`start-demo.ps1` too).

Not built: Featured properties (the app is ready and shows them when the API sends `isFeatured`, see the contract; listing-service and a way for the admin to set it are missing), Reviews API, Notifications API, Chat API, Report/Block API, Tenant Roster, Audit log API, Admin 2FA, S3b actions, P2 (pay a booking with the test card and a receipt), staging server.
Profile photos in the admin web: Users shows them. Listings, Subscriptions and Payments show the icon or "-", their APIs send no photo. An admin can't set an own photo.
Not built (UI waits for the API): Reviews, Notifications, Chat, Report/Block screens, Admin Reports, Audit log, Analytics and Settings pages (only Settings > Plans is there). They show "Coming soon".
Mobile screens that are PARTIAL or MISSING against Figma: see `julnow-infra/docs/FIGMA-GAP.md`. The owner side is the weakest part (the tab bar is only on My Properties, Dashboard and Roster open "Coming soon", no Check in).

Suggested priority if time allows: S3b, P2, Report/Block + Reports page, Notifications. The rest only after the demo.

Team tasks are tracked in Sameakki (sameakki.onrender.com). Sopheak updates it by hand. Members' new UI tasks are T89 onwards (Figma-based, with an existing API): owner tab bar and side menu (mostly done on 1 Jan, check before starting), add-listing dropdowns, favorites search and groups, booking QR code, help and terms pages, admin Back/page-number fix, owner dashboard, Docker test.

## 6. Security

- The credentials of the dev profile are for the demo only.
- Keep 8090 and 5173 on 127.0.0.1.
- After the demo: replace the dev secrets, and add a secret between the gateway and the services (W38).

## 7. Schedule

- 31 Dec: original feature freeze. Moved to **3 Jan** at the team meeting (confirm there).
- 1 to 6 Jan: testing and bug fixes (TEST-CHECKLIST.md: 21 flows, two testers for each). No feature work until the phone test is done.
- 7 to 8 Jan: rehearsal and a backup video.
- 9 Jan: demo. Reset the demo data before the rehearsal (DEMO.md section 5 deletes the database, so back it up first). Auth must start on or after 27 Dec so the demo trials last until about 10 Jan.

## 8. How to run the demo

Docker is the main way. The full steps are in `julnow-infra/docs/DEMO.md` (quick start).
1. `.env` in `julnow-infra` with `INTERNAL_API_SECRET`, `JULNOW_DEMO_PASSWORD`, `PHOTOS_DIR` (and optional `DEMO_BIND_ADDRESS`). Copy `.env.example`. Never commit `.env`.
2. `docker compose up -d --build` (the first build takes about 18 minutes).
3. Admin web: http://localhost:5173. Gateway: http://localhost:8090.
4. Phone: `flutter build apk --debug --dart-define=API_URL=http://127.0.0.1:8090`, install it, then `adb reverse tcp:8090 tcp:8090` (the network config of a release build does not allow 127.0.0.1).
5. Admin login needs an OTP. Read it from the auth log: `docker compose logs auth`.
6. `start-demo.ps1` is the fallback. Never run it together with the Docker services, it only uses the Postgres container.

Demo story owners: Sok Dara (PRO, 9 of 10 listings) and Chan Vuthy (trial at the limit). The billing job then shows three cases: Kim Neang renews, Meas Rithy becomes PAST_DUE, Chea Sokun goes from PAST_DUE to EXPIRED and the 2 listings are paused.

## 9. Open decisions

- Freeze date and what to cut (decide on 3 Jan).
- S3b before or after the demo (Lead and planner lean to after the demo, because it touches payment and the DB).
- Which backend tasks members may take (default: none; Lead does all backend).
- What "Apply" and the "Paid" ribbon on My Properties mean, whether "Free" on the Travel form is the fee, whether group chat stays (ask the design team).
- A simple CI (build and test) after the demo.

## 10. How to update this file

At the end of every session change only what is different: status in section 5, new decisions in section 4, security rules in section 6 (the repos are public: no details of a weakness, tell Sopheak instead), open decisions in section 9. Keep it short. Do not paste logs or secrets. If a decision changes, replace the old line, do not keep both.
