# Postman

Ready-to-send requests for admin login and stats, mobile sign up and profile, plan payments, categories, listings, photos, wishlist and bookings. Files are in [`postman/`](../postman).

## Import

1. Postman → **Import**, choose both files:
   - `postman/JulNow.postman_collection.json`
   - `postman/local.postman_environment.json`
2. Top right, pick the environment **JulNow local** (`baseUrl` = `http://localhost:8090`).

## What must be running

Requests go to the Gateway only. Start the database first ([SETUP.md](SETUP.md) A4).

| Folder | Services |
|---|---|
| Auth | Gateway, auth-service |
| Listing | Gateway, listing-service |
| Booking | Gateway, booking-service, listing-service |

## Run order

1. **Auth → Admin login.** In the body, replace `<your-password>` (the dev login is in [SETUP.md](SETUP.md) A5). `mfaToken` is saved for you.
2. Find the 6 digit code in the auth-service log: `OTP for admin@julnow.com: <code>` (only in dev).
3. **Auth → Admin MFA.** Replace `<code-from-log>` with the code and send within 5 minutes. `token` is saved for you.
4. **Auth → Current admin.** Uses `token`. It lives 60 minutes, then log in again.

**Admin auth stats**, **Admin listing stats** and **Admin booking stats** use the same admin `token`.
Auth and booking need the permission `OVERVIEW_VIEW`, listing needs `LISTINGS_VIEW`, without it the answer is `403`.
**Admin user stats** uses the admin `token` too and needs `USERS_VIEW`.

**Auth → Register** (mobile) is public. Replace `<your-password>`, and change the email and the phone each time (or remove the phone), a verified one gives `409`.
The same email works again after 60 seconds while it is not verified. A phone of another account that is not verified is free after 5 minutes.
Then take the code from the auth-service log, `OTP for <email>: <code>`, and send **Auth → OTP verify** with the same email and password. `token` is saved for you.
**Auth → User login** gets a new `token` later, with the email or the phone.
**Auth → Upgrade to owner** uses this token, starts the trial and saves the new `token`. It works once per user.
**Auth → My profile** and **Edit profile** use the token of a tenant or owner.
**Auth → Delete account** really deletes the account of that token, use a test tenant. Replace `<your-password>`.

**Auth → Add test card**, **Checkout** and **Pay invoice** need the token of an owner. Send them in this order and use the ids from the answers.
**My plan** shows the plan and the listing limit, also for an owner only. **Cancel plan** and **Resume plan** use the same token. **Admin run billing** needs the admin `token` and `PAYMENTS_MANAGE`.
Only the three test cards in the description work, never type a real one.
**Admin outbox** shows the simulated emails, it uses the admin `token` and needs `PAYMENTS_VIEW`.
**Admin subscriptions**, **Admin invoices**, **Admin plans** and their stats and detail requests use the admin `token` and need `PAYMENTS_VIEW`. For a detail, use an id from the list. The filters are under **Params**, switched off.

**Listing → Categories**, **Listings** and **Listing detail** are public, no login needed.

The wishlist requests (**Save to wishlist**, **Remove from wishlist**, **My wishlist**, **My wishlist ids**) need the token of a tenant or owner, not the admin one.

**Upload photo**, **Photo order** and **Delete photo** need the token of the OWNER of the listing. For the upload, open **Body** → **form-data** and pick a JPEG or PNG in the `file` row.
**Photo file** is public.

**Upload profile photo** and **Upload cover photo** need the token of a tenant or owner, and a JPEG or PNG in the `file` row. **Profile photo file** is public.

**Booking → Create booking** needs the token of a tenant or owner, not the admin one. booking-service and listing-service must run with the same `INTERNAL_API_SECRET` ([SETUP.md](SETUP.md) A4). Never put it in Postman.

Do not export and commit your password, code or tokens. Keep the placeholders.

## Add a request for a new API

1. Add it to the folder of its service. A new service gets a new folder.
2. Use `{{baseUrl}}` and the Gateway path, never a service port.
3. Auth: leave **Inherit auth from parent** (Bearer `{{token}}`). Public endpoint: **No Auth**.
4. Save one example response and one error example (**Save Response → Save as example**). The example keeps a copy of the request, so put the placeholders back first. Take the fields and codes from the [API contract](https://github.com/julnow-team/julnow-admin-web/blob/main/docs/api-contract.md).
5. Right click the collection → **Export** (v2.1), and save it over `postman/JulNow.postman_collection.json`. Check the diff for passwords and tokens.

## PR rule

Every API PR updates the collection: the request, an example response and an error example.
The collection is in this repo, so an API change in a service needs a small PR here too.
