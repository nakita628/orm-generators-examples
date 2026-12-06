# skateshop

The schema of Skateshop, sadmann7's open-source multi-store commerce app built with Next.js, where every store has its own Stripe account through Stripe Connect and users sign in with Clerk: users, stores and their shipping rates, products with their translations, variants and images, and orders with their items, all in a `skateshop` PostgreSQL schema. Skateshop is being rebuilt upstream; this is the rebuilt schema (the previous app is tagged `v1`).

- Source: [sadmann7/skateshop `packages/db/src/schema`](https://github.com/sadmann7/skateshop/tree/fa4a5a60fd1ca300a5c541e3203e21ed2add1aff/packages/db/src/schema) (MIT)
- Dialect: PostgreSQL
- Covers: a `pgSchema` whose `.table()` and `.enum()` build every table and enum, a directory of one file per table behind an `index.ts` (imports spelled with `.ts` extensions), a shared `id()` helper (`uuid().primaryKey().defaultRandom()`) and a `timestamps` object spread into tables (`$onUpdate`), unnamed columns (`text()`), `check` constraints built from `sql`, composite primary and foreign keys with `onDelete`, a partial unique index, `text().array()`, `jsonb().$type<...>()`, and v1 `relations`

## Changes from upstream

- `relations` is imported from `drizzle-orm/_relations` instead of `drizzle-orm`, because drizzle-orm 1.0 moved the v1 relational API there.
- `drizzle.config.ts` drops the `.env.local` loading, the database URL and `casing: "snake_case"`, which drizzle-kit 1.0 no longer accepts. The columns are unnamed, so the docs show the TypeScript keys (`storeId`) as the SQL names where upstream's drizzle-kit 0.31 writes `store_id`.

## Generate

```bash
bazel run //apps/drizzler/examples/skateshop:docs.write
```

The output is written to [`docs/`](docs/):

- [`README.md`](docs/README.md): table docs with the SQL
- [`er.svg`](docs/er.svg), [`er.png`](docs/er.png), [`er-dark.png`](docs/er-dark.png) and `tables/*.svg`: ER diagrams
- [`schema.dbml`](docs/schema.dbml): DBML
- [`er.md`](docs/er.md): Mermaid `erDiagram`

## Known issues

None.
