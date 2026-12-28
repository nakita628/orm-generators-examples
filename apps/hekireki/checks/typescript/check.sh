#!/usr/bin/env bash
# tsc --strict on the drizzle schema and the kysely DB interface hekireki wrote, against the real
# drizzle-orm and kysely of pnpm-lock.yaml (in runfiles, linked by rules_js).
source "$(dirname "$0")/../common.sh"
require node

cp -RL "$generated/drizzle" "$work/drizzle"
cp -RL "$generated/kysely" "$work/kysely"
# rules_js links a package's npm dependencies under that package (apps/hekireki/node_modules) in
# runfiles; a root node_modules, when there is one, comes first.
modules="$PWD/node_modules"
[[ -e "$modules/typescript" ]] || modules="$PWD/apps/hekireki/node_modules"
ln -s "$modules" "$work/node_modules"
cd "$work"

step "tsc --noEmit"
node node_modules/typescript/bin/tsc -p tsconfig.json
