# Naming in the Spring services

For **new code only**. Do not rename existing classes to fit this page. Folders are in [RULES.md](RULES.md) D4, how to write
a mapper is in [MYBATIS.md](MYBATIS.md), who owns which table is in [DB-MAP.md](DB-MAP.md).

## From the table to the files

Example: the table `payment_methods`, module `payment`.

| What | Name | Example |
|---|---|---|
| Table | plural, snake_case | `payment_methods` |
| Migration | `V<n>__<verb>_<what>.sql` | `V13__create_payment_tables.sql` |
| Model | the table in singular | `model/payment/PaymentMethod` |
| Fixed values (`VARCHAR` + `CHECK`) | enum, column name or its meaning | `model/payment/PaymentStatus` |
| Mapper | Model + `Mapper` | `mapper/payment/PaymentMethodMapper` |
| SQL | the same name as the mapper | `resources/mybatis/payment/PaymentMethodMapper.xml` |
| Service | Model + `Service`, and `ServiceImpl` | `PaymentMethodService`, `PaymentMethodServiceImpl` |
| Controller | Model + `Controller` | `PaymentMethodController` |
| Request body | what it asks + `Request` | `PaymentMethodRequest` |
| Response body | Model + `Response`, a list `ListResponse` | `PaymentMethodResponse`, `PaymentMethodListResponse` |
| Test | the class + `Test`, same folder | `PaymentMethodControllerTest` |

- Column `created_at` is the field `createdAt` in Java and in JSON.
- Path: plural and with a dash, `/api/auth/me/payment-methods`.
- Migration number: the next free one after the highest on `main`. No number is reserved for a later task, Flyway refuses a
  lower number after a higher one has run. In auth-service V11 and V12 stay unused.

## A prefix says who uses it

| Prefix | For | Example |
|---|---|---|
| none | the app, public or logged in | `ListingController` |
| `Owner` / `My` | the owner and the own data | `OwnerListingController`, `MyListing` |
| `Admin` | the admin web, `/api/admin/**` | `AdminListingController`, `AdminListingMapper` |
| `Internal` | another service, `/internal/**` with the secret | `InternalListingController` |

One table can have more than one mapper, when the owner, the admin and the public need different queries.

## Method names

| Layer | Names |
|---|---|
| Mapper | `findById`, `findByUserId`, `findAll`, `countAll`, `insert`, `update`, `delete`, `findByIdForUpdate` (locks the row) |
| Service | what the user does: `checkout`, `pay`, `resubmit` |
| Mapper parameters | `@Param` when there are two or more |

- A model never goes out as JSON, a `Response` record does.
- Error codes are `UPPER_SNAKE` and are written in the API contract first: `PAYMENT_METHOD_NOT_FOUND`.
