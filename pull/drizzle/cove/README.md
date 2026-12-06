# drizzle/cove

The tables drizzle-kit creates from the Drizzle schema of [apps/drizzler/examples/cove](../../../apps/drizzler/examples/cove), as SQL: [source.sql](source.sql). `prisma db pull` writes them up as [schema.prisma](schema.prisma), and from that write-up Prisma and every ORM hekireki generates create tables of their own; their SQL is in [sql/](sql), dumped the way source.sql is, and held to it here.

`=` identical · `≈` the same but for constraint and index names, and the order of columns and statements · `≠` tables written differently, or statements one side has and the other does not. The last column holds each ORM's SQL to what Prisma itself creates from the same write-up: a difference there is the ORM's or hekireki's, one only against source.sql is something the write-up does not say.

| From the write-up | Creates the tables with | SQL | Against source.sql | Against prisma.sql |
| --- | --- | --- | --- | --- |
| Prisma: schema.prisma | `prisma db push` | [prisma.sql](sql/prisma.sql) | ≠ 4 tables written differently ([diff](sql/prisma.diff)) |  |
| hekireki-drizzle | `drizzle-kit export` | [drizzle.sql](sql/drizzle.sql) | ≠ 4 tables written differently ([diff](sql/drizzle.diff)) | = |
| hekireki-kysely | — | — | writes types only | — |
| hekireki-sqlalchemy | `metadata.create_all()` | [sqlalchemy.sql](sql/sqlalchemy.sql) | ≠ 4 tables written differently ([diff](sql/sqlalchemy.diff)) | = |
| hekireki-django | `makemigrations`, `migrate` | [django.sql](sql/django.sql) | ≠ 4 tables written differently ([diff](sql/django.diff)) | ≠ 4 |
| hekireki-gorm | `AutoMigrate` | [gorm.sql](sql/gorm.sql) | ≠ 4 tables written differently ([diff](sql/gorm.diff)) | = |
| hekireki-sea-orm | `Schema::create_table_from_entity` | [sea-orm.sql](sql/sea-orm.sql) | ≠ 4 tables written differently ([diff](sql/sea-orm.diff)) | ≠ 3 |
| hekireki-ecto | — | — | writes schemas only (no migrations) | — |
| hekireki-activerecord | — | — | writes models only (no migrations) | — |
| hekireki-eloquent | — | — | writes models only (no migrations) | — |
| hekireki-efcore | `EnsureCreated()` | [efcore.sql](sql/efcore.sql) | ≠ 4 tables written differently ([diff](sql/efcore.diff)) | = |
| hekireki-exposed | `SchemaUtils.create` | [exposed.sql](sql/exposed.sql) | ≠ 4 tables written differently ([diff](sql/exposed.diff)) | ≈ |

4 models, postgresql. hekireki 0.59.1, Prisma 8.1.0-dev.9. The same code run against source.sql's tables: [results/cove.md](../results/cove.md).

<details><summary>Prisma: schema.prisma: 4 tables written differently</summary>

```diff
@@ public."user"
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
- updated_at timestamp without time zone DEFAULT now() NOT NULL
+ updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.account
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.session
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.verification
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
- updated_at timestamp without time zone DEFAULT now() NOT NULL
+ updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
```

</details>

<details><summary>hekireki-drizzle: 4 tables written differently</summary>

```diff
@@ public."user"
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
- updated_at timestamp without time zone DEFAULT now() NOT NULL
+ updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.account
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.session
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.verification
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
- updated_at timestamp without time zone DEFAULT now() NOT NULL
+ updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
```

</details>

<details><summary>hekireki-sqlalchemy: 4 tables written differently</summary>

```diff
@@ public."user"
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
- updated_at timestamp without time zone DEFAULT now() NOT NULL
+ updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.account
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.session
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.verification
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
- updated_at timestamp without time zone DEFAULT now() NOT NULL
+ updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
```

</details>

<details><summary>hekireki-django: 4 tables written differently</summary>

```diff
@@ public."user"
- email_verified boolean DEFAULT false NOT NULL
+ email_verified boolean NOT NULL
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone NOT NULL
- updated_at timestamp without time zone DEFAULT now() NOT NULL
+ updated_at timestamp without time zone NOT NULL
+ INDEX USING btree (email text_pattern_ops)
+ INDEX USING btree (id text_pattern_ops)
@@ public.account
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone NOT NULL
- FOREIGN KEY (user_id) REFERENCES public."user"(id) ON DELETE CASCADE
+ FOREIGN KEY (user_id) REFERENCES public."user"(id) DEFERRABLE INITIALLY DEFERRED
+ INDEX USING btree (id text_pattern_ops)
@@ public.session
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone NOT NULL
- FOREIGN KEY (user_id) REFERENCES public."user"(id) ON DELETE CASCADE
+ FOREIGN KEY (user_id) REFERENCES public."user"(id) DEFERRABLE INITIALLY DEFERRED
+ INDEX USING btree (id text_pattern_ops)
+ INDEX USING btree (token text_pattern_ops)
@@ public.verification
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone NOT NULL
- updated_at timestamp without time zone DEFAULT now() NOT NULL
+ updated_at timestamp without time zone NOT NULL
+ INDEX USING btree (id text_pattern_ops)
```

</details>

<details><summary>hekireki-gorm: 4 tables written differently</summary>

```diff
@@ public."user"
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
- updated_at timestamp without time zone DEFAULT now() NOT NULL
+ updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.account
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.session
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.verification
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
- updated_at timestamp without time zone DEFAULT now() NOT NULL
+ updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
```

</details>

<details><summary>hekireki-sea-orm: 4 tables written differently</summary>

```diff
@@ public."user"
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
- updated_at timestamp without time zone DEFAULT now() NOT NULL
+ updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.account
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
- INDEX USING btree (user_id)
@@ public.session
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
- INDEX USING btree (user_id)
@@ public.verification
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
- updated_at timestamp without time zone DEFAULT now() NOT NULL
+ updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
- INDEX USING btree (identifier)
```

</details>

<details><summary>hekireki-efcore: 4 tables written differently</summary>

```diff
@@ public."user"
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
- updated_at timestamp without time zone DEFAULT now() NOT NULL
+ updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.account
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.session
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.verification
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
- updated_at timestamp without time zone DEFAULT now() NOT NULL
+ updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
```

</details>

<details><summary>hekireki-exposed: 4 tables written differently</summary>

```diff
@@ public."user"
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
- updated_at timestamp without time zone DEFAULT now() NOT NULL
+ updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.account
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.session
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
@@ public.verification
- created_at timestamp without time zone DEFAULT now() NOT NULL
+ created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
- updated_at timestamp without time zone DEFAULT now() NOT NULL
+ updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
```

</details>

Written by `node pull/pull.mjs`; do not edit.
