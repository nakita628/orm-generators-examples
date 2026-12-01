# pages-cms

The schema of Pages CMS, an open-source CMS for static sites on GitHub: Better Auth users, sessions, accounts and verifications, GitHub installation tokens, collaborators and invites, repository configs, the file and permission caches, and action runs.

- Source: [pages-cms/pages-cms `src/server/db/schema.ts`](https://github.com/pages-cms/pages-cms/blob/e23a34b0c0cde801a1b36b0dbca1c9f530943420/src/server/db/schema.ts) (MIT)
- Dialect: SQLite
- Covers: 18 tables declared as unexported `const`s and exported together at the end (`export { userTable, ... }`), integer keys with `autoIncrement`, `timestamp_ms` and `json` columns, composite indexes and `uniqueIndex`, and both the legacy object-style extra config and the array form

## Changes from upstream

- `schema.ts` is copied as it is, from `src/server/db/schema.ts` (it moved out of `db/schema.ts`, and the dialect is SQLite).
- `#/shared/account-preferences` resolves through tsconfig `paths` to a stand-in that holds `AccountPreferences`.
- `drizzle.config.ts` drops `strict` and `verbose`, which drizzle-kit 1.0 no longer accepts, and the env loading and database URL.

## Generate

```bash
bazel run //apps/drizzler/examples/pages-cms:docs.write
```

The output is written to [`docs/`](docs/):

- [`README.md`](docs/README.md): table docs with the SQL
- [`er.svg`](docs/er.svg), [`er.png`](docs/er.png), [`er-dark.png`](docs/er-dark.png) and `tables/*.svg`: ER diagrams
- [`schema.dbml`](docs/schema.dbml): DBML
- [`er.md`](docs/er.md): Mermaid `erDiagram`

## Known issues

None.
