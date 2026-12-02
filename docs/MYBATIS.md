# MyBatis in JulNow

All services use MyBatis. We write the SQL ourselves, MyBatis runs it and fills the Java objects.
Folders are in [RULES.md](RULES.md) D4. Table changes are only Flyway files (D2).

## Start here: the categories example

New to the code? Read `GET /api/categories` in julnow-listing-service first. It is small and has every layer.
Open the files in this order (paths under `src/main/java/com/julnow/listing/` unless written otherwise):

| # | File | What it does |
|---|---|---|
| 1 | `controller/CategoryController` | Reads the `Accept-Language` header, turns it into `en` or `km` with `common/LocaleResolver`, calls the service. No logic here. |
| 2 | `service/service/CategoryService` | The interface the controller uses. One method, `findAll(locale)`. |
| 3 | `service/serviceImpl/CategoryServiceImpl` | Calls the mapper, skips rows with no name, turns models into response records. `@Transactional(readOnly = true)`. |
| 4 | `mapper/category/CategoryMapper` | The mapper interface, one method `findAllActive(locale)`. |
| 5 | `src/main/resources/mybatis/category/CategoryMapper.xml` | The SQL: one query with JOINs, and a `resultMap` with a `<collection>` for the subcategories. |
| 6 | `model/category/Category`, `Subcategory` | What MyBatis fills from the rows. Getters only, no setters. `model/PriceUnit` is the enum for the price unit. |
| 7 | `model/dto/response/category/CategoryResponse`, `SubcategoryResponse` | Records sent as JSON. No ids: the apps use `code`. |
| 8 | `src/main/resources/db/migration/V2__create_category_tables.sql` | The 4 tables, the CHECKs, the indexes and the en/km seed. |
| 9 | `src/test/java/.../mapper/category/CategoryMapperTest` | Mapper tests on the real Postgres: km, en, fallback to en, inactive rows hidden, order. |

What this example shows:

- **Only `#{}`.** The locale goes into the SQL as `#{locale}`, never `${locale}`.
- **SQL lives in the XML**, not in annotations on the interface.
- **One JOIN query, not N+1.** We do not load the categories and then run one query per category. One query returns one row per subcategory, and the `resultMap` groups them by category `<id>`. `columnPrefix="sub_"` keeps the subcategory columns apart, and `notNullColumn="id"` gives an empty list when a category has no active subcategory.
- **The locale is checked before the SQL.** `LocaleResolver.resolve` only returns a value from its `SUPPORTED` list (`en` or `km`; a missing or unknown language becomes `en`). The mapper and service trust that value and do not check it again.
- **Enum for fixed values.** `default_price_unit` maps to `PriceUnit`. The enum and the table `CHECK` have the same values, so change them together.
- **A missing name does not break the list.** If a row has no `en` name, the name comes back null. The service skips that row and writes `log.warn` with the code only. The endpoint still returns 200.
- In a mapper test, change the data first and query after. MyBatis caches the same query inside one test.

## One mapper = two files

| File | Where | What |
|---|---|---|
| Java interface | `mapper/<module>/XxxMapper.java` | The methods, with `@Mapper` |
| XML | `src/main/resources/mybatis/<module>/XxxMapper.xml` | The SQL for each method |

They are joined by name: `namespace` in the XML is the full name of the interface, and each `id` is a method name.

Example from auth-service (a bit shortened):

```java
package com.julnow.auth.mapper.user;

// SQL is in resources/mybatis/user/AdminRoleMapper.xml
@Mapper
public interface AdminRoleMapper {

    // The role with its permissions
    Optional<AdminRole> findByCode(String code);
}
```

```xml
<?xml version="1.0" encoding="UTF-8" ?>
<!DOCTYPE mapper PUBLIC "-//mybatis.org//DTD Mapper 3.0//EN" "https://mybatis.org/dtd/mybatis-3-mapper.dtd">
<mapper namespace="com.julnow.auth.mapper.user.AdminRoleMapper">

    <resultMap id="adminRoleResult" type="com.julnow.auth.model.user.AdminRole">
        <id property="code" column="code"/>
        <result property="name" column="name"/>
        <result property="system" column="is_system"/>
        <!-- One row per permission, MyBatis groups them by code -->
        <collection property="permissions" ofType="com.julnow.auth.model.user.Permission">
            <result column="permission"/>
        </collection>
    </resultMap>

    <select id="findByCode" resultMap="adminRoleResult">
        SELECT r.code, r.name, r.is_system, p.permission
        FROM admin_roles r
        LEFT JOIN admin_role_permissions p ON p.role_code = r.code
        WHERE r.code = #{code}
    </select>

</mapper>
```

## Rules

- **Always `#{value}`, never `${value}`.** `#{}` is a safe parameter. `${}` pastes the text into the SQL (SQL injection).
- Column `created_at` fills field `createdAt` by itself (`map-underscore-to-camel-case`). Other names need a `<result>`.
- A method with two or more parameters needs `@Param("name")` on each one.
- A query for one row returns `Optional<Xxx>`. A list returns `List<Xxx>`.
- **Nothing is saved by itself.** Changing a Java object does nothing in the database. Call an `update` method.
- Insert that needs the new id: `<insert useGeneratedKeys="true" keyProperty="id" keyColumn="id">`.
- Enums are saved by name (`ACTIVE`), the same text as the `CHECK` in the table.
- A `LEFT JOIN` that gives many rows (permissions) needs `<id>` in the resultMap, so MyBatis can group them.
- Two requests must not change the same row at once (OTP tries)? Use `SELECT ... FOR UPDATE` inside a `@Transactional` method.

## Service

- The controller calls the interface in `service/service/`. The code is in `service/serviceImpl/XxxServiceImpl`.
- `@Transactional` goes on the `Impl` method. All mapper calls inside it are one transaction.
- `serviceImpl/` can also hold a small helper used only by the Impl classes (for example `AdminAccountCheck`).
- Constants that callers need (for example `OtpService.CODE_TTL`) live on the interface.

## Test a mapper

Runs against the local Postgres, every test is rolled back:

```java
@MybatisTest
@ImportAutoConfiguration(FlywayAutoConfiguration.class)
@AutoConfigureTestDatabase(replace = AutoConfigureTestDatabase.Replace.NONE)
class CategoryMapperTest { ... }
```

Add `@ActiveProfiles("test")` only when the service has an `application-test.yaml` (auth-service has one, listing and booking do not). Without that file the annotation does nothing.

## See the SQL

In every service `bootRun` uses `application-dev.yaml`, which turns on the debug log for the mapper package (for example `logging.level.com.julnow.listing.mapper: debug`).
The log then shows each SQL and its parameters (`==> Preparing: SELECT ...`).

## Master data and translations

Two kinds of values, two ways to show them in Khmer or English:

- **Fixed values** (statuses, price units, roles, error codes): only the code is stored and sent (`MONTH`, `ACTIVE`). Web and mobile translate it with `t()`. In Java it is an enum.
- **Master data** (categories, subcategories, later amenities and similar lists): a table with a stable `code`, plus a translation table with one row per locale. Every row must have an `en` name. The SQL uses `COALESCE(<requested locale name>, <en name>)`, so a missing translation shows English.

Logic, filters and URLs always use the `code` (or the id), never the name.
The database does not force the `en` row. The seed adds it, and the service skips a row with no name (see the categories example).

### Add a new language (for example `zh`)

No table or code redesign, just three small steps:

1. A new Flyway migration that allows the locale in both translation CHECKs (never edit V2):

   ```sql
   ALTER TABLE category_translations DROP CONSTRAINT chk_category_translations_locale;
   ALTER TABLE category_translations
       ADD CONSTRAINT chk_category_translations_locale CHECK (locale IN ('en', 'km', 'zh'));
   -- same for subcategory_translations / chk_subcategory_translations_locale
   ```

2. Seed the new rows (`locale = 'zh'`). Rows you skip fall back to English.
3. Add `"zh"` to `SUPPORTED` in `common/LocaleResolver`. Then update the Categories section in api-contract.md.

### Add a new master-data list (for example amenities)

Copy the categories files and rename them:

1. **Migration**: `amenities` (id, `code` with the UPPER_SNAKE CHECK, `sort_order`, `is_active`, `created_at`, `updated_at`) and `amenity_translations` (PK `(amenity_id, locale)`, the same locale CHECK, `name NOT NULL`). Seed an `en` row for every code.
2. **Mapper**: `mapper/amenity/AmenityMapper` + `resources/mybatis/amenity/AmenityMapper.xml`, with the same two LEFT JOINs (requested locale and `en`) and `COALESCE`.
3. **Model and response**: `model/amenity/Amenity` and a record in `model/dto/response/amenity/`. Send the `code`, not the id.
4. **Mapper test** like `CategoryMapperTest`: requested locale, fallback to `en`, inactive rows hidden, order.

Then the service and controller, only when an endpoint needs it (add it to api-contract.md first). Reuse `LocaleResolver`, do not write a second one.
