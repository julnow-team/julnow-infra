# Test checklist, 1 to 6 January 2027

For every team member. Test your flows (section 4), write down every problem (section 5). You do not fix anything here.

ខ្មែរ: ធ្វើតាមជំហាននីមួយៗ ហើយប្រៀបធៀបនឹង "You should see"។ បើខុសគ្នា សូមសរសេរ bug report។

## 1. Before you start

1. Pull all repos and start everything with Docker: [DEMO.md, Quick start](DEMO.md#quick-start-for-a-team-member).
   The admin web is on http://localhost:5173. Everybody tests on their own laptop, with their own database.
2. Build the debug APK. Do it again after every pull of `julnow-mobile`:

   ```powershell
   cd D:\julnow\julnow-mobile
   flutter build apk --debug --dart-define=API_URL=http://127.0.0.1:8090
   ```

3. Connect the phone with the USB cable (USB debugging on), install the app and open the way to the laptop:

   ```powershell
   adb install -r build\app\outputs\flutter-apk\app-debug.apk
   adb reverse tcp:8090 tcp:8090
   ```

   Run `adb reverse` again each time you plug the phone in. ខ្មែរ: ដកខ្សែម្ដង ត្រូវ run `adb reverse` ម្ដងទៀត។
4. The login codes (OTP) are not sent by email. They are in the log of auth-service:

   ```powershell
   cd D:\julnow\julnow-infra
   docker compose logs auth --no-log-prefix | Select-String 'OTP for' | Select-Object -Last 1
   ```

   A code works for 5 minutes. Never put a code, a password or this log in a chat or a bug report.
5. Password of the demo accounts: see `JULNOW_DEMO_PASSWORD` in your `.env`, or `julnow.demo.password` in `application-dev.yaml` of auth-service.
   The Super Admin has another one, see [SETUP.md](SETUP.md), A5.

Test on a phone in English first, then look at the same screens in Khmer. On a phone set to Khmer the app starts in Khmer:
tap **ចាប់ផ្ដើម**, then change the language in Settings.

Some buttons have only an icon:

| Name in this file | Icon |
|---|---|
| Tab bar: **Home**, **Saved**, **Chat**, **Bookings**, **Settings** | House, heart, speech bubble, calendar, gear |
| Owner tab bar: **Dashboard**, **My Properties**, **Add listing**, **Tenant Roster**, **Settings** | Chart, buildings, plus, two people, gear |
| The menu | Your photo (or a person) at the top left of Home, the three lines on My Properties |
| Cover photo | The star on a photo in the listing form |
| Admin web: **Log out** | The arrow next to your name, bottom left |

**Start again with clean data:** [DEMO.md](DEMO.md), section 5. It deletes all data on your laptop, so read it first.

## 2. Accounts

### The 11 team accounts

| Email | Who | Use it for |
|---|---|---|
| `duon@example.com` | Duon Kimay, tenant | Your own tenant: wishlist, bookings, settings |
| `ki@example.com` | Ki Sreynith, tenant | The same |
| `mean@example.com` | Mean Seyha, tenant | The same |
| `neak@example.com` | Neak Pichvothanakpong, tenant | The same |
| `pon@example.com` | Pon Somnang, tenant | The same |
| `thol@example.com` | Thol Somengly, tenant | The same |
| `tun@example.com` | TUN Sopheak, tenant | The same |
| `vy@example.com` | Vy Sievyi, tenant | The same |
| `admin.finance@example.com` | Finance admin | Subscriptions, invoices, plans. No Listings |
| `admin.moderator@example.com` | Moderator admin | Approve and reject listings. Can't suspend users, no billing |
| `admin.support@example.com` | Support admin | Suspend users. Can only look at listings, no billing |

Do not upgrade your team account to owner, there is no way back to tenant. Use the new account of flow 1 for that.

### Accounts of the demo story

| Email | Who | Use it for |
|---|---|---|
| `admin@julnow.com` | Super Admin | Everything in the admin web |
| `owner.dara@example.com` | Sok Dara, owner | Pro plan, 9 of 10 listings live |
| `owner.vuthy@example.com` | Chan Vuthy, owner | Trial, 5 of 5 listings live, so the limit is reached |
| `owner.neang@example.com` | Kim Neang, owner | Late payment test: the card works |
| `owner.rithy@example.com` | Meas Rithy, owner | Late payment test: no money on the card |
| `owner.sokun@example.com` | Chea Sokun, owner | Late payment test: the plan ends, the listings pause |
| `tenant.john@example.com` | John Smith, tenant | The user to suspend |

## 3. Flows

The flows expect clean data. When someone did a flow before on the same laptop, some numbers are different.

### Mobile app

#### Flow 1: Register

Khmer: ចុះឈ្មោះ

| # | Do | You should see |
|---|---|---|
| 1 | Open the app for the first time, tap **Get Started** | Home, without an account |
| 2 | Tap **Log in**, then **Register** | **Create your account** |
| 3 | Tap **Register** with empty fields | Red messages at the fields, nothing is sent |
| 4 | Type two different passwords, tap **Register** | "Passwords do not match" |
| 5 | Fill in a new email like `test1@example.com` and your own password (8 characters or more), tap **Register** | **Enter OTP**, with your email |
| 6 | Type a wrong code, tap **Confirm OTP** | "Wrong code. Tries left: ..." |
| 7 | Type the code from the log, tap **Confirm OTP** | You are logged in |
| 8 | Log out, register again with the same email | "This email is already used." |

Keep this account for flows 8, 9 and 10.

#### Flow 2: Log in and log out

Khmer: ចូលគណនី, ចាកចេញ

| # | Do | You should see |
|---|---|---|
| 1 | Log in with your team account and a wrong password | "Wrong email, phone or password." |
| 2 | Log in with the right password | You are logged in, no code is asked |
| 3 | Close the app, open it again | Still logged in |
| 4 | **Settings**, **Log out** | Home, with **Log in** at the top |

#### Flow 3: Home and search

| # | Do | You should see |
|---|---|---|
| 1 | Open Home | Listings with photos, one section for each category |
| 2 | Tap **Rental**, **Stay**, **Travel** | Only listings of this category, with smaller types below (Room, Condo, ...) |
| 3 | Tap one type, for example Condo | Only condos |
| 4 | Tap the big **All** next to Rental (not the small one below), search `Kep` | **Guesthouse near Kep crab market** (gone after flow 11 until Chea Sokun pays) |
| 5 | Search `xyz123` | "Nothing found." |
| 6 | Clear the search, pull the page down | The sections are back and load again |

#### Flow 4: Listing detail

| # | Do | You should see |
|---|---|---|
| 1 | Open **Riverside hotel in Siem Reap** | Photos, $35/night, About, Key information, **Book now** |
| 2 | Swipe the photos | The next photo, none is empty |
| 3 | Search and open **Beach resort bungalow** | "$15 off" |
| 4 | Search and open **Toyota Prius with air con** | The model and year, a price per day, no bedrooms |
| 5 | Open a listing with a Khmer title | The Khmer text is complete, nothing is cut |

#### Flow 5: Wishlist

Khmer: បានរក្សាទុក

| # | Do | You should see |
|---|---|---|
| 1 | Logged out: tap **Saved** | "Sign in to see your wishlist" |
| 2 | Logged out: tap a heart on Home | The app asks you to log in |
| 3 | Log in with your team account, tap the heart on two listings | The hearts are full |
| 4 | Open **Saved** | Both listings |
| 5 | Close and open the app | The hearts are still full |
| 6 | Tap both hearts again | "Nothing saved yet." |

#### Flow 6: Booking, pay at property

Khmer: ការកក់, បង់ពេលទៅដល់

| # | Do | You should see |
|---|---|---|
| 1 | As a tenant open **Riverside hotel in Siem Reap**, tap **Book now** | The **Dates** step |
| 2 | Pick 2 nights and the guests, tap **Next** | **Guest information** |
| 3 | Empty the name, tap **Next** | "Enter your name." |
| 4 | Fill in the name, tap **Next** | **Confirm**: dates, guests, total $77 (2 nights $70 + $7 taxes and fees), **Pay at property** is chosen |
| 5 | Tap **Confirm booking** | "Booking confirmed!" with a booking ID |
| 6 | Book the same hotel for the same dates again | "These dates are taken. Pick other dates." |
| 7 | Search **Studio room near AEON Mall** and book it for 1 month | The price is per month, the booking works |

A booking can't be cancelled. For a new test take other dates.

#### Flow 7: My bookings

| # | Do | You should see |
|---|---|---|
| 1 | Logged out: tap **Bookings** | "Sign in to see your booking" |
| 2 | Log in with the account of flow 6, tap **Bookings** | Your bookings with the total, the dates and **Confirmed** |
| 3 | Tap **View detail** | The same booking ID, dates, guests and total as in flow 6 |
| 4 | Log in with another tenant | The bookings of the first one are not there |

#### Flow 8: Upgrade to owner

Use the account of flow 1.

| # | Do | You should see |
|---|---|---|
| 1 | **Settings**, **Upgrade to Business** | Plans: Trial, Starter $15/month, Pro $29/month |
| 2 | On Trial tap **Start free trial** | "Become an owner?" |
| 3 | Tap **Become an owner** (ក្លាយជាម្ចាស់) | **My Properties** with "Free trial", 14 days left, "Listings used: 0 / 5" |
| 4 | Open the menu: log out, log in again, open the menu and tap **Owner** | My Properties again, no second upgrade |
| 5 | In the menu tap **Tenant** | Home |

#### Flow 9: Add and edit a listing with photos

Use the owner of flow 8 on the phone and a browser with the admin web (`admin.moderator@example.com`).

| # | Do | You should see |
|---|---|---|
| 1 | **My Properties**, **Add listing**, tap **Submit** with empty fields | The form goes to the first empty field: "Fill in this field." Above **Submit**: "Check the marked fields." |
| 2 | Fill in the form, add 2 photos from the phone, tap **Submit** | "Sent. Waiting for review." The listing is **In review**, without an **Edit** button |
| 3 | Admin web: **Listings**, **Needs review**, open it, **Request changes** with a reason | "Changes requested for ..." |
| 4 | Phone: pull My Properties down | **Changes needed** with your reason |
| 5 | **Edit**: change the price, choose another cover photo, **Save** | "Saved." |
| 6 | On the same screen, under **Save**, tap **Send for review** | **In review** |
| 7 | Admin web: **Approve**. Phone: pull down | **Live**, "Listings used: 1 / 5" |
| 8 | Tenant mode, Home | Your listing with the new price and cover photo |

Also try a Khmer title and a photo taken with the camera of the phone. A very big photo must upload too, the app makes it smaller.

#### Flow 10: Plans and test cards

Khmer: វិធីបង់ប្រាក់. Use the owner of flow 8. Only these numbers work, **never type a real card**. Expiry: any date in the future, CVV: any 3 digits.

| Card | Result |
|---|---|
| 4242 4242 4242 4242 | works |
| 4000 0000 0000 0002 | declined |
| 4000 0000 0000 9995 | no money |

| # | Do | You should see |
|---|---|---|
| 1 | **Settings**, **Payment methods**: add 4111 1111 1111 1111 | "Only the test cards work here." |
| 2 | Add the three cards of the table | Each one in the list, only the last 4 digits |
| 3 | **My Properties**, **See plans**, on Starter **Choose plan** | **Confirm & Pay** with $15 and "Test mode" |
| 4 | Choose the card that ends with 0002, pay | "The card was declined. Try again or use another card." |
| 5 | Choose 9995, pay | "Not enough money on the card. Try again or use another card." |
| 6 | Choose 4242, pay | "Payment successful", active until the end of the trial + 30 days |
| 7 | Tap **Done**, go to My Properties | Starter, **Active** |
| 8 | **Cancel plan**, and confirm | "Cancelled. The plan stays until ..." |
| 9 | **Keep renewing** | The message is gone, "Renews ..." is back |

#### Flow 11: Owner with a late payment

Khmer: យឺតបង់ប្រាក់. You need Postman ([POSTMAN.md](POSTMAN.md)).

| # | Do | You should see |
|---|---|---|
| 1 | `docker compose restart auth`, wait a minute | The three late payment owners are back at the start |
| 2 | Postman: **Auth → Admin login**, **Admin MFA**, then **Admin run billing** | `charged` 1, `failed` 1, `expired` 1 |
| 3 | Phone: log in as Meas Rithy, open the menu, **Owner** | Starter with **Payment late**, and the date to pay before |
| 4 | Tap **Pay now**, add the card 4242, choose it and pay | "Payment successful", then the plan is **Active** |
| 5 | Log out, search `Kep` on Home | "Nothing found.", the guesthouse is paused |
| 6 | Log in as Chea Sokun, **Owner** | **Ended**, and two listings with "Paused. Check your plan." |
| 7 | **See plans**, Starter, **Choose plan**, add the card 4242, choose it and pay. Then pull My Properties down | The plan is **Active**, the two listings are **Live** |
| 8 | Search `Kep` on Home | The guesthouse is back |

Want to look at it in the admin web too? Do steps 3 to 5 of flow 19 after step 2, before Meas Rithy pays.

#### Flow 12: Khmer and English

| # | Do | You should see |
|---|---|---|
| 1 | **Settings**, Language: tap **ខ្មែរ** | All texts of the app change at once |
| 2 | Look at Home, detail, booking, Settings, Plans and My Properties | Khmer texts, no cut text, no strange letters. Some words stay English on purpose, like Plan, card, OTP, Filter, Dashboard, Upgrade to Business |
| 3 | Close and open the app | Still Khmer |
| 4 | **Settings** (ការកំណត់): tap the moon for dark mode, look at the same screens | Every text is easy to read |
| 5 | Back to English | All texts are English again |
| 6 | Admin web: switch the language at the top | The menu and the pages are in Khmer |

Titles and descriptions of listings stay in the language of the owner. A strange or wrong Khmer word is a bug too, write a better one.

#### Flow 13: Coming soon

These features are not built yet. Each one must open "Coming soon", in Khmer "ឆាប់ៗនេះ". A button that does nothing is a bug.
Known already, no report needed: the search box and the bell at the top of the admin web do nothing.

| Where | Tap |
|---|---|
| Log in | **Forgot password?** |
| Register | **Terms of service**, **Privacy policy** |
| Enter OTP | **Need help?** |
| Home | The bell, **Filter** |
| Tab bar | **Chat** (a page) |
| Listing detail, tabs | **Amenities**, **Location**, **Reviews** |
| Listing detail, three dots | **Share**, **Report**, **Block** |
| Listing detail, Owner | **Message** |
| Booking, Confirm step | **Credit/Debit card**, **ABA Pay**, **KHQR**. **Pay at property** stays chosen |
| Booking confirmed, and the booking detail | **Download receipt** |
| Settings | **Notifications**, **Help Center**, **Terms & Privacy** |
| Owner tab bar | **Dashboard**, **Tenant Roster** |
| Admin web, as Super Admin | **Reports & Risk**, **Analytics**, **Settings**, and **Open audit log** on an invoice |
| Admin web, Overview | **Publishing rules**, **Open risk cases**, **View all** at Highest-risk exceptions |

Do it once in English and once in Khmer.

#### Flow 14: No connection

| # | Do | You should see |
|---|---|---|
| 1 | Open Home, then pull out the USB cable | Home stays |
| 2 | Open a listing you did not open before | "Can't connect. Check your internet and try again." and **Try again** |
| 3 | Log out if you are logged in, then try to log in | The same message, the app does not close |
| 4 | Plug the cable in, run `adb reverse tcp:8090 tcp:8090`, open the listing again, or tap **Try again** | The listing |

Flight mode alone does not test this, the app talks to the laptop through the cable.

#### Flow 21: Profile photo and cover

Khmer: រូប Profile និងរូបគម្រប. A phone flow, only step 5 is in the admin web. Use your own tenant. Pick photos you can show to others.

| # | Do | You should see |
|---|---|---|
| 1 | **Settings**, **Personal information** | A picture on top, a person icon in the circle, a camera button on each |
| 2 | Tap the camera on the circle, pick a photo | It is saved at once, without the **Save** button |
| 3 | Go back to Settings, then Home, then open the menu | Your photo in all three places |
| 4 | Tap the camera on the big picture, pick a photo, go back | The new cover behind your name in Settings, the white text is easy to read |
| 5 | Admin web as `admin.support@example.com`, **Users**: search your name | Your photo. A user without a photo has the grey person |
| 6 | Phone: **Personal information**, type a new name but do not save, then change the photo | The name you typed is still there |
| 7 | Tap the camera on the circle, pull out the cable, tap **Choose a photo**, pick one | "Can't connect. Check your internet and try again.", the old photo stays |
| 8 | Plug the cable in, run `adb reverse tcp:8090 tcp:8090`, tap the camera on the circle, **Remove photo**. Do the same for the cover | The person icon and the first picture are back |

### Admin web

#### Flow 15: Admin login with OTP

| # | Do | You should see |
|---|---|---|
| 1 | Open http://localhost:5173, log in as `admin` with a wrong password | "Wrong username, email or password." |
| 2 | The right password | **Verify your identity** |
| 3 | Type a wrong code | "That code is not right. ... tries left." |
| 4 | Type the code from the log (`OTP for admin@julnow.com`) | Overview |
| 5 | Refresh the page (F5) | Still logged in |
| 6 | **Log out**, then open http://localhost:5173/users | The login page |

#### Flow 16: Users, suspend

Use `admin.support@example.com`.

| # | Do | You should see |
|---|---|---|
| 1 | **Users**: search `John`, try the tabs and filters | The list changes, **Reset filters** works |
| 2 | John Smith, **Suspend** without a reason | "Please write a reason." |
| 3 | Write a reason, suspend | "John Smith (Demo) was suspended." and the status **Suspended** |
| 4 | Phone: log in as John | "Your account is suspended." |
| 5 | **Reactivate** John | "John Smith (Demo) was reactivated." John can log in again |
| 6 | Open the actions of an admin | No **Suspend** |

#### Flow 17: Listings, approve and reject

Use `admin.moderator@example.com`.

| # | Do | You should see |
|---|---|---|
| 1 | **Listings**, **Needs review** | 3 listings on clean data |
| 2 | Open **Condo near Olympic Stadium** | Photos, details and the price warning |
| 3 | **Approve**, and confirm the flags | "Listing ... approved.", on the phone it is in **Rental** after a pull down |
| 4 | **Cheap condo, call me now**: **Approve**, and confirm | "The owner already has the maximum number of active listings for the plan." |
| 5 | The same listing: **Reject** with a reason | "... rejected." and no more actions |
| 6 | **Room waiting for review**: **Request changes** with a reason | It moves to **Changes requested** |
| 7 | **Active**: search `Toul Kork`, pause **Family apartment in Toul Kork** with a reason. Then open the tab **Paused** and **Reactivate** it | It is gone from **Rental** on the phone, then it is back |

#### Flow 18: Overview

Use the Super Admin.

| # | Do | You should see |
|---|---|---|
| 1 | Open **Overview** | Numbers in every card, no error |
| 2 | Compare **Total users** and **Active listings** with the pages Users and Listings | The same numbers |
| 3 | Approve or pause a listing, come back | **Active listings** changed by 1 |
| 4 | Make the browser window smaller, try dark mode | Nothing is cut, every text is easy to read |

#### Flow 19: Subscriptions, invoices and plans

Use `admin.finance@example.com`. These pages only show data, there are no action buttons yet.

| # | Do | You should see |
|---|---|---|
| 1 | **Subscriptions**: search `Dara` | Pro, active |
| 2 | Open it | Plan, card (only the last 4 digits), dates and events |
| 3 | After flow 11, step 2: the tab **Needs action** | Meas Rithy (late) and Chea Sokun (paused) |
| 4 | Open Meas Rithy | "Payment is late. Listings stay live until ..." |
| 5 | **Payment history**: open the newest invoice of Meas Rithy | A failed payment, "Not enough money on the card" |
| 6 | Payment history: a **From** date after the **To** date | "The From date is after the To date." |
| 7 | **Plans & pricing** | Trial, Starter $15, Pro $29, with the listing limits 5, 5 and 10 |

#### Flow 20: Permissions

| # | Do | You should see |
|---|---|---|
| 1 | Log in as `admin.support@example.com` | No **Subscriptions** and no **Plans & pricing** in the menu |
| 2 | Type http://localhost:5173/subscriptions in the browser | "You do not have permission to open this page." |
| 3 | Listings: open any listing | You can read it, there is no **Approve** or **Reject** |
| 4 | Postman: **Admin login** and **Admin MFA** as the Support admin, then **Admin subscriptions**, **Admin invoices**, **Admin plans** | 403 `FORBIDDEN` each time |
| 5 | Log in as `admin.finance@example.com` | No **Listings** in the menu, Users without **Suspend** |
| 6 | Log in as `admin.moderator@example.com` | No **Subscriptions** in the menu, Users without **Suspend** |

## 4. Who tests what

Every flow has two testers. Do your flows from the top to the bottom. ខ្មែរ: flow នីមួយៗមានអ្នកសាកពីរនាក់។

| Member | Flows |
|---|---|
| Duon Kimay | 1, 2, 8, 9, 10, 21 |
| Ki Sreynith | 2, 3, 4, 5, 12 |
| Mean Seyha | 3, 4, 5, 6, 7, 21 |
| Neak Pichvothanakpong | 1, 8, 9, 10, 14 |
| Pon Somnang | 11, 15, 17, 18, 20 |
| Thol Somengly | 12, 13, 15, 16, 17 |
| TUN Sopheak | 11, 16, 18, 19, 20 |
| Vy Sievyi | 6, 7, 13, 14, 19 |

Flow 19 needs steps 1 and 2 of flow 11 first. When you are done, tell the team: flow number, OK or the number of bugs.

## 5. Bug report

One report for one problem. Look first if someone wrote it already. Copy this:

```text
Flow and step:    (example: flow 6, step 4)
Screen:
Account:          (the email only, never the password)
Steps:            1.
                  2.
Expected:
Actual:
Screenshot:       (no OTP code, no password)
Language:         Khmer / English
Phone model:      (and the Android version, or the browser)
Started with:     Docker / start-demo.ps1
How often:        always / sometimes / once
```

ខ្មែរ: សរសេរជាភាសាខ្មែរក៏បាន។ រូបថតអេក្រង់ជួយបានច្រើន។

**Tell Sopheak at once** when the app closes by itself, a price or total is wrong, you see the data of another user, or a page opens without the permission.
Send the last two only to Sopheak, not in a public issue: the repos are public.
