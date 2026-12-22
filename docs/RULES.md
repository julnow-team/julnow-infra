# JulNow Rules

Ports, database, folders and code style. Setup is in [SETUP.md](SETUP.md), Git in [WORKFLOW.md](WORKFLOW.md),
how to write a MyBatis mapper in [MYBATIS.md](MYBATIS.md).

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

Tables are created only by Flyway files in `src/main/resources/db/migration/`. Never run a table change by hand.

- Name: `V<number>__<what>.sql` with **two** underscores, for example `V2__create_otp_codes_table.sql`. Numbers go up.
- **Never edit a migration after it is merged**, not even a space (Flyway stops with `checksum mismatch`). Add a new file instead.
- In listing and booking, `V1__init.sql` is only a placeholder. Real tables start at V2.
- Two people adding a migration at once? Agree on the numbers in the group first.
- Fixed values are `VARCHAR` + `CHECK`, not Postgres `ENUM`. In Java they are an `enum`, MyBatis saves its name.

## D3. Who calls what

```
Mobile app / Admin web  →  Gateway (8090)  →  Auth / Listing / Booking
```

- The app and the admin web call **only the Gateway**, never a service port.
- A service never reads another service's database. It calls that service's API.
- The Gateway allows the admin web (`http://localhost:5173`) with CORS. Services do not need CORS.

## D4. Folders

**Spring Boot service.** Everything goes inside the main package (for example `com.julnow.auth`), or Spring ignores it.
Layer folders, and inside them one folder per module (`user`, `auth`, `listing`, `booking`...):

```
com.julnow.auth
├── controller/                          REST endpoints, no logic
├── service/service/                     interfaces (AdminAuthService)
├── service/serviceImpl/                 implementations (AdminAuthServiceImpl), @Transactional here
├── mapper/<module>/                     MyBatis mappers (UserMapper)
├── model/<module>/                      classes filled from the tables (User, OtpCode)
├── model/dto/request/<module>/<feature>/    request bodies (auth/login/AdminLoginRequest)
├── model/dto/response/<module>/<feature>/   response bodies (auth/mfa/MfaResponse)
├── security/                            JWT, login from the Gateway headers
├── common/                              error handling ({ code, detail })
└── config/                              Spring configuration, startup setup
```

SQL goes in `src/main/resources/mybatis/<module>/XxxMapper.xml`, next to its Java mapper of the same module.
See [MYBATIS.md](MYBATIS.md).

All services use Gradle (`build.gradle`, `settings.gradle`) and `application.yaml`.

**Flutter app.** One folder per feature, shared code in `core`:

```
lib/
├── core/        network, router, theme, l10n, widgets
└── features/<feature>/
    ├── data/            model + repository (the API call)
    └── presentation/    providers, screens, widgets
```

`test/` has the same folders. How to add a feature: [MOBILE.md](MOBILE.md).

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
- React: function components only. Keep the login session in `sessionStorage`, never in `localStorage`.
- Flutter: start with `StatelessWidget`, use `ConsumerWidget` for a Riverpod provider, `StatefulWidget` only for a controller or `dispose()`.
- Flutter: a widget never uses Dio. Widget → provider → repository → Dio.
- Flutter: no text in Dart code, it goes in `app_en.arb` and `app_km.arb`. Colours come from `AppColors`.
- Flutter: use `LoadingView`, `ErrorView` and `EmptyView` for every API screen.
- Flutter: run `dart format .` before every commit.

## D6. New service checklist

Starting a new Spring service? Copy listing-service (categories example, security files, tests). Every service must have:

- **Folders:** the D4 folders. In a new service each top-level package (`common`, `config`, `controller`, `mapper`, `model`, `security`, `service`) has a `package-info.java` with one or two comment lines about what goes in it. This also keeps a folder with no class yet in Git. SQL goes in `src/main/resources/mybatis/<module>/`.
- **build.gradle:** the same plugins and dependencies as auth-service, but without `oauth2-resource-server` and its test starter (the Gateway checks the JWT). `bootRun` runs with the `dev` profile.
- **Config files:**
  - `application.yaml`: port from D1, its own database, Flyway, MyBatis, health.
  - `application-dev.yaml`: SQL debug log for its mapper package.
  - `application-test.yaml`: only when a test needs a setting. Then every test class that needs it has `@ActiveProfiles("test")`.
- **common/:** `ApiException`, `ErrorResponse` (`{ code, detail }`), `GlobalExceptionHandler`, `RestAuthenticationEntryPoint`, `RestAccessDeniedHandler`.
- **security/ and config/:** `security/GatewayHeadersFilter` and `config/SecurityConfig`. Auth, listing and booking all use the same two classes, so copy them and change only the open paths.
  - Open paths are in `SecurityConfig`. `/api/admin/**` needs `ROLE_ADMIN`.
  - Every other rule is on the endpoint with `@PreAuthorize`.
- **Flyway:** a `V1__...sql` migration (see D2).
- **Gateway:** a route for the new service.
- **Tests:** `contextLoads`, `GlobalExceptionHandlerTest`, `GatewayHeadersFilterTest`, one mapper test per mapper, one controller test per controller.
  - A path test for `SecurityConfig`. Listing has `PublicPathsTest` (public and protected paths). Booking has `ProtectedPathsTest` (booking has no public endpoint, so every path needs login).
  - These tests use a test-only controller with fake mappings for endpoints that do not exist yet. When you add the real endpoint (for example `GET /api/bookings` or `GET /api/listings/{id}`), delete the same mapping from the test controller. If you forget, that test fails with `Ambiguous mapping`.

**Public endpoint rule.** Every new public endpoint must:

1. be in the `SecurityConfig` open list,
2. have a test: open with no headers, open with garbage `X-User-*` headers and a bad `Authorization` header, and its neighbour paths still need login,
3. have no `@PreAuthorize`. A guest would get 403 instead of 401, because `GlobalExceptionHandler` handles `AccessDeniedException`. Check the role inside the service, or use a path rule in `SecurityConfig`.

Then decide if it also goes in the Gateway `PUBLIC_PATHS`. Leaving it out does not block guests: a request with no token always passes the Gateway. `PUBLIC_PATHS` only makes the Gateway ignore a bad or expired token. Add it only if the endpoint must ignore the token completely (like `GET /api/categories`). If a logged-in user gets something extra from the same endpoint (the token is optional, for example the listing detail with the wishlist heart), leave it out of `PUBLIC_PATHS`. Write that choice in `api-contract.md`.

Public detail paths use a numeric id, `GET /api/listings/{id:\d+}`, so words like `mine` never match. Never open a whole `/**`.

**Swagger in production.** Set `SPRINGDOC_API_DOCS_ENABLED=false` and `SPRINGDOC_SWAGGER_UI_ENABLED=false`. No code change. The Swagger paths then answer 404.
