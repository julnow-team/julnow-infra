# MyBatis in JulNow

All services use MyBatis. We write the SQL ourselves, MyBatis runs it and fills the Java objects.
Folders are in [RULES.md](RULES.md) D4. Table changes are only Flyway files (D2).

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
@ActiveProfiles("test")
class UserMapperTest { ... }
```

## See the SQL

In auth-service, `bootRun` uses `application-dev.yaml`, which has `logging.level.com.julnow.auth.mapper: debug`.
The log then shows each SQL and its parameters (`==> Preparing: SELECT ...`).
Listing and booking have no dev profile yet: add the same line there when they get one.
