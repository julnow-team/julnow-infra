# Figma and the mobile app: what is missing

Checked on 31 Dec 2026. Figma file UI-JUL-NOW, page "Preview APP", against julnow-mobile main (4a70426) and the API code of the same day.
Compared by reading the code, not on a phone. Colours, fonts and spacing were not measured.

- **MATCH**: every part of the Figma screen works in the app. Small text or look differences are fine.
- **PARTIAL**: the screen is there, but parts of it are missing.
- **MISSING**: no such screen or part in the app.
- **Needs API**: "Yes" means the endpoint is there today. "No" means it must be built first, by the task in the last column.
- Task IDs are from the backlog and the full-scope plan. "New" means no task has it yet.
- The number in "In Figma" is the frame number ("iPhone 16 & 17 Pro Max - N"), or the node id when there is no number.

| | MATCH | PARTIAL | MISSING | Total |
|---|---|---|---|---|
| Owner | 1 | 7 | 5 | 13 |
| Tenant and guest | 4 | 17 | 12 | 33 |

## Screens

| Screen | In Figma | In app | Status | Needs API | Suggested task ID |
|---|---|---|---|---|---|
| **OWNER** | | | | | |
| Owner tab bar: Dashboard, My Properties, Add, Tenant Roster, Setting | On 33, 63, 36, 37, 122 | Owner mode has no tabs, only the side menu | MISSING | No API needed | New |
| Owner dashboard: total properties, views, bookings, new and old users, profit by category, chart per week, period menu, bell, QR button | 33, menu 2141:24127 | Nothing. Owner mode opens on My Properties | MISSING | No. Only the count of own listings is there | O1 (W30) |
| My Properties | 63 | List, All filter, Add and Edit work, with the review status and the reason. Missing: Paid / Available ribbon, vehicle model, Apply button (its meaning is not clear) | PARTIAL | List: yes. Paid: no. The list has no vehicle model | New |
| Add listing, Rental and Stay | 35, 64 | Form and photos work. Missing: amenities, second phone (+Add). Bedroom, bathroom and facing are text fields, not dropdowns | PARTIAL | Yes, but not for amenities and a second phone | New |
| Add listing, Travel | 65 | Form and photos work. Missing: the "Free" field (we read it as Fee), second phone. Make, model and year are text fields, not dropdowns | PARTIAL | Yes, also for the fee. No for a second phone | New |
| Tenant Roster: tenant, rent, lease start, payment status, send bill by KHQR, menu Add new tenant / Edit | 36, menu 2024:8227 | Nothing | MISSING | No | O2 (W29) |
| Owner profile: cover, photo, contact, counts, own listings by category | 122 | Nothing. Setting opens Edit profile directly | MISSING | Partly: profile and own listings yes. Cover photo, Verified badge and category filter no | New |
| Edit profile, owner | 125 | Fields and save work. Missing: change the photo and the cover. Location is a text field, not a dropdown | PARTIAL | Fields: yes. Photo and cover upload: no | New |
| Setting, owner | 37 | Profile card, personal information, payment methods, language, dark mode. Missing: notification switch, Help center, Terms & Privacy. Currency is only USD | PARTIAL | Yes, but not for the notification switch | N1, New (help, terms) |
| Side menu, owner | 2308:22599 | Tenant / Owner switch, language, settings, log out. Missing: photo, name and email, My Profile, dark mode. My Booking is hidden in owner mode | PARTIAL | Yes | New |
| Check in: scan the booking QR code, gallery, history, flash | 130 | Nothing | MISSING | No. The CHECKED_IN status is there, no endpoint sets it | New |
| Plan cards: Trial, Starter, Pro | 2141:23692 (tenant section, btn_setting) | Plans screen with price, listing limit, trial and Recommended. The placement and analytics lines are not shown | MATCH | Yes | - |
| Payment method sheet: card, ABA Pay, KHQR | 2141:24387 (tenant section, btn_setting) | Test cards work in Payment methods and Confirm & Pay. Missing: ABA Pay, KHQR, name on card | PARTIAL | Card: yes. KHQR and ABA Pay: no | P2, O2 (KHQR mock) |
| **TENANT AND GUEST** | | | | | |
| Splash | 20 | Launch screen with the logo | MATCH | No API needed | - |
| Get Started | 25 | Same parts | MATCH | No API needed | - |
| Ask for the location | 1965:7887, 2282:16480 | Nothing, the app never asks | MISSING | No API needed for the question. Near You needs one | U1 |
| Login | 26 | Login works. Missing: Remember me, Forgot password, Google, Facebook, Apple and phone login | PARTIAL | Login: yes. Reset password and social login: no | U1, New (social login) |
| Register | 27 | All fields work. Missing: Terms and Privacy links | PARTIAL | Yes | New |
| Enter OTP | 89 | Code, confirm, send again. Shows the email, not the phone (decided). Missing: edit pencil, Need help | PARTIAL | Yes | New |
| Home, guest and logged in | 150, 151, 21, 137, 152 | Search, categories and one section per category. Missing: location at the top, bell, Filter, Featured slider, Near You, Best For Family, beds / baths / size or model on the cards | PARTIAL | List: yes. Featured, near you and the card details: no | U1, N1 (bell) |
| Home with one category | 138 to 149, 23, 24, 46 to 55, 153 to 164 | Subcategory chips and a flat list. Missing: Featured, Near You, one group per subcategory | PARTIAL | Yes, but not for Featured and Near You | U1 |
| Filter by date, price and location | 2040:8867, 2009:9244, 2009:9275, 2040:8672 | Nothing | MISSING | No. The list takes only category, subcategory and title | U1 |
| Detail, overview (Rental, Stay) | 9, 118 | Photos, price, about, key information, heart, Book now. Missing: the 4 tabs, contact, owner with Message, menu | PARTIAL | Yes, but not for the owner and contact (hidden on purpose, decided 22 Dec) | U1, C1 |
| Detail, amenities | 15, 120 | Nothing | MISSING | No. There is no table for them | New |
| Detail, location: map, nearby places | 14, 119 | Only the address as text | MISSING | Latitude and longitude: yes. Nearby places: no | New |
| Detail, reviews: average, stars, list, add review | 13, 121 | Only the average, when there is one | MISSING | No | R1 (W18, W19) |
| Detail, Travel | 66 | Photos, model, price, availability, about. Missing: free dates, map, contact, owner with Message, share | PARTIAL | Yes, but not for free dates, owner and contact | U1, C1 |
| Booking, guest info and payment | 18, 131, 127 | Dates, guests, name, email, phone. Missing: nationality, special request, card / ABA Pay / KHQR | PARTIAL | Yes, only for Pay at property | P2 |
| Booking, confirm and pay | 16, 132, 128 | Dates, guests, price breakdown, guest, Pay at property. Missing: room, policy, pay by card | PARTIAL | Yes, only for Pay at property | P2 |
| Booking confirmed | 17, 133, 129 | Code, dates, guests, total, My bookings, Back to home. Missing: Download receipt | PARTIAL | Booking: yes. Receipt: no | P2 |
| Favorite | 32, 39, 40, 41 | List and category tabs. Missing: search, groups by subcategory with a count | PARTIAL | List: yes. Search and groups: no | New |
| Message list, with the Chat tab | 29 | Nothing, the tab bar has no Chat | MISSING | No | C1 (W27, W28) |
| Chat with an owner | 42 | Nothing | MISSING | No | C1 (W27, W28) |
| Group list and group chat | 134, 135 | Nothing | MISSING | No | New (C1 has only tenant and owner) |
| Booking list | 30 | Title, total, dates, status, View detail. Missing: photo, address, beds / baths / size, rating, search | PARTIAL | List: yes. Photo and address: no | P2 |
| Booking detail with QR code | 45 | Code, listing, dates, guests, payment. Missing: QR code, Download receipt | PARTIAL | Booking: yes. Receipt: no | P2, New (QR, with Check in) |
| Setting, tenant | 31, menus 2141:24264, 2141:24266 | Personal information, Upgrade to Business, language, dark mode. Missing: payment methods for a tenant, notification switch, Help center, Terms & Privacy. No Chinese and no Riel (decided) | PARTIAL | Yes, but not for the notification switch | N1, P2 (cards), New (help, terms) |
| Edit profile, tenant | 136 | Same as the owner | PARTIAL | Fields: yes. Photo and cover upload: no | New |
| Side menu, tenant | 391:20297 | Switch, language, My bookings, settings, log out. Missing: photo, name and email, My Profile, dark mode | PARTIAL | Yes | New |
| Guest: sign in to see your wishlist | 82 | Same parts | MATCH | No API needed | - |
| Guest: sign in to see your messages | 83 | Nothing | MISSING | No API needed | C1 (W28) |
| Guest: sign in to see your booking | 84 | Same parts | MATCH | No API needed | - |
| Guest: sign in to see your setting | 85 | A Log in row and the preferences, not the Figma page | PARTIAL | No API needed | U1 |
| Notification | 86 (only the empty page) | Nothing | MISSING | No | N1 (W20, W21) |
| Owner profile, seen by a tenant | 126 | Nothing | MISSING | No | U1 |
| Menu Share / Report / Block | 2004:8213 | Nothing | MISSING | No. The reports table is there, no endpoint | T1 (W22, W23) |

## Not in Figma

These were on the list to check, but the page has no screen for them. A designer has to draw them before anyone builds them.

| Screen | State |
|---|---|
| Booking requests (owner) | No screen, no API. A booking is CONFIRMED at once, the owner does not approve it. The owner also can't see the bookings on their own listings |
| Edit listing | Only the Edit button. The app uses the Add form |
| Saved cards, Confirm & Pay, plan status, cancel plan | In the app (S1, S2), without a Figma screen. Only the plan cards and the payment sheet are drawn |
| Plan invoices and payment history (owner) | No screen in Figma or in the app. The API is there: GET /api/subscriptions/invoices |
| Notification list with items | Only the empty page is drawn |
| Chat, seen by the owner | The chat frames are only in the tenant section, and the owner tab bar has no Chat |
| Reviews, seen by the owner | Only the tab on the listing detail |
| Write a review | Only the "Add review" link |
| Report form with a reason | Only the menu row |
| Forgot password | Only the link on Login |

## To decide with the design team

- What the "Apply" button and the "Paid" ribbon on My Properties mean.
- If "Free" on the Travel form is the fee. The API has the fee, but the app has no field for it, so an owner can't set one today.
- If group chat stays. It is in no plan.

Left out: frame 19 is the phone's home screen with the app icon (done in W34). Frames 152 to 164 are the tenant Home drawn again in the owner section, so they are counted once, under tenant. The page "Componnent" has older drafts of the same screens and was not counted.
