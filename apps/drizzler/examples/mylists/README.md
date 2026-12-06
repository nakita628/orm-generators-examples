# mylists

The schema of MyLists, a self-hosted app to organize series, anime, movies, games, books and manga: Better Auth users and OAuth, per-media tables (the media, user lists, genres, people, tags), achievements, notifications, collections, imports, admin tasks, feature votes and more.

- Source: [vincedelmas/MyLists `src/lib/server/database`](https://github.com/vincedelmas/MyLists/tree/f43703411cc751046cb464861dcc1469801b7670/src/lib/server/database) (`schema/` and `custom-types.ts`), with [`src/lib/utils/enums.ts`](https://github.com/vincedelmas/MyLists/blob/f43703411cc751046cb464861dcc1469801b7670/src/lib/utils/enums.ts) and [`constants.ts`](https://github.com/vincedelmas/MyLists/blob/f43703411cc751046cb464861dcc1469801b7670/src/lib/utils/constants.ts) (GPL-3.0)
- Dialect: SQLite
- Covers: 83 tables across 22 files, media tables built from shared helpers (`...commonMediaListCols(books.id, MediaType.BOOKS)`) whose foreign keys point at a parameter, indexes and `check` constraints returned by a function in the third argument, `customType` columns built by functions that take arguments (`imageUrl(name, coverType)`), `as const` enum objects and a tsconfig `paths` alias (`@/*`)

## Changes from upstream

- `enums.ts` and `constants.ts` are copied as they are. The type files the schema imports from (`src/lib/types/*.types.ts`, `src/lib/schemas/dynamic-lists.schema.ts`) are stand-ins with loose types, and `src/lib/server/core/images/image-url.ts` is a stand-in for the two helpers the custom types call when reading and writing.
- `tsconfig.json` turns off `verbatimModuleSyntax`, because upstream imports types such as `SQLiteColumn` without `type`.
- `drizzle.config.ts` drops `breakpoints`, `verbose` and the database URL.
- `sqlite.ts`, the bun client, is left out, like `db.ts` and `async-storage.ts`.

## Generate

```bash
bazel run //apps/drizzler/examples/mylists:docs.write
```

The output is written to [`docs/`](docs/):

- [`README.md`](docs/README.md): table docs with the SQL
- [`er.svg`](docs/er.svg), [`er.png`](docs/er.png), [`er-dark.png`](docs/er-dark.png) and `tables/*.svg`: ER diagrams
- [`schema.dbml`](docs/schema.dbml): DBML
- [`er.md`](docs/er.md): Mermaid `erDiagram`

## Known issues

None.
