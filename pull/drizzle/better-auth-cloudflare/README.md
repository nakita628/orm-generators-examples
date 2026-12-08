# drizzle/better-auth-cloudflare

The tables drizzle-kit creates from the Drizzle schema of [apps/drizzler/examples/better-auth-cloudflare](../../../apps/drizzler/examples/better-auth-cloudflare), as SQL: [source.sql](source.sql). `prisma db pull` writes them up as [schema.prisma](schema.prisma) (with 12 changes so that Prisma accepts it, listed in its header), and from that write-up Prisma and every ORM hekireki generates create tables of their own; their SQL is in [sql/](sql), dumped the way source.sql is, and held to it here.

`=` identical · `≈` the same but for constraint and index names, and the order of columns and statements · `≠` tables written differently, or statements one side has and the other does not. The last column holds each ORM's SQL to what Prisma itself creates from the same write-up: a difference there is the ORM's or hekireki's, one only against source.sql is something the write-up does not say.

| From the write-up | Creates the tables with | SQL | Against source.sql | Against prisma.sql |
| --- | --- | --- | --- | --- |
| Prisma: schema.prisma | `prisma db push` | [prisma.sql](sql/prisma.sql) | ≠ 3 tables written differently ([diff](sql/prisma.diff)) |  |
| hekireki-drizzle | `drizzle-kit export` | [drizzle.sql](sql/drizzle.sql) | ≠ 3 tables written differently, 2 tables only in source.sql ([diff](sql/drizzle.diff)) | ≠ 2 |
| hekireki-kysely | — | — | writes types only | — |
| hekireki-sqlalchemy | `metadata.create_all()` | [sqlalchemy.sql](sql/sqlalchemy.sql) | ≠ 3 tables written differently, 2 tables only in source.sql ([diff](sql/sqlalchemy.diff)) | ≠ 2 |
| hekireki-django | `makemigrations`, `migrate` | [django.sql](sql/django.sql) | ≠ 3 tables written differently, 2 tables only in source.sql ([diff](sql/django.diff)) | ≠ 4 |
| hekireki-gorm | `AutoMigrate` | [gorm.sql](sql/gorm.sql) | ≠ 3 tables written differently, 2 tables only in source.sql ([diff](sql/gorm.diff)) | ≠ 2 |
| hekireki-sea-orm | `Schema::create_table_from_entity` | [sea-orm.sql](sql/sea-orm.sql) | ≠ 3 tables written differently, 2 tables only in source.sql ([diff](sql/sea-orm.diff)) | ≠ 3 |
| hekireki-ecto | — | — | writes schemas only (no migrations) | — |
| hekireki-activerecord | — | — | writes models only (no migrations) | — |
| hekireki-eloquent | — | — | writes models only (no migrations) | — |
| hekireki-efcore | `EnsureCreated()` | [efcore.sql](sql/efcore.sql) | ≠ 3 tables written differently, 2 tables only in source.sql ([diff](sql/efcore.diff)) | ≠ 4 |
| hekireki-exposed | `SchemaUtils.create` | — | not generated | — |

5 models, sqlite. hekireki 0.61.0, Prisma 8.1.0-dev.9. The same code run against source.sql's tables: [results/better-auth-cloudflare.md](../results/better-auth-cloudflare.md).

<details><summary>Prisma: schema.prisma: 3 tables written differently</summary>

```diff
@@ "rate_limits"
- "id" TEXT
+ "id" TEXT NOT NULL
@@ "sessions"
- "id" TEXT
+ "id" TEXT NOT NULL
@@ "users"
- "id" TEXT
+ "id" TEXT NOT NULL
```

</details>

<details><summary>hekireki-drizzle: 3 tables written differently, 2 tables only in source.sql</summary>

```diff
- "accounts" (the table is only in source.sql)
@@ "rate_limits"
- "id" TEXT
+ "id" TEXT NOT NULL
@@ "sessions"
- "id" TEXT
+ "id" TEXT NOT NULL
@@ "users"
- "id" TEXT
+ "id" TEXT NOT NULL
- "verifications" (the table is only in source.sql)
```

</details>

<details><summary>hekireki-sqlalchemy: 3 tables written differently, 2 tables only in source.sql</summary>

```diff
- "accounts" (the table is only in source.sql)
@@ "rate_limits"
- "id" TEXT
+ "id" TEXT NOT NULL
@@ "sessions"
- "id" TEXT
+ "id" TEXT NOT NULL
@@ "users"
- "id" TEXT
+ "id" TEXT NOT NULL
- "verifications" (the table is only in source.sql)
```

</details>

<details><summary>hekireki-django: 3 tables written differently, 2 tables only in source.sql</summary>

```diff
- "accounts" (the table is only in source.sql)
@@ "rate_limits"
- "id" TEXT
+ "id" TEXT NOT NULL
@@ "sessions"
- "id" TEXT
+ "id" TEXT NOT NULL
- "created_at" INTEGER NOT NULL DEFAULT cast(unixepoch('subsecond') * 1000 as integer)
+ "created_at" INTEGER NOT NULL DEFAULT ((cast(unixepoch('subsecond') * 1000 as integer)))
- FOREIGN KEY ("user_id") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE CASCADE
+ FOREIGN KEY ("user_id") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE NO ACTION
@@ "users"
- "id" TEXT
+ "id" TEXT NOT NULL
- "email_verified" INTEGER NOT NULL DEFAULT false
+ "email_verified" INTEGER NOT NULL DEFAULT (false)
- "created_at" INTEGER NOT NULL DEFAULT cast(unixepoch('subsecond') * 1000 as integer)
+ "created_at" INTEGER NOT NULL DEFAULT ((cast(unixepoch('subsecond') * 1000 as integer)))
- "updated_at" INTEGER NOT NULL DEFAULT cast(unixepoch('subsecond') * 1000 as integer)
+ "updated_at" INTEGER NOT NULL DEFAULT ((cast(unixepoch('subsecond') * 1000 as integer)))
- "is_anonymous" INTEGER DEFAULT false
+ "is_anonymous" INTEGER DEFAULT (false)
- "verifications" (the table is only in source.sql)
```

</details>

<details><summary>hekireki-gorm: 3 tables written differently, 2 tables only in source.sql</summary>

```diff
- "accounts" (the table is only in source.sql)
@@ "rate_limits"
- "id" TEXT
+ "id" TEXT NOT NULL
@@ "sessions"
- "id" TEXT
+ "id" TEXT NOT NULL
@@ "users"
- "id" TEXT
+ "id" TEXT NOT NULL
- "verifications" (the table is only in source.sql)
```

</details>

<details><summary>hekireki-sea-orm: 3 tables written differently, 2 tables only in source.sql</summary>

```diff
- "accounts" (the table is only in source.sql)
@@ "rate_limits"
- "id" TEXT
+ "id" TEXT NOT NULL
@@ "sessions"
- "id" TEXT
+ "id" TEXT NOT NULL
- INDEX ("user_id")
@@ "users"
- "id" TEXT
+ "id" TEXT NOT NULL
- "verifications" (the table is only in source.sql)
```

</details>

<details><summary>hekireki-efcore: 3 tables written differently, 2 tables only in source.sql</summary>

```diff
- "accounts" (the table is only in source.sql)
@@ "rate_limits"
- "id" TEXT
+ "id" TEXT NOT NULL
@@ "sessions"
- "id" TEXT
+ "id" TEXT NOT NULL
- "created_at" INTEGER NOT NULL DEFAULT cast(unixepoch('subsecond') * 1000 as integer)
+ "created_at" INTEGER NOT NULL DEFAULT (cast(unixepoch('subsecond') * 1000 as integer))
@@ "users"
- "id" TEXT
+ "id" TEXT NOT NULL
- "created_at" INTEGER NOT NULL DEFAULT cast(unixepoch('subsecond') * 1000 as integer)
+ "created_at" INTEGER NOT NULL DEFAULT (cast(unixepoch('subsecond') * 1000 as integer))
- "updated_at" INTEGER NOT NULL DEFAULT cast(unixepoch('subsecond') * 1000 as integer)
+ "updated_at" INTEGER NOT NULL DEFAULT (cast(unixepoch('subsecond') * 1000 as integer))
- "verifications" (the table is only in source.sql)
```

</details>

Written by `node pull/pull.mjs`; do not edit.
