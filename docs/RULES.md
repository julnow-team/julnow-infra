# JulNow Rules

Ports, database, folders and code style. Setup is in [SETUP.md](SETUP.md), Git in [WORKFLOW.md](WORKFLOW.md).

## D1. Ports

| Service | Port | Database |
|---|---|---|
| Gateway | 8090 | none |
| Auth | 8081 | `julnow_auth` |
| Listing | 8082 | `julnow_listing` |
| Booking | 8083 | `julnow_booking` |
| Admin web | 5173 | none |
| PostgreSQL | 5433 | all 3 |

## D2. Database changes (Flyway)

Tables are created only by Flyway files in `src/main/resources/db/migration/`. Hibernate never creates tables.

- Name: `V<number>__<what>.sql` with **two** underscores, for example `V2__create_otp_codes_table.sql`. Numbers go up.
- **Never edit a migration after it is merged**, not even a space (Flyway stops with `checksum mismatch`). Add a new file instead.
- In listing and booking, `V1__init.sql` is only a placeholder. Real tables start at V2.
- Two people adding a migration at once? Agree on the numbers in the group first.
- Fixed values are `VARCHAR` + `CHECK`, not Postgres `ENUM` (Java: `@Enumerated(EnumType.STRING)`).

## D3. Who calls what

```
Mobile app / Admin web  →  Gateway (8090)  →  Auth / Listing / Booking
```

- The app and the admin web call **only the Gateway**, never a service port.
- A service never reads another service's database. It calls that service's API.
- The Gateway allows the admin web (`http://localhost:5173`) with CORS. Services do not need CORS.

## D4. Folders

**Spring Boot service.** Everything goes inside the main package (for example `com.julnow.auth`), or Spring ignores it. Feature folders plus `common` and `config`:

```
com.julnow.auth
├── auth       register, login, OTP
├── user       entity, repository, profile
├── security   JWT
├── common     error handling, response format
└── config     Spring configuration
```

All services use Gradle (`build.gradle`, `settings.gradle`) and `application.yaml`.

**Flutter app.** One folder per feature, shared code in `core`:

```
lib/
├── core/        theme, router, network, widgets
└── features/<feature>/presentation/   screens
```

**Admin web (React).**

```
src/
├── api/          calls to the Gateway
├── components/   shared UI
├── pages/        one folder per screen
├── lib/          helpers: token, money, date
└── styles/       tokens.css (colours and spacing from Figma)
```

Use colours from `tokens.css` through Tailwind, never hex in a page.

## D5. Code style

- Simple code your teammates can read. Short comments only where the code is not obvious.
- Follow the structure that is already in the repo.
- React: function components only. Keep the login token in memory, never in `localStorage`.
- Flutter: start with `StatelessWidget`, use `ConsumerWidget` for a Riverpod provider, `StatefulWidget` only for a controller or `dispose()`.
