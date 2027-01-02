# JulNow Setup

From an empty laptop to everything running. Run every command in **PowerShell 7** (`pwsh`).
After setup, read [WORKFLOW.md](WORKFLOW.md) (daily work, Git) and [RULES.md](RULES.md) (ports, database, folders).

## A1. Install the tools

Same versions on every laptop means the same result.

| Tool | Version | Install |
|---|---|---|
| PowerShell | 7.x | `winget install Microsoft.PowerShell` |
| Git | latest | `winget install Git.Git` |
| GitHub CLI | latest | `winget install GitHub.cli` |
| JDK (Temurin) | **21** | `winget install EclipseAdoptium.Temurin.21.JDK` |
| Docker Desktop | latest | https://www.docker.com/products/docker-desktop |
| Node.js | LTS | `winget install OpenJS.NodeJS.LTS` |
| Flutter | **3.44.3** | below |
| Android Studio | latest | https://developer.android.com/studio (emulator) |
| IntelliJ IDEA | latest | https://www.jetbrains.com/idea (free license: https://www.jetbrains.com/community/education with your `@rupp.edu.kh` email) |
| Gradle | none | comes with each repo (`gradlew.bat`), do not install it |

**Flutter 3.44.3 only.** Never run `flutter upgrade`: another version changes `pubspec.lock` and breaks the team's builds.

```powershell
git clone https://github.com/flutter/flutter.git -b 3.44.3 C:\src\flutter
$p = [Environment]::GetEnvironmentVariable('Path', 'User')
[Environment]::SetEnvironmentVariable('Path', "$p;C:\src\flutter\bin", 'User')
```

Open a new terminal, then:

```powershell
flutter doctor --android-licenses
$PSVersionTable.PSVersion.Major; git --version; gh --version; java -version; docker --version; node --version; flutter --version
```

Check: the first line is `7`, Java says `21`, Flutter says `3.44.3`.

## A2. Git and GitHub

```powershell
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
gh auth login
```

Use the same name and email as your GitHub account. For `gh auth login` choose **GitHub.com → HTTPS → Login with a web browser**. Accept the invite to the **julnow-team** organization (your email or https://github.com/julnow-team).

Check: `gh auth status` shows `Logged in to github.com`.

## A3. Get the code

From GitHub only, never from a zip or a USB stick (no history, you cannot push it).

```powershell
mkdir D:\julnow
cd D:\julnow
git clone https://github.com/julnow-team/julnow-infra.git
.\julnow-infra\scripts\clone-all.ps1
```

Check: `ls D:\julnow` shows 7 folders: `julnow-infra`, `julnow-gateway`, `julnow-auth-service`, `julnow-listing-service`, `julnow-booking-service`, `julnow-admin-web`, `julnow-mobile`.

## A4. Run the database and the 4 services

**1. Database.** Open Docker Desktop, wait for "Engine running", then:

```powershell
cd D:\julnow\julnow-infra
docker compose up -d postgres
docker compose ps
```

Check: `(healthy)` and `127.0.0.1:5433->5432`. We use 5433 so it does not clash with a Postgres on Windows.

**2. Services.** One terminal per service, database first:

| Service | Folder | Port |
|---|---|---|
| Auth | `D:\julnow\julnow-auth-service` | 8081 |
| Listing | `D:\julnow\julnow-listing-service` | 8082 |
| Booking | `D:\julnow\julnow-booking-service` | 8083 |
| Gateway | `D:\julnow\julnow-gateway` | 8090 |

```powershell
cd D:\julnow\julnow-auth-service
.\gradlew.bat bootRun
```

auth-service, listing-service and booking-service call each other with a shared secret. Set the same text (32 characters or
more, your own, never commit it) in **all three** terminals before `bootRun`. With different values, new listings and Approve
answer 503 and bookings fail. In IntelliJ: **Edit Configurations → Environment variables**.

```powershell
$env:INTERNAL_API_SECRET = "<your-secret>"
```

listing-service saves uploaded photos in the folder `PHOTOS_DIR`, and auth-service saves the profile photos in `profile`
inside it. The default `./uploads` depends on where the service is started (IntelliJ or `bootRun`), so photos can seem lost.
Set one full path, once per laptop, then open the terminal and IntelliJ again:

```powershell
[Environment]::SetEnvironmentVariable('PHOTOS_DIR', 'D:\julnow\photos', 'User')
```

**Back up this folder together with the database.** The database has only the photo links, the files are only here.

The first run downloads Gradle and libraries (a few minutes, needs internet). Check: the log ends with `Started ...Application`. Stop with `Ctrl+C`.

**Or in IntelliJ:**

1. **File → Open** the service folder, **Trust Project**.
2. **Settings → Build, Execution, Deployment → Build Tools → Gradle → Gradle JVM**: **21**.
3. **File → Project Structure → Project → SDK**: **21** (not in the list: **Add SDK → Download JDK → 21**).
4. Wait for the Gradle import, open `...Application.java`, click the green ▶.
5. auth-service, listing-service and the Gateway need the `dev` profile: **Run → Edit Configurations → Active profiles**: `dev`.
   Without it they stop at start: `JWT_SECRET` (auth-service, Gateway) or `INTERNAL_API_SECRET` (auth-service, listing-service) is not set.
   booking-service has no secret of its own, it always needs `INTERNAL_API_SECRET`.
   `bootRun` sets `dev` by itself. On an empty database, listing-service in `dev` also adds demo listings.

Database login for IntelliJ Database or any SQL tool: host `localhost`, port `5433`, user `julnow`, password `julnow_dev_password`, databases `julnow_auth`, `julnow_listing`, `julnow_booking`. This password is for your own laptop only. Real secrets go in `.env`, never committed.

## A5. Run the admin web

The login always uses the real API, so start the database, auth-service and the Gateway first (A4).
The other pages use the real API too: Overview needs auth, listing and booking-service, Users needs auth-service, Listings needs listing-service.

```powershell
cd D:\julnow\julnow-admin-web
npm install
Copy-Item .env.example .env.local
npm run dev
```

Open http://localhost:5173 and log in with `admin` (or `admin@julnow.com`) / `Admin@123`. The 6 digit code is new each time:
auth-service writes it to its log, `OTP for admin@julnow.com: <code>` (only with `bootRun`, dev profile).
Run `npm install` again after a pull that changes `package.json`.

## A6. Run the mobile app

Home loads the categories from the real API, so start the database, listing-service and the Gateway first (A4).

1. Android Studio: **More Actions → Virtual Device Manager → + → Create Virtual Device → Pixel 8 → Next**, newest system image, **Finish** (once).
2. Start the emulator and the app (use the IDs from `flutter emulators` and `flutter devices`):

```powershell
flutter emulators --launch Pixel_8
cd D:\julnow\julnow-mobile
flutter pub get
flutter run -d emulator-5554
```

The first build takes 2 to 5 minutes. `r` reloads, `q` quits. From the emulator your computer is `10.0.2.2`, and the app already uses `http://10.0.2.2:8090`.

Real phone: turn on **USB debugging**, same Wi-Fi as the laptop, and run `flutter run --dart-define=API_URL=http://<your-ip>:8090` (find the IP with `ipconfig`).

Folders and how to add a screen: [MOBILE.md](MOBILE.md).

## A7. Check it works

| What | Open or run | You should see |
|---|---|---|
| 3 databases | `docker compose exec postgres psql -U julnow -d postgres -c "\l"` | `julnow_auth`, `julnow_listing`, `julnow_booking` |
| Gateway, Auth, Listing, Booking | http://localhost:8090 / 8081 / 8082 / 8083 `/actuator/health` | `"status":"UP"` |
| Swagger | http://localhost:8081/swagger-ui/index.html (also 8082, 8083) | the Swagger page |
| Flyway | the service log | `Successfully validated 1 migration` |
| Routing | `(Invoke-WebRequest http://localhost:8090/api/categories -SkipHttpErrorCheck).StatusCode` | `404` = reached listing. `503` = listing is not running. |
| Admin web | http://localhost:5173 | the login page |
| Mobile | the emulator | Home with the cards All, Rental, Stay, Travel |

A database has tables only after its service has run once.

---

## Part E: Common problems

| Problem | Fix |
|---|---|
| `Port 8090 was already in use` (or 8081-8083) | See which program has it: `Get-Process -Id (Get-NetTCPConnection -LocalPort 8090).OwningProcess`. Close it. Or run the Gateway on another port: `$env:SERVER_PORT='8095'; .\gradlew.bat bootRun`, then use that port in `.env.local` (`VITE_API_URL`) and in `flutter run --dart-define=API_URL=http://10.0.2.2:8095`. |
| A request returns `503` and `<service> is not running` | That service is down. Start it (A4). |
| Flutter is not 3.44.3, or the Android build says a Gradle version is wrong | `cd C:\src\flutter; git fetch --tags; git checkout 3.44.3`, then in `julnow-mobile`: `flutter clean; flutter pub get`. Never `flutter upgrade`. |
| `git` is not recognized | Install Git (A1), close the terminal, open a new one. |
| `fatal: detected dubious ownership in repository` | On your own laptop: `git config --global --add safe.directory '*'` |
| IntelliJ: `Unsupported class file major version`, or Gradle JVM is not 21 | **Settings → Build Tools → Gradle → Gradle JVM**: 21, then **Reload All Gradle Projects**. |
| IntelliJ: `JDK "temurin-21" is not found` | **Project Structure → Project → SDK → Add SDK → Download JDK → 21**. |
| Gradle: `Could not resolve ...` / `Could not GET ...` | Internet dropped. Run again, or **Reload All Gradle Projects**. |
| `gradlew.bat` is not recognized | Wrong folder. `cd` into the service folder and use `.\gradlew.bat`. |
| `password authentication failed for user "julnow"` | Another Postgres on Windows uses 5432. Use port **5433**. |
| `database "julnow" does not exist` | Add `-d postgres` (or `-d julnow_auth`) to `psql`. |
| The 3 databases are missing | The init script runs once: `docker compose down -v`, then `docker compose up -d postgres`. |
| `cannot connect to the Docker daemon` | Open Docker Desktop, wait for "Engine running". |
| `ERR_EMPTY_RESPONSE` on `localhost:5433` | A database is not a website. Use IntelliJ Database or `psql`. |
| `ERR_CONNECTION_REFUSED` on `localhost:8081` | The service is not running or crashed. Read its terminal. |
| Flyway: `checksum mismatch` | A merged migration was changed. `git restore` it (see [RULES.md](RULES.md) D2). |
| A Spring class does nothing, no error | Wrong package (see [RULES.md](RULES.md) D4). |
| `flutter emulators --launch <...>` ParserError | Replace `<...>` with the real ID, for example `Pixel_8`. |
| The app can't reach the API from a real phone | Use your laptop's IP (A6), not `10.0.2.2`. |
| Mobile: `Can't connect. Check your internet and try again.` | The app can't reach the Gateway. Start it (A4), check the port in `API_URL`, then tap **Try again**. |
| Mobile: `Something went wrong. Please try again later.` on Home | The Gateway answers but listing-service is down (`503`) or has an error. Start it (A4) or read its log. |
| Mobile: Android build fails at `:jni:compileDebugJavaWithJavac` | `shared_preferences_android` must stay at `2.4.28` in `pubspec.yaml` (`dependency_overrides`). Restore that line and `pubspec.lock`, then `flutter pub get`. |
| Mobile: Kotlin build error when the project is on `D:` and the pub cache is on `C:` | Add the line `kotlin.incremental=false` to `C:\Users\<you>\.gradle\gradle.properties`, then run again. |
| `npm` is not recognized | Install Node.js (A1), open a new terminal. |
| Admin web: `blocked by CORS policy` | Pull and restart julnow-gateway (it allows `http://localhost:5173`). |
| Admin web: blank page | Check `.env.local` (A5) and the browser console (F12). |

Git problems (`git branch -d`, `gh pr create`, wrong branch) are in [WORKFLOW.md](WORKFLOW.md).
