# JulNow demo, 9 January 2027

What to prepare, what to show, and what to do when something fails. Setup of a new laptop: [SETUP.md](SETUP.md).

## Quick start for a team member

You need Docker Desktop, all repos next to each other ([SETUP.md](SETUP.md), A3), the APK of the demo and `adb` (it comes with Android Studio).

**1. Start everything**

```powershell
cd D:\julnow\julnow-infra
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
notepad .env   # fill in the values, an older .env only needs JULNOW_DEMO_PASSWORD added
```

Save the file, then:

```powershell
docker compose up -d --build
```

The first build can take 20 minutes and needs internet, so do it at home. Later builds are much faster.
When the command ends, everything is up: the admin web is on http://localhost:5173 and the gateway on http://localhost:8090.
First stop the services you started in IntelliJ or with `bootRun`, and `npm run dev`. To use `npm run dev` again: `docker compose stop admin-web`.

Both answer only on this laptop, the phone comes in through the cable. A phone on the Wi-Fi needs `DEMO_BIND_ADDRESS` (table in section 1).

**2. Phone with a USB cable** (USB debugging on)

```powershell
adb install -r <path of the apk>
adb reverse tcp:8090 tcp:8090
```

The APK must be built with `flutter build apk --debug --dart-define=API_URL=http://127.0.0.1:8090`. Not `--release`:
its network config allows http only to 192.168.x.x and 10.x.x.x. The phone then reaches the laptop
through the cable, no Wi-Fi and no IP needed. Run `adb reverse` again after you unplug the phone.

The login codes (OTP) are in the log of auth-service:

```powershell
docker compose logs auth --no-log-prefix | Select-String 'OTP for' | Select-Object -Last 1
```

| What | Command (in `julnow-infra`) |
|---|---|
| Is everything up? | `docker compose ps` |
| Log of one service | `docker compose logs auth` (or `listing`, `booking`, `gateway`) |
| New code after a pull | `docker compose up -d --build` |
| Stop, keep the data | `docker compose stop` |
| Real photos on the listings | `load-photos.ps1`, see section 5 |

auth, listing and booking have no port on the laptop, only the gateway can reach them. For Swagger or a debugger run them from IntelliJ.

If Docker makes problems, use `start-demo.ps1` (the sections below). Both use the same database, and the same photos when `PHOTOS_DIR` is a folder. Run only one of the two: first
`docker compose stop`, then `.\scripts\start-demo.ps1`. To go back: `.\scripts\stop-demo.ps1`, then `docker compose up -d`.

## 1. The day before

1. Pull all repos: `.\julnow-infra\scripts\pull-all.ps1`.
2. Put the two settings in `julnow-infra\.env` (never commit it): `INTERNAL_API_SECRET` (32 characters or more) and
   `PHOTOS_DIR` (a full path, like `D:\julnow\photos`). The folder must exist. All settings are in the table below.
3. Build the new code: `.\julnow-infra\scripts\start-demo.ps1 -Build`. If the demo runs already, `stop-demo.ps1` first.
4. Reset the demo data and load the photos (section 5).
5. Run the whole script of section 3 once, on the real phone, with the cable you take to the demo.
6. Reset the demo data again, so the demo starts clean.
7. Record a short video of the whole flow. It is the last backup.
8. Charge the phone and the laptop. Pack the cable and the chargers.

Settings, never commit a value:

| Name | Where | Needed for |
|---|---|---|
| `INTERNAL_API_SECRET` | `julnow-infra\.env`, or `$env:` in the terminal | Docker and `start-demo.ps1`, calls between the services |
| `PHOTOS_DIR` | `julnow-infra\.env`, or `$env:` in the terminal | Docker and `start-demo.ps1`, the folder of the uploaded photos. With Docker it can be empty, then the photos are in a Docker volume |
| `JULNOW_DEMO_PASSWORD` | `julnow-infra\.env` for Docker, `$env:` in the terminal for `load-photos.ps1` | The password of the demo accounts. Take the value of `julnow.demo.password` in `application-dev.yaml` of auth-service, then it is the same with `start-demo.ps1`. It is saved when the accounts are made, a change later does nothing |
| `DEMO_BIND_ADDRESS` | `julnow-infra\.env`, or `$env:` in the terminal | Docker and `start-demo.ps1`. Leave it empty: 8090 (and 5173 with Docker) answers only on this laptop. `0.0.0.0` opens it to the network, only for a short test on your own Wi-Fi: the dev JWT secret is public in the repos, so anyone there can make an admin token |
| `DB_PASSWORD` | `$env:` in the terminal | `db-shell.ps1` ([DB-MAP.md](DB-MAP.md)). The services need it only when your Postgres has another password than in SETUP.md |

`start-demo.ps1` reads only `INTERNAL_API_SECRET`, `PHOTOS_DIR` and `DEMO_BIND_ADDRESS` from `.env`. Set an `$env:` value in the same terminal, before you run the script. It wins over `.env`, and so does a Windows user variable. Docker does the same.

## 2. One hour before

Close programs you do not need (other browsers, IntelliJ, VS Code). The laptop needs the memory.

```powershell
cd D:\julnow\julnow-infra\scripts
.\start-demo.ps1
```

Check: four lines with `up on 8081`, `8082`, `8083` and `8090`. Then the admin web, in a second terminal:

```powershell
cd D:\julnow\julnow-admin-web
npm run dev
```

Mobile app, one of these:

- **Real phone, USB cable:** `adb reverse tcp:8090 tcp:8090`, with the APK of the quick start. Everything answers only on this laptop, no Wi-Fi needed.
- **Real phone, Wi-Fi:** only if the cable does not work. Set `DEMO_BIND_ADDRESS=0.0.0.0`, stop and start again. Same Wi-Fi as the laptop.
  The app was built with the IP of the laptop, so when the IP is new, build and install it again: `flutter build apk --release --dart-define=API_URL=http://<your-ip>:8090`. Check in the browser of the phone:
  `http://<your-ip>:8090/actuator/health` says `UP`. If not, the Windows firewall blocks port 8090.
  Then the gateway (8090) is open to the network. The other services and Postgres answer only on this laptop.
  Run the phone test only on a trusted network (your own Wi-Fi or hotspot), and remove the firewall rule for Java or port 8090 after it:
  the dev JWT secret is public in the repos, so anyone on the network can make an admin token. Empty `DEMO_BIND_ADDRESS` again too, then stop and start.
- **Emulator:** `flutter emulators --launch <name>` (use the name from `flutter emulators`), then `flutter run` in `julnow-mobile`. No IP needed.

Last checks:

- [ ] Home on the phone shows the listings with photos.
- [ ] http://localhost:5173 opens the login page.
- [ ] The auth-service window is easy to find. The 6 digit codes are written there.
- [ ] The data of the app is cleared (phone settings, Apps, JulNow, Storage), so it is logged out and starts with **Get Started**.
- [ ] Notifications are off on the phone and the laptop.

## 3. The demo, step by step

Accounts:

| Name | Role | Email |
|---|---|---|
| Super Admin | Admin, SUPER_ADMIN (login `admin`) | `admin@julnow.com` |
| Finance Admin (Demo) | Admin, FINANCE | `admin.finance@example.com` |
| Moderator Admin (Demo) | Admin, MODERATOR | `admin.moderator@example.com` |
| Support Admin (Demo) | Admin, SUPPORT | `admin.support@example.com` |
| Duon Kimay (Demo) | Tenant, team | `duon@example.com` |
| Ki Sreynith (Demo) | Tenant, team | `ki@example.com` |
| Mean Seyha (Demo) | Tenant, team | `mean@example.com` |
| Neak Pichvothanakpong (Demo) | Tenant, team | `neak@example.com` |
| Pon Somnang (Demo) | Tenant, team | `pon@example.com` |
| Thol Somengly (Demo) | Tenant, team | `thol@example.com` |
| TUN Sopheak (Demo) | Tenant, team | `tun@example.com` |
| Vy Sievyi (Demo) | Tenant, team | `vy@example.com` |
| Sok Dara (Demo) | Owner | `owner.dara@example.com` |
| Chan Vuthy (Demo) | Owner | `owner.vuthy@example.com` |
| Kim Neang (Demo) | Owner, late payment demo | `owner.neang@example.com` |
| Meas Rithy (Demo) | Owner, late payment demo | `owner.rithy@example.com` |
| Chea Sokun (Demo) | Owner, late payment demo | `owner.sokun@example.com` |
| សុភា (សាកល្បង) | Tenant | `tenant.sophea@example.com` |
| Keo Bopha (Demo) | Tenant | `tenant.bopha@example.com` |
| John Smith (Demo) | Tenant | `tenant.john@example.com` |

Password: all demo accounts use `julnow.demo.password` in `application-dev.yaml` of auth-service. The Super Admin has its own password (SETUP.md, A5).
The 3 demo admins can log in to the admin web with the email or the username (`admin.finance`, `admin.moderator`, `admin.support`).

The demo accounts (all in the table except the Super Admin) are added only with the `dev` profile. A missing one is added at the next
start of auth-service. The name, email and password of an existing one are not changed.
On a new database, if the 3 demo admins are not there after the first start, restart auth-service.

In the demo: `admin`, John Smith (the tenant to suspend), Sok Dara (only if asked for an owner). For the new user take an email that
was not used before, like `demo1@example.com`, and your own password of 8 characters or more.

The codes are not sent by email in the demo. Read the last line `OTP for <email>: <code>` in the auth-service window, or run:

```powershell
Select-String "$env:TEMP\julnow-demo\auth-service.log" -Pattern 'OTP for' | Select-Object -Last 1
```

With Docker there is no window, use the `docker compose logs auth` command of the quick start.

### Mobile app

| # | Do | You should see |
|---|---|---|
| 1 | Open JulNow, tap **Get Started** | Home, without an account |
| 2 | Tap **Log in**, then **Register**. Fill in the form with the new email | The **Enter OTP** screen |
| 3 | Type the code from the auth-service window, tap **Confirm OTP** (valid for 5 minutes) | The new user is logged in |
| 4 | Log out, then log in again with the same email and password | Home |
| 5 | On Home, show the categories Rental, Stay and Travel, and the search | The list changes |
| 6 | Open **Riverside hotel in Siem Reap** | Photos, price, details |
| 7 | Tap **Book now**, pick check-in and check-out, fill in the guest info | The **Confirm** step with the total |
| 8 | Payment method **Pay at property**, tap **Confirm booking** | **Booking confirmed!** with a booking ID |
| 9 | Open the bookings tab | The new booking is in the list |

### Admin web

| # | Do | You should see |
|---|---|---|
| 10 | Log in as `admin`, type the code (`OTP for admin@julnow.com`) | Overview |
| 11 | **Users**: find John Smith (Demo), **Suspend**, write a reason | Status **Suspended** |
| 12 | On the phone: log out, try to log in as John | "Your account is suspended." |
| 13 | **Users**: **Reactivate** John | John can log in again |
| 14 | **Listings**, **Needs review**: open **Condo near Olympic Stadium**. Show the photos and the price warning | The review panel |
| 15 | **Approve**, and confirm that the flags are handled | "Listing ... approved." |
| 16 | On the phone: pull down on Home, look in Rental | The condo is now in the app |

Short on time: skip 5, 12 and 13, but reactivate John after the demo.

### Late payment (only if there is time)

Three demo owners have a Starter plan that is over. The password is the same as Sok Dara's. All cards are test cards, no real money.

| Owner | Login | Before | After the billing job |
|---|---|---|---|
| Kim Neang | `owner.neang@example.com` | ACTIVE, good card | renewed for 30 days |
| Meas Rithy | `owner.rithy@example.com` | ACTIVE, card without money | PAST_DUE, 3 days to pay, keeps the listing limit |
| Chea Sokun | `owner.sokun@example.com` | PAST_DUE, the 3 days are over | EXPIRED, the 2 listings are paused |

| # | Do | You should see |
|---|---|---|
| 1 | On the phone, search **Kep** | **Guesthouse near Kep crab market** |
| 2 | In Postman, with the admin token: **Auth → Admin run billing** | `charged` 1, `failed` 1, `expired` 1 |
| 3 | On the phone, search **Kep** again | The guesthouse is gone |
| 4 | **Users** in the admin web | Meas Rithy is late, Kim Neang has paid |
| 5 | **Admin outbox** in Postman | The emails of the three owners |
| 6 | On the phone, log in as Chea Sokun, add the test card that works (the app shows the numbers), choose Starter and pay | The plan is active |
| 7 | Search **Kep** | The guesthouse is back |

`start-demo.ps1` turns the hourly job off, so nothing changes before step 2. Docker does the same. When auth-service is
started with `bootRun` or IntelliJ, the job runs at every full hour.

## 4. If something fails

Stay calm, say what should happen, and fix it or go on with the next step. More than one minute: play the video.

| Problem | Do this |
|---|---|
| `start-demo.ps1` stops with a message | Read the message. The logs are in `%TEMP%\julnow-demo`, one file per service. |
| "Docker is not running" | Open Docker Desktop, wait for "Engine running", start the script again. |
| "port ... is used by another program" | `Get-Process -Id (Get-NetTCPConnection -LocalPort 8090 -State Listen).OwningProcess`, close that program. |
| "the jar is older than the code" | `.\stop-demo.ps1`, then `.\start-demo.ps1 -Build` (a few minutes, not during the demo). |
| One service stopped | Run `.\start-demo.ps1` again. It leaves the ones that are up and starts the missing one. |
| App: "Can't connect. Check your internet and try again." | With the cable: run `adb reverse tcp:8090 tcp:8090` again. On the Wi-Fi: is `DEMO_BIND_ADDRESS` set, is the phone on the same Wi-Fi, is the IP of the laptop still the same (`ipconfig`)? Then **Try again**. If it stays, use the emulator. |
| The Wi-Fi blocks the phone | Use the cable. Or a phone hotspot for both (Wi-Fi steps in section 2). The IP is new, so the app must be built again. Or use the emulator. |
| No code in the auth-service window | Look at the end of `auth-service.log`. In the app: **Send code again**. |
| The email is already used | Take another one: `demo2@example.com`. |
| "These dates are taken" | Pick later dates, or another listing. |
| Photos are missing | No internet? Run `load-photos.ps1` (section 5). Or `PHOTOS_DIR` is not the folder with the photos. Fix `.env`, stop and start again. |
| The condo is not in "Needs review" | It was approved in the rehearsal, so Sok Dara has 10 active listings now, the limit of Pro. Pause one of them, then approve **Room waiting for review**. Better: reset the data before the demo. |
| Admin web is blank | Refresh (F5). Then check that `npm run dev` still runs. |

## 5. Reset the demo data

A booking can't be cancelled and an approved listing can't go back to review, so reset after every rehearsal.

**This deletes everything in the three databases of this laptop**: all users, listings and bookings. Only do it on the demo laptop.
First make a backup:

```powershell
cd D:\julnow\julnow-infra
.\scripts\stop-demo.ps1
docker compose exec -T postgres pg_dumpall -U julnow -f /tmp/backup.sql
docker compose cp postgres:/tmp/backup.sql "D:\julnow\backup-$(Get-Date -Format yyyy-MM-dd-HHmm).sql"
```

Check that the backup file is there and not empty. Copy the `PHOTOS_DIR` folder too if it has photos you want to keep. Then delete the databases and start again:

```powershell
docker compose down -v
.\scripts\start-demo.ps1
```

With Docker: skip `stop-demo.ps1` and run `docker compose up -d` in place of `start-demo.ps1`. With an empty `PHOTOS_DIR`, `down -v` deletes the uploaded photos too.

The services create the tables, the admins, the demo owners and tenants, and the demo listings again. Put the photos back:

```powershell
$env:JULNOW_DEMO_PASSWORD = '<demo password>'
.\demo-photos\load-photos.ps1
```

Photos: a new database has only photo links to picsum.photos, so they need internet on the phone and the laptop. `load-photos.ps1` puts real
files on the listings of Sok Dara, they work without internet. The listings of Chan Vuthy and Chea Sokun always need internet.

Check: Home shows 16 listings with photos (7 of them need internet for the photos), the admin web shows 3 listings in **Needs review**, and there are no bookings.

Sok Dara is on the Pro plan (10 listings) and has 9, so there is room for the condo of step 15. Chan Vuthy is on the trial with 5 active listings, which is the limit: when an admin
approves "Cheap condo, call me now", the web says that the plan has no more room.

Every start of auth-service puts the three owners of the late payment demo back, so `.\scripts\stop-demo.ps1` and `.\scripts\start-demo.ps1`
are enough to show it again (with Docker: `docker compose restart auth`). If Chea Sokun did not pay, the two listings stay paused until the next payment.

Every start of auth-service gives Chan Vuthy a new trial of 14 days. Sok Dara pays once, for 14 + 30 days. So reset the data on
27 December or later.

## 6. After the demo

`.\scripts\stop-demo.ps1`, and `Ctrl+C` in the admin web terminal. Postgres can keep running.
