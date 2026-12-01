# Schema docs

![ER diagram](er.svg)

<details>
<summary>The whole schema as SQL</summary>

```sql
CREATE TABLE `account` (
	`id` text PRIMARY KEY,
	`account_id` text NOT NULL,
	`provider_id` text NOT NULL,
	`user_id` text NOT NULL,
	`access_token` text,
	`refresh_token` text,
	`id_token` text,
	`access_token_expires_at` integer,
	`refresh_token_expires_at` integer,
	`scope` text,
	`password` text,
	`created_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	`updated_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	CONSTRAINT `fk_account_user_id_user_id_fk` FOREIGN KEY (`user_id`) REFERENCES `user`(`id`) ON DELETE CASCADE
);

CREATE TABLE `action_run` (
	`id` integer PRIMARY KEY AUTOINCREMENT,
	`repository_id` integer NOT NULL,
	`owner` text NOT NULL,
	`repo` text NOT NULL,
	`ref` text NOT NULL,
	`workflow_ref` text NOT NULL,
	`sha` text NOT NULL,
	`action_name` text NOT NULL,
	`context_type` text NOT NULL,
	`context_name` text,
	`context_path` text,
	`workflow` text NOT NULL,
	`workflow_run_id` integer,
	`status` text NOT NULL,
	`conclusion` text,
	`html_url` text,
	`triggered_by` text NOT NULL,
	`failure` text,
	`payload` text NOT NULL,
	`created_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	`checked_at` integer,
	`updated_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	`completed_at` integer,
	CONSTRAINT `fk_action_run_repository_id_repository_id_fk` FOREIGN KEY (`repository_id`) REFERENCES `repository`(`id`) ON DELETE CASCADE
);

CREATE TABLE `activity` (
	`id` text PRIMARY KEY,
	`repository_id` integer NOT NULL,
	`source` text NOT NULL,
	`owner` text NOT NULL,
	`repo` text NOT NULL,
	`branch` text NOT NULL,
	`kind` text NOT NULL,
	`area` text NOT NULL,
	`resource` text DEFAULT '' NOT NULL,
	`path` text DEFAULT '' NOT NULL,
	`previous_path` text,
	`actor` text,
	`actor_image` text,
	`actor_id` text,
	`title` text,
	`commit_sha` text,
	`origin` text NOT NULL,
	`occurred_at` integer NOT NULL,
	CONSTRAINT `fk_activity_repository_id_repository_id_fk` FOREIGN KEY (`repository_id`) REFERENCES `repository`(`id`) ON DELETE CASCADE
);

CREATE TABLE `auth_email_rate` (
	`key` text PRIMARY KEY,
	`count` integer NOT NULL,
	`started_at` integer NOT NULL
);

CREATE TABLE `cache_file_meta` (
	`id` integer PRIMARY KEY AUTOINCREMENT,
	`repository_id` integer NOT NULL,
	`source` text DEFAULT 'github.com' NOT NULL,
	`owner` text NOT NULL,
	`repo` text NOT NULL,
	`branch` text NOT NULL,
	`path` text DEFAULT '' NOT NULL,
	`context` text DEFAULT 'branch' NOT NULL,
	`commit_sha` text,
	`commit_timestamp` integer,
	`refreshed_at` integer,
	`status` text DEFAULT 'ok' NOT NULL,
	`error` text,
	`publication_token` text,
	`updated_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	`last_checked_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	CONSTRAINT `fk_cache_file_meta_repository_id_repository_id_fk` FOREIGN KEY (`repository_id`) REFERENCES `repository`(`id`) ON DELETE CASCADE
);

CREATE TABLE `cache_file` (
	`id` integer PRIMARY KEY AUTOINCREMENT,
	`repository_id` integer NOT NULL,
	`source` text DEFAULT 'github.com' NOT NULL,
	`context` text DEFAULT 'collection' NOT NULL,
	`owner` text NOT NULL,
	`repo` text NOT NULL,
	`branch` text NOT NULL,
	`parent_path` text NOT NULL,
	`name` text NOT NULL,
	`path` text NOT NULL,
	`type` text NOT NULL,
	`content` text,
	`sha` text,
	`size` integer,
	`commit_sha` text,
	`commit_timestamp` integer,
	`updated_at` integer NOT NULL,
	CONSTRAINT `fk_cache_file_repository_id_repository_id_fk` FOREIGN KEY (`repository_id`) REFERENCES `repository`(`id`) ON DELETE CASCADE
);

CREATE TABLE `collaborator_invite` (
	`id` integer PRIMARY KEY AUTOINCREMENT,
	`repo_id` integer NOT NULL,
	`token` text NOT NULL,
	`email` text NOT NULL,
	`owner` text NOT NULL,
	`repo` text NOT NULL,
	`expires_at` integer NOT NULL,
	`created_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	`updated_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL
);

CREATE TABLE `collaborator` (
	`id` integer PRIMARY KEY AUTOINCREMENT,
	`type` text NOT NULL,
	`installation_id` integer NOT NULL,
	`owner_id` integer NOT NULL,
	`repo_id` integer NOT NULL,
	`owner` text NOT NULL,
	`repo` text NOT NULL,
	`email` text NOT NULL,
	`name` text,
	`user_id` text,
	`invited_by` text,
	`pending` integer DEFAULT false NOT NULL,
	`created_at` integer,
	CONSTRAINT `fk_collaborator_user_id_user_id_fk` FOREIGN KEY (`user_id`) REFERENCES `user`(`id`),
	CONSTRAINT `fk_collaborator_invited_by_user_id_fk` FOREIGN KEY (`invited_by`) REFERENCES `user`(`id`)
);

CREATE TABLE `config` (
	`id` integer PRIMARY KEY AUTOINCREMENT,
	`repository_id` integer NOT NULL,
	`source` text DEFAULT 'github.com' NOT NULL,
	`owner` text NOT NULL,
	`repo` text NOT NULL,
	`branch` text NOT NULL,
	`sha` text NOT NULL,
	`version` text NOT NULL,
	`object` text NOT NULL,
	`last_checked_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	CONSTRAINT `fk_config_repository_id_repository_id_fk` FOREIGN KEY (`repository_id`) REFERENCES `repository`(`id`) ON DELETE CASCADE
);

CREATE TABLE `deployment_settings` (
	`id` integer PRIMARY KEY,
	`default_language` text NOT NULL
);

CREATE TABLE `github_installation_token` (
	`id` integer PRIMARY KEY AUTOINCREMENT,
	`ciphertext` text NOT NULL,
	`iv` text NOT NULL,
	`installation_id` integer NOT NULL,
	`expires_at` integer NOT NULL
);

CREATE TABLE `rate_limit` (
	`id` text PRIMARY KEY,
	`key` text NOT NULL UNIQUE,
	`count` integer NOT NULL,
	`last_request` integer NOT NULL
);

CREATE TABLE `repository_address` (
	`source` text NOT NULL,
	`owner` text NOT NULL,
	`repo` text NOT NULL,
	`repository_id` integer NOT NULL,
	CONSTRAINT `fk_repository_address_repository_id_repository_id_fk` FOREIGN KEY (`repository_id`) REFERENCES `repository`(`id`) ON DELETE CASCADE
);

CREATE TABLE `repository` (
	`id` integer PRIMARY KEY AUTOINCREMENT,
	`source` text NOT NULL,
	`external_id` text,
	`owner_id` text,
	`owner` text NOT NULL,
	`repo` text NOT NULL,
	`last_opened_at` integer NOT NULL
);

CREATE TABLE `session` (
	`id` text PRIMARY KEY,
	`expires_at` integer NOT NULL,
	`token` text NOT NULL UNIQUE,
	`created_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	`updated_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	`ip_address` text,
	`user_agent` text,
	`user_id` text NOT NULL,
	CONSTRAINT `fk_session_user_id_user_id_fk` FOREIGN KEY (`user_id`) REFERENCES `user`(`id`) ON DELETE CASCADE
);

CREATE TABLE `sign_in_allowlist` (
	`id` text PRIMARY KEY,
	`type` text NOT NULL,
	`value` text NOT NULL,
	`created_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL
);

CREATE TABLE `user` (
	`id` text PRIMARY KEY,
	`name` text NOT NULL,
	`image` text,
	`github_username` text,
	`onboarding_completed_at` integer,
	`preferences` text DEFAULT '{}' NOT NULL,
	`email` text NOT NULL UNIQUE,
	`email_verified` integer DEFAULT false NOT NULL,
	`created_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	`updated_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL
);

CREATE TABLE `verification` (
	`id` text PRIMARY KEY,
	`identifier` text NOT NULL,
	`value` text NOT NULL,
	`expires_at` integer NOT NULL,
	`created_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	`updated_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL
);

CREATE INDEX `idx_account_userId` ON `account` (`user_id`);

CREATE INDEX `idx_account_providerId` ON `account` (`provider_id`);

CREATE UNIQUE INDEX `account_providerId_accountId_uidx` ON `account` (`provider_id`,`account_id`);

CREATE INDEX `idx_action_run_owner_repo_createdAt` ON `action_run` (`repository_id`,`created_at`);

CREATE INDEX `idx_action_run_scope_time_ci` ON `action_run` (`repository_id`,`ref`,`created_at`,`id`);

CREATE INDEX `idx_action_run_owner_repo_actionName` ON `action_run` (`repository_id`,`action_name`);

CREATE INDEX `idx_action_run_owner_repo_status` ON `action_run` (`repository_id`,`status`);

CREATE INDEX `idx_action_run_context` ON `action_run` (`repository_id`,`context_type`,`context_name`,`context_path`);

CREATE UNIQUE INDEX `idx_action_run_workflowRunId` ON `action_run` (`workflow_run_id`);

CREATE INDEX `idx_activity_scope_time` ON `activity` (`repository_id`,`branch`,`occurred_at`,`id`);

CREATE INDEX `auth_email_rate_started_at_idx` ON `auth_email_rate` (`started_at`);

CREATE UNIQUE INDEX `idx_cache_file_meta_source_owner_repo_branch_path_context` ON `cache_file_meta` (`repository_id`,`branch`,`path`,`context`);

CREATE INDEX `idx_cache_file_source_owner_repo_branch_parentPath` ON `cache_file` (`repository_id`,`branch`,`parent_path`);

CREATE UNIQUE INDEX `idx_cache_file_source_owner_repo_branch_path_context` ON `cache_file` (`repository_id`,`branch`,`path`,`context`);

CREATE UNIQUE INDEX `uq_collaborator_invite_token` ON `collaborator_invite` (`token`);

CREATE INDEX `idx_collaborator_invite_owner_repo_email` ON `collaborator_invite` (`owner`,`repo`,`email`);

CREATE UNIQUE INDEX `uq_collaborator_invite_owner_repo_email_ci` ON `collaborator_invite` (`repo_id`,lower("email"));

CREATE INDEX `idx_collaborator_owner_repo_email` ON `collaborator` (`owner`,`repo`,`email`);

CREATE INDEX `idx_collaborator_userId` ON `collaborator` (`user_id`);

CREATE UNIQUE INDEX `uq_collaborator_owner_repo_email_ci` ON `collaborator` (`repo_id`,lower("email"));

CREATE UNIQUE INDEX `idx_config_source_owner_repo_branch` ON `config` (`repository_id`,`branch`);

CREATE UNIQUE INDEX `uq_github_installation_token_installationId` ON `github_installation_token` (`installation_id`);

CREATE UNIQUE INDEX `uq_repository_address` ON `repository_address` (`source`,`owner`,`repo`);

CREATE INDEX `idx_repository_address_id` ON `repository_address` (`repository_id`);

CREATE UNIQUE INDEX `uq_repository_source_external_id` ON `repository` (`source`,`external_id`);

CREATE INDEX `idx_repository_owner` ON `repository` (`source`,`owner`);

CREATE INDEX `idx_session_userId` ON `session` (`user_id`);

CREATE UNIQUE INDEX `sign_in_allowlist_type_value_idx` ON `sign_in_allowlist` (`type`,`value`);

CREATE INDEX `idx_verification_identifier` ON `verification` (`identifier`);
```

</details>

## Contents

| Table                                                               | Name in the database        | Description |
| ------------------------------------------------------------------- | --------------------------- | ----------- |
| [userTable](#table-userTable)                                       | `user`                      |             |
| [sessionTable](#table-sessionTable)                                 | `session`                   |             |
| [accountTable](#table-accountTable)                                 | `account`                   |             |
| [verificationTable](#table-verificationTable)                       | `verification`              |             |
| [githubInstallationTokenTable](#table-githubInstallationTokenTable) | `github_installation_token` |             |
| [collaboratorTable](#table-collaboratorTable)                       | `collaborator`              |             |
| [collaboratorInviteTable](#table-collaboratorInviteTable)           | `collaborator_invite`       |             |
| [configTable](#table-configTable)                                   | `config`                    |             |
| [repositoryTable](#table-repositoryTable)                           | `repository`                |             |
| [repositoryAddressTable](#table-repositoryAddressTable)             | `repository_address`        |             |
| [cacheFileTable](#table-cacheFileTable)                             | `cache_file`                |             |
| [cacheFileMetaTable](#table-cacheFileMetaTable)                     | `cache_file_meta`           |             |
| [activityTable](#table-activityTable)                               | `activity`                  |             |
| [actionRunTable](#table-actionRunTable)                             | `action_run`                |             |
| [rateLimitTable](#table-rateLimitTable)                             | `rate_limit`                |             |
| [deploymentSettingsTable](#table-deploymentSettingsTable)           | `deployment_settings`       |             |
| [signInAllowlistTable](#table-signInAllowlistTable)                 | `sign_in_allowlist`         |             |
| [authEmailRateTable](#table-authEmailRateTable)                     | `auth_email_rate`           |             |

## Tables

<a id="table-userTable"></a>

### userTable

Table `user`.

![userTable and the tables it relates to](tables/userTable.svg)

| Column                                              | Type      | Constraints     | Default                 | Description |
| --------------------------------------------------- | --------- | --------------- | ----------------------- | ----------- |
| `id`                                                | `text`    | PK NOT NULL     |                         |             |
| `name`                                              | `text`    | NOT NULL        |                         |             |
| `image`                                             | `text`    | NULL            |                         |             |
| `githubUsername` (`github_username`)                | `text`    | NULL            |                         |             |
| `onboardingCompletedAt` (`onboarding_completed_at`) | `integer` | NULL            |                         |             |
| `preferences`                                       | `text`    | NOT NULL        | ``.default(sql`'{}'`)`` |             |
| `email`                                             | `text`    | UNIQUE NOT NULL |                         |             |
| `emailVerified` (`email_verified`)                  | `integer` | NOT NULL        | `.default(false)`       |             |
| `createdAt` (`created_at`)                          | `integer` | NOT NULL        | `.defaultNow()`         |             |
| `updatedAt` (`updated_at`)                          | `integer` | NOT NULL        | `.defaultNow()`         |             |

#### Definition

```sql
CREATE TABLE `user` (
	`id` text PRIMARY KEY,
	`name` text NOT NULL,
	`image` text,
	`github_username` text,
	`onboarding_completed_at` integer,
	`preferences` text DEFAULT '{}' NOT NULL,
	`email` text NOT NULL UNIQUE,
	`email_verified` integer DEFAULT false NOT NULL,
	`created_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	`updated_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL
);
```

#### Referenced by

- `id` → [sessionTable.userId](#table-sessionTable) (one to many, on delete cascade)
- `id` → [accountTable.userId](#table-accountTable) (one to many, on delete cascade)
- `id` → [collaboratorTable.userId](#table-collaboratorTable) (one to many)
- `id` → [collaboratorTable.invitedBy](#table-collaboratorTable) (one to many)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of userTable.

```ts
db.select().from(userTable);
```

```sql
select "id", "name", "image", "github_username", "onboarding_completed_at", "preferences", "email", "email_verified", "created_at", "updated_at"
from "user"
```

**Count**: How many rows userTable has.

```ts
db.select({ count: count() }).from(userTable);
```

```sql
select count(*)
from "user"
```

**Find many**: The rows of userTable, through the relational query API.

```ts
db.query.userTable.findMany();
```

```sql
select "d0"."id" as "id", "d0"."name" as "name", "d0"."image" as "image", "d0"."github_username" as "githubUsername", "d0"."onboarding_completed_at" as "onboardingCompletedAt", "d0"."preferences" as "preferences", "d0"."email" as "email", "d0"."email_verified" as "emailVerified", "d0"."created_at" as "createdAt", "d0"."updated_at" as "updatedAt"
from "user" as "d0"
```

**Find by primary key**: One row of userTable, through the relational query API.

```ts
db.query.userTable.findFirst({ where: { id: "id" } });
```

```sql
select "d0"."id" as "id", "d0"."name" as "name", "d0"."image" as "image", "d0"."github_username" as "githubUsername", "d0"."onboarding_completed_at" as "onboardingCompletedAt", "d0"."preferences" as "preferences", "d0"."email" as "email", "d0"."email_verified" as "emailVerified", "d0"."created_at" as "createdAt", "d0"."updated_at" as "updatedAt"
from "user" as "d0"
where "d0"."id" = ?
limit ?
-- params: ["id",1]
```

**Insert**: Adds a row to userTable, giving the columns that have no default.

```ts
db.insert(userTable).values({ id: "id", name: "name", email: "email" });
```

```sql
insert into "user" ("id", "name", "image", "github_username", "onboarding_completed_at", "preferences", "email", "email_verified", "created_at", "updated_at")
values (?, ?, null, null, null, '{}', ?, ?, (cast((julianday('now') - 2440587.5)*86400000 as integer)), (cast((julianday('now') - 2440587.5)*86400000 as integer)))
-- params: ["id","name","email",0]
```

**Update**: Changes a row of userTable, found by its primary key.

```ts
db.update(userTable).set({ name: "name" }).where(eq(userTable.id, "id"));
```

```sql
update "user"
set "name" = ?
where "user"."id" = ?
-- params: ["name","id"]
```

**Delete**: Deletes a row of userTable, found by its primary key.

```ts
db.delete(userTable).where(eq(userTable.id, "id"));
```

```sql
delete from "user"
where "user"."id" = ?
-- params: ["id"]
```

</details>

<a id="table-sessionTable"></a>

### sessionTable

Table `session`.

![sessionTable and the tables it relates to](tables/sessionTable.svg)

| Column                     | Type      | Constraints                                 | Default         | Description |
| -------------------------- | --------- | ------------------------------------------- | --------------- | ----------- |
| `id`                       | `text`    | PK NOT NULL                                 |                 |             |
| `expiresAt` (`expires_at`) | `integer` | NOT NULL                                    |                 |             |
| `token`                    | `text`    | UNIQUE NOT NULL                             |                 |             |
| `createdAt` (`created_at`) | `integer` | NOT NULL                                    | `.defaultNow()` |             |
| `updatedAt` (`updated_at`) | `integer` | NOT NULL                                    | `.defaultNow()` |             |
| `ipAddress` (`ip_address`) | `text`    | NULL                                        |                 |             |
| `userAgent` (`user_agent`) | `text`    | NULL                                        |                 |             |
| `userId` (`user_id`)       | `text`    | NOT NULL → [userTable.id](#table-userTable) |                 |             |

#### Definition

```sql
CREATE TABLE `session` (
	`id` text PRIMARY KEY,
	`expires_at` integer NOT NULL,
	`token` text NOT NULL UNIQUE,
	`created_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	`updated_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	`ip_address` text,
	`user_agent` text,
	`user_id` text NOT NULL,
	CONSTRAINT `fk_session_user_id_user_id_fk` FOREIGN KEY (`user_id`) REFERENCES `user`(`id`) ON DELETE CASCADE
);

CREATE INDEX `idx_session_userId` ON `session` (`user_id`);
```

#### Indexes

- INDEX `userId`

#### References

- `userId` → [userTable.id](#table-userTable) (many to one, on delete cascade)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of sessionTable.

```ts
db.select().from(sessionTable);
```

```sql
select "id", "expires_at", "token", "created_at", "updated_at", "ip_address", "user_agent", "user_id"
from "session"
```

**Count**: How many rows sessionTable has.

```ts
db.select({ count: count() }).from(sessionTable);
```

```sql
select count(*)
from "session"
```

**Find many**: The rows of sessionTable, through the relational query API.

```ts
db.query.sessionTable.findMany();
```

```sql
select "d0"."id" as "id", "d0"."expires_at" as "expiresAt", "d0"."token" as "token", "d0"."created_at" as "createdAt", "d0"."updated_at" as "updatedAt", "d0"."ip_address" as "ipAddress", "d0"."user_agent" as "userAgent", "d0"."user_id" as "userId"
from "session" as "d0"
```

**Find by primary key**: One row of sessionTable, through the relational query API.

```ts
db.query.sessionTable.findFirst({ where: { id: "id" } });
```

```sql
select "d0"."id" as "id", "d0"."expires_at" as "expiresAt", "d0"."token" as "token", "d0"."created_at" as "createdAt", "d0"."updated_at" as "updatedAt", "d0"."ip_address" as "ipAddress", "d0"."user_agent" as "userAgent", "d0"."user_id" as "userId"
from "session" as "d0"
where "d0"."id" = ?
limit ?
-- params: ["id",1]
```

**Insert**: Adds a row to sessionTable, giving the columns that have no default.

```ts
db.insert(sessionTable).values({ id: "id", expiresAt: 1, token: "token", userId: "userId" });
```

```sql
insert into "session" ("id", "expires_at", "token", "created_at", "updated_at", "ip_address", "user_agent", "user_id")
values (?, ?, ?, (cast((julianday('now') - 2440587.5)*86400000 as integer)), (cast((julianday('now') - 2440587.5)*86400000 as integer)), null, null, ?)
-- params: ["id",1,"token","userId"]
```

**Update**: Changes a row of sessionTable, found by its primary key.

```ts
db.update(sessionTable).set({ expiresAt: 1 }).where(eq(sessionTable.id, "id"));
```

```sql
update "session"
set "expires_at" = ?
where "session"."id" = ?
-- params: [1,"id"]
```

**Delete**: Deletes a row of sessionTable, found by its primary key.

```ts
db.delete(sessionTable).where(eq(sessionTable.id, "id"));
```

```sql
delete from "session"
where "session"."id" = ?
-- params: ["id"]
```

</details>

<a id="table-accountTable"></a>

### accountTable

Table `account`.

![accountTable and the tables it relates to](tables/accountTable.svg)

| Column                                               | Type      | Constraints                                 | Default         | Description |
| ---------------------------------------------------- | --------- | ------------------------------------------- | --------------- | ----------- |
| `id`                                                 | `text`    | PK NOT NULL                                 |                 |             |
| `accountId` (`account_id`)                           | `text`    | NOT NULL                                    |                 |             |
| `providerId` (`provider_id`)                         | `text`    | NOT NULL                                    |                 |             |
| `userId` (`user_id`)                                 | `text`    | NOT NULL → [userTable.id](#table-userTable) |                 |             |
| `accessToken` (`access_token`)                       | `text`    | NULL                                        |                 |             |
| `refreshToken` (`refresh_token`)                     | `text`    | NULL                                        |                 |             |
| `idToken` (`id_token`)                               | `text`    | NULL                                        |                 |             |
| `accessTokenExpiresAt` (`access_token_expires_at`)   | `integer` | NULL                                        |                 |             |
| `refreshTokenExpiresAt` (`refresh_token_expires_at`) | `integer` | NULL                                        |                 |             |
| `scope`                                              | `text`    | NULL                                        |                 |             |
| `password`                                           | `text`    | NULL                                        |                 |             |
| `createdAt` (`created_at`)                           | `integer` | NOT NULL                                    | `.defaultNow()` |             |
| `updatedAt` (`updated_at`)                           | `integer` | NOT NULL                                    | `.defaultNow()` |             |

#### Definition

```sql
CREATE TABLE `account` (
	`id` text PRIMARY KEY,
	`account_id` text NOT NULL,
	`provider_id` text NOT NULL,
	`user_id` text NOT NULL,
	`access_token` text,
	`refresh_token` text,
	`id_token` text,
	`access_token_expires_at` integer,
	`refresh_token_expires_at` integer,
	`scope` text,
	`password` text,
	`created_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	`updated_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	CONSTRAINT `fk_account_user_id_user_id_fk` FOREIGN KEY (`user_id`) REFERENCES `user`(`id`) ON DELETE CASCADE
);

CREATE INDEX `idx_account_userId` ON `account` (`user_id`);

CREATE INDEX `idx_account_providerId` ON `account` (`provider_id`);

CREATE UNIQUE INDEX `account_providerId_accountId_uidx` ON `account` (`provider_id`,`account_id`);
```

#### Indexes

- INDEX `userId`
- INDEX `providerId`
- UNIQUE `providerId`, `accountId`

#### References

- `userId` → [userTable.id](#table-userTable) (many to one, on delete cascade)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of accountTable.

```ts
db.select().from(accountTable);
```

```sql
select "id", "account_id", "provider_id", "user_id", "access_token", "refresh_token", "id_token", "access_token_expires_at", "refresh_token_expires_at", "scope", "password", "created_at", "updated_at"
from "account"
```

**Count**: How many rows accountTable has.

```ts
db.select({ count: count() }).from(accountTable);
```

```sql
select count(*)
from "account"
```

**Find many**: The rows of accountTable, through the relational query API.

```ts
db.query.accountTable.findMany();
```

```sql
select "d0"."id" as "id", "d0"."account_id" as "accountId", "d0"."provider_id" as "providerId", "d0"."user_id" as "userId", "d0"."access_token" as "accessToken", "d0"."refresh_token" as "refreshToken", "d0"."id_token" as "idToken", "d0"."access_token_expires_at" as "accessTokenExpiresAt", "d0"."refresh_token_expires_at" as "refreshTokenExpiresAt", "d0"."scope" as "scope", "d0"."password" as "password", "d0"."created_at" as "createdAt", "d0"."updated_at" as "updatedAt"
from "account" as "d0"
```

**Find by primary key**: One row of accountTable, through the relational query API.

```ts
db.query.accountTable.findFirst({ where: { id: "id" } });
```

```sql
select "d0"."id" as "id", "d0"."account_id" as "accountId", "d0"."provider_id" as "providerId", "d0"."user_id" as "userId", "d0"."access_token" as "accessToken", "d0"."refresh_token" as "refreshToken", "d0"."id_token" as "idToken", "d0"."access_token_expires_at" as "accessTokenExpiresAt", "d0"."refresh_token_expires_at" as "refreshTokenExpiresAt", "d0"."scope" as "scope", "d0"."password" as "password", "d0"."created_at" as "createdAt", "d0"."updated_at" as "updatedAt"
from "account" as "d0"
where "d0"."id" = ?
limit ?
-- params: ["id",1]
```

**Insert**: Adds a row to accountTable, giving the columns that have no default.

```ts
db.insert(accountTable).values({
  id: "id",
  accountId: "accountId",
  providerId: "providerId",
  userId: "userId",
});
```

```sql
insert into "account" ("id", "account_id", "provider_id", "user_id", "access_token", "refresh_token", "id_token", "access_token_expires_at", "refresh_token_expires_at", "scope", "password", "created_at", "updated_at")
values (?, ?, ?, ?, null, null, null, null, null, null, null, (cast((julianday('now') - 2440587.5)*86400000 as integer)), (cast((julianday('now') - 2440587.5)*86400000 as integer)))
-- params: ["id","accountId","providerId","userId"]
```

**Update**: Changes a row of accountTable, found by its primary key.

```ts
db.update(accountTable).set({ accountId: "accountId" }).where(eq(accountTable.id, "id"));
```

```sql
update "account"
set "account_id" = ?
where "account"."id" = ?
-- params: ["accountId","id"]
```

**Delete**: Deletes a row of accountTable, found by its primary key.

```ts
db.delete(accountTable).where(eq(accountTable.id, "id"));
```

```sql
delete from "account"
where "account"."id" = ?
-- params: ["id"]
```

</details>

<a id="table-verificationTable"></a>

### verificationTable

Table `verification`.

![verificationTable](tables/verificationTable.svg)

| Column                     | Type      | Constraints | Default         | Description |
| -------------------------- | --------- | ----------- | --------------- | ----------- |
| `id`                       | `text`    | PK NOT NULL |                 |             |
| `identifier`               | `text`    | NOT NULL    |                 |             |
| `value`                    | `text`    | NOT NULL    |                 |             |
| `expiresAt` (`expires_at`) | `integer` | NOT NULL    |                 |             |
| `createdAt` (`created_at`) | `integer` | NOT NULL    | `.defaultNow()` |             |
| `updatedAt` (`updated_at`) | `integer` | NOT NULL    | `.defaultNow()` |             |

#### Definition

```sql
CREATE TABLE `verification` (
	`id` text PRIMARY KEY,
	`identifier` text NOT NULL,
	`value` text NOT NULL,
	`expires_at` integer NOT NULL,
	`created_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	`updated_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL
);

CREATE INDEX `idx_verification_identifier` ON `verification` (`identifier`);
```

#### Indexes

- INDEX `identifier`

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of verificationTable.

```ts
db.select().from(verificationTable);
```

```sql
select "id", "identifier", "value", "expires_at", "created_at", "updated_at"
from "verification"
```

**Count**: How many rows verificationTable has.

```ts
db.select({ count: count() }).from(verificationTable);
```

```sql
select count(*)
from "verification"
```

**Find many**: The rows of verificationTable, through the relational query API.

```ts
db.query.verificationTable.findMany();
```

```sql
select "d0"."id" as "id", "d0"."identifier" as "identifier", "d0"."value" as "value", "d0"."expires_at" as "expiresAt", "d0"."created_at" as "createdAt", "d0"."updated_at" as "updatedAt"
from "verification" as "d0"
```

**Find by primary key**: One row of verificationTable, through the relational query API.

```ts
db.query.verificationTable.findFirst({ where: { id: "id" } });
```

```sql
select "d0"."id" as "id", "d0"."identifier" as "identifier", "d0"."value" as "value", "d0"."expires_at" as "expiresAt", "d0"."created_at" as "createdAt", "d0"."updated_at" as "updatedAt"
from "verification" as "d0"
where "d0"."id" = ?
limit ?
-- params: ["id",1]
```

**Insert**: Adds a row to verificationTable, giving the columns that have no default.

```ts
db.insert(verificationTable).values({
  id: "id",
  identifier: "identifier",
  value: "value",
  expiresAt: 1,
});
```

```sql
insert into "verification" ("id", "identifier", "value", "expires_at", "created_at", "updated_at")
values (?, ?, ?, ?, (cast((julianday('now') - 2440587.5)*86400000 as integer)), (cast((julianday('now') - 2440587.5)*86400000 as integer)))
-- params: ["id","identifier","value",1]
```

**Update**: Changes a row of verificationTable, found by its primary key.

```ts
db.update(verificationTable)
  .set({ identifier: "identifier" })
  .where(eq(verificationTable.id, "id"));
```

```sql
update "verification"
set "identifier" = ?
where "verification"."id" = ?
-- params: ["identifier","id"]
```

**Delete**: Deletes a row of verificationTable, found by its primary key.

```ts
db.delete(verificationTable).where(eq(verificationTable.id, "id"));
```

```sql
delete from "verification"
where "verification"."id" = ?
-- params: ["id"]
```

</details>

<a id="table-githubInstallationTokenTable"></a>

### githubInstallationTokenTable

Table `github_installation_token`.

![githubInstallationTokenTable](tables/githubInstallationTokenTable.svg)

| Column                               | Type      | Constraints | Default | Description |
| ------------------------------------ | --------- | ----------- | ------- | ----------- |
| `id`                                 | `integer` | PK NOT NULL |         |             |
| `ciphertext`                         | `text`    | NOT NULL    |         |             |
| `iv`                                 | `text`    | NOT NULL    |         |             |
| `installationId` (`installation_id`) | `integer` | NOT NULL    |         |             |
| `expiresAt` (`expires_at`)           | `integer` | NOT NULL    |         |             |

#### Definition

```sql
CREATE TABLE `github_installation_token` (
	`id` integer PRIMARY KEY AUTOINCREMENT,
	`ciphertext` text NOT NULL,
	`iv` text NOT NULL,
	`installation_id` integer NOT NULL,
	`expires_at` integer NOT NULL
);

CREATE UNIQUE INDEX `uq_github_installation_token_installationId` ON `github_installation_token` (`installation_id`);
```

#### Indexes

- UNIQUE `installationId`

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of githubInstallationTokenTable.

```ts
db.select().from(githubInstallationTokenTable);
```

```sql
select "id", "ciphertext", "iv", "installation_id", "expires_at"
from "github_installation_token"
```

**Count**: How many rows githubInstallationTokenTable has.

```ts
db.select({ count: count() }).from(githubInstallationTokenTable);
```

```sql
select count(*)
from "github_installation_token"
```

**Find many**: The rows of githubInstallationTokenTable, through the relational query API.

```ts
db.query.githubInstallationTokenTable.findMany();
```

```sql
select "d0"."id" as "id", "d0"."ciphertext" as "ciphertext", "d0"."iv" as "iv", "d0"."installation_id" as "installationId", "d0"."expires_at" as "expiresAt"
from "github_installation_token" as "d0"
```

**Find by primary key**: One row of githubInstallationTokenTable, through the relational query API.

```ts
db.query.githubInstallationTokenTable.findFirst({ where: { id: 1 } });
```

```sql
select "d0"."id" as "id", "d0"."ciphertext" as "ciphertext", "d0"."iv" as "iv", "d0"."installation_id" as "installationId", "d0"."expires_at" as "expiresAt"
from "github_installation_token" as "d0"
where "d0"."id" = ?
limit ?
-- params: [1,1]
```

**Insert**: Adds a row to githubInstallationTokenTable, giving the columns that have no default.

```ts
db.insert(githubInstallationTokenTable).values({
  id: 1,
  ciphertext: "ciphertext",
  iv: "iv",
  installationId: 1,
  expiresAt: 1,
});
```

```sql
insert into "github_installation_token" ("id", "ciphertext", "iv", "installation_id", "expires_at")
values (?, ?, ?, ?, ?)
-- params: [1,"ciphertext","iv",1,1]
```

**Update**: Changes a row of githubInstallationTokenTable, found by its primary key.

```ts
db.update(githubInstallationTokenTable)
  .set({ ciphertext: "ciphertext" })
  .where(eq(githubInstallationTokenTable.id, 1));
```

```sql
update "github_installation_token"
set "ciphertext" = ?
where "github_installation_token"."id" = ?
-- params: ["ciphertext",1]
```

**Delete**: Deletes a row of githubInstallationTokenTable, found by its primary key.

```ts
db.delete(githubInstallationTokenTable).where(eq(githubInstallationTokenTable.id, 1));
```

```sql
delete from "github_installation_token"
where "github_installation_token"."id" = ?
-- params: [1]
```

</details>

<a id="table-collaboratorTable"></a>

### collaboratorTable

Table `collaborator`.

![collaboratorTable and the tables it relates to](tables/collaboratorTable.svg)

| Column                               | Type      | Constraints                             | Default           | Description |
| ------------------------------------ | --------- | --------------------------------------- | ----------------- | ----------- |
| `id`                                 | `integer` | PK NOT NULL                             |                   |             |
| `type`                               | `text`    | NOT NULL                                |                   |             |
| `installationId` (`installation_id`) | `integer` | NOT NULL                                |                   |             |
| `ownerId` (`owner_id`)               | `integer` | NOT NULL                                |                   |             |
| `repoId` (`repo_id`)                 | `integer` | NOT NULL                                |                   |             |
| `owner`                              | `text`    | NOT NULL                                |                   |             |
| `repo`                               | `text`    | NOT NULL                                |                   |             |
| `email`                              | `text`    | NOT NULL                                |                   |             |
| `name`                               | `text`    | NULL                                    |                   |             |
| `userId` (`user_id`)                 | `text`    | NULL → [userTable.id](#table-userTable) |                   |             |
| `invitedBy` (`invited_by`)           | `text`    | NULL → [userTable.id](#table-userTable) |                   |             |
| `pending`                            | `integer` | NOT NULL                                | `.default(false)` |             |
| `createdAt` (`created_at`)           | `integer` | NULL                                    |                   |             |

#### Definition

```sql
CREATE TABLE `collaborator` (
	`id` integer PRIMARY KEY AUTOINCREMENT,
	`type` text NOT NULL,
	`installation_id` integer NOT NULL,
	`owner_id` integer NOT NULL,
	`repo_id` integer NOT NULL,
	`owner` text NOT NULL,
	`repo` text NOT NULL,
	`email` text NOT NULL,
	`name` text,
	`user_id` text,
	`invited_by` text,
	`pending` integer DEFAULT false NOT NULL,
	`created_at` integer,
	CONSTRAINT `fk_collaborator_user_id_user_id_fk` FOREIGN KEY (`user_id`) REFERENCES `user`(`id`),
	CONSTRAINT `fk_collaborator_invited_by_user_id_fk` FOREIGN KEY (`invited_by`) REFERENCES `user`(`id`)
);

CREATE INDEX `idx_collaborator_owner_repo_email` ON `collaborator` (`owner`,`repo`,`email`);

CREATE INDEX `idx_collaborator_userId` ON `collaborator` (`user_id`);

CREATE UNIQUE INDEX `uq_collaborator_owner_repo_email_ci` ON `collaborator` (`repo_id`,lower("email"));
```

#### Indexes

- INDEX `owner`, `repo`, `email`
- INDEX `userId`
- UNIQUE `repoId`, `email`

#### References

- `userId` → [userTable.id](#table-userTable) (many to one)
- `invitedBy` → [userTable.id](#table-userTable) (many to one)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of collaboratorTable.

```ts
db.select().from(collaboratorTable);
```

```sql
select "id", "type", "installation_id", "owner_id", "repo_id", "owner", "repo", "email", "name", "user_id", "invited_by", "pending", "created_at"
from "collaborator"
```

**Count**: How many rows collaboratorTable has.

```ts
db.select({ count: count() }).from(collaboratorTable);
```

```sql
select count(*)
from "collaborator"
```

**Find many**: The rows of collaboratorTable, through the relational query API.

```ts
db.query.collaboratorTable.findMany();
```

```sql
select "d0"."id" as "id", "d0"."type" as "type", "d0"."installation_id" as "installationId", "d0"."owner_id" as "ownerId", "d0"."repo_id" as "repoId", "d0"."owner" as "owner", "d0"."repo" as "repo", "d0"."email" as "email", "d0"."name" as "name", "d0"."user_id" as "userId", "d0"."invited_by" as "invitedBy", "d0"."pending" as "pending", "d0"."created_at" as "createdAt"
from "collaborator" as "d0"
```

**Find by primary key**: One row of collaboratorTable, through the relational query API.

```ts
db.query.collaboratorTable.findFirst({ where: { id: 1 } });
```

```sql
select "d0"."id" as "id", "d0"."type" as "type", "d0"."installation_id" as "installationId", "d0"."owner_id" as "ownerId", "d0"."repo_id" as "repoId", "d0"."owner" as "owner", "d0"."repo" as "repo", "d0"."email" as "email", "d0"."name" as "name", "d0"."user_id" as "userId", "d0"."invited_by" as "invitedBy", "d0"."pending" as "pending", "d0"."created_at" as "createdAt"
from "collaborator" as "d0"
where "d0"."id" = ?
limit ?
-- params: [1,1]
```

**Insert**: Adds a row to collaboratorTable, giving the columns that have no default.

```ts
db.insert(collaboratorTable).values({
  id: 1,
  type: "type",
  installationId: 1,
  ownerId: 1,
  repoId: 1,
  owner: "owner",
  repo: "repo",
  email: "email",
});
```

```sql
insert into "collaborator" ("id", "type", "installation_id", "owner_id", "repo_id", "owner", "repo", "email", "name", "user_id", "invited_by", "pending", "created_at")
values (?, ?, ?, ?, ?, ?, ?, ?, null, null, null, ?, null)
-- params: [1,"type",1,1,1,"owner","repo","email",0]
```

**Update**: Changes a row of collaboratorTable, found by its primary key.

```ts
db.update(collaboratorTable).set({ type: "type" }).where(eq(collaboratorTable.id, 1));
```

```sql
update "collaborator"
set "type" = ?
where "collaborator"."id" = ?
-- params: ["type",1]
```

**Delete**: Deletes a row of collaboratorTable, found by its primary key.

```ts
db.delete(collaboratorTable).where(eq(collaboratorTable.id, 1));
```

```sql
delete from "collaborator"
where "collaborator"."id" = ?
-- params: [1]
```

</details>

<a id="table-collaboratorInviteTable"></a>

### collaboratorInviteTable

Table `collaborator_invite`.

![collaboratorInviteTable](tables/collaboratorInviteTable.svg)

| Column                     | Type      | Constraints | Default         | Description |
| -------------------------- | --------- | ----------- | --------------- | ----------- |
| `id`                       | `integer` | PK NOT NULL |                 |             |
| `repoId` (`repo_id`)       | `integer` | NOT NULL    |                 |             |
| `token`                    | `text`    | NOT NULL    |                 |             |
| `email`                    | `text`    | NOT NULL    |                 |             |
| `owner`                    | `text`    | NOT NULL    |                 |             |
| `repo`                     | `text`    | NOT NULL    |                 |             |
| `expiresAt` (`expires_at`) | `integer` | NOT NULL    |                 |             |
| `createdAt` (`created_at`) | `integer` | NOT NULL    | `.defaultNow()` |             |
| `updatedAt` (`updated_at`) | `integer` | NOT NULL    | `.defaultNow()` |             |

#### Definition

```sql
CREATE TABLE `collaborator_invite` (
	`id` integer PRIMARY KEY AUTOINCREMENT,
	`repo_id` integer NOT NULL,
	`token` text NOT NULL,
	`email` text NOT NULL,
	`owner` text NOT NULL,
	`repo` text NOT NULL,
	`expires_at` integer NOT NULL,
	`created_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	`updated_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL
);

CREATE UNIQUE INDEX `uq_collaborator_invite_token` ON `collaborator_invite` (`token`);

CREATE INDEX `idx_collaborator_invite_owner_repo_email` ON `collaborator_invite` (`owner`,`repo`,`email`);

CREATE UNIQUE INDEX `uq_collaborator_invite_owner_repo_email_ci` ON `collaborator_invite` (`repo_id`,lower("email"));
```

#### Indexes

- UNIQUE `token`
- INDEX `owner`, `repo`, `email`
- UNIQUE `repoId`, `email`

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of collaboratorInviteTable.

```ts
db.select().from(collaboratorInviteTable);
```

```sql
select "id", "repo_id", "token", "email", "owner", "repo", "expires_at", "created_at", "updated_at"
from "collaborator_invite"
```

**Count**: How many rows collaboratorInviteTable has.

```ts
db.select({ count: count() }).from(collaboratorInviteTable);
```

```sql
select count(*)
from "collaborator_invite"
```

**Find many**: The rows of collaboratorInviteTable, through the relational query API.

```ts
db.query.collaboratorInviteTable.findMany();
```

```sql
select "d0"."id" as "id", "d0"."repo_id" as "repoId", "d0"."token" as "token", "d0"."email" as "email", "d0"."owner" as "owner", "d0"."repo" as "repo", "d0"."expires_at" as "expiresAt", "d0"."created_at" as "createdAt", "d0"."updated_at" as "updatedAt"
from "collaborator_invite" as "d0"
```

**Find by primary key**: One row of collaboratorInviteTable, through the relational query API.

```ts
db.query.collaboratorInviteTable.findFirst({ where: { id: 1 } });
```

```sql
select "d0"."id" as "id", "d0"."repo_id" as "repoId", "d0"."token" as "token", "d0"."email" as "email", "d0"."owner" as "owner", "d0"."repo" as "repo", "d0"."expires_at" as "expiresAt", "d0"."created_at" as "createdAt", "d0"."updated_at" as "updatedAt"
from "collaborator_invite" as "d0"
where "d0"."id" = ?
limit ?
-- params: [1,1]
```

**Insert**: Adds a row to collaboratorInviteTable, giving the columns that have no default.

```ts
db.insert(collaboratorInviteTable).values({
  id: 1,
  repoId: 1,
  token: "token",
  email: "email",
  owner: "owner",
  repo: "repo",
  expiresAt: 1,
});
```

```sql
insert into "collaborator_invite" ("id", "repo_id", "token", "email", "owner", "repo", "expires_at", "created_at", "updated_at")
values (?, ?, ?, ?, ?, ?, ?, (cast((julianday('now') - 2440587.5)*86400000 as integer)), (cast((julianday('now') - 2440587.5)*86400000 as integer)))
-- params: [1,1,"token","email","owner","repo",1]
```

**Update**: Changes a row of collaboratorInviteTable, found by its primary key.

```ts
db.update(collaboratorInviteTable).set({ repoId: 1 }).where(eq(collaboratorInviteTable.id, 1));
```

```sql
update "collaborator_invite"
set "repo_id" = ?
where "collaborator_invite"."id" = ?
-- params: [1,1]
```

**Delete**: Deletes a row of collaboratorInviteTable, found by its primary key.

```ts
db.delete(collaboratorInviteTable).where(eq(collaboratorInviteTable.id, 1));
```

```sql
delete from "collaborator_invite"
where "collaborator_invite"."id" = ?
-- params: [1]
```

</details>

<a id="table-configTable"></a>

### configTable

Table `config`.

![configTable and the tables it relates to](tables/configTable.svg)

| Column                              | Type      | Constraints                                             | Default                  | Description |
| ----------------------------------- | --------- | ------------------------------------------------------- | ------------------------ | ----------- |
| `id`                                | `integer` | PK NOT NULL                                             |                          |             |
| `repositoryId` (`repository_id`)    | `integer` | NOT NULL → [repositoryTable.id](#table-repositoryTable) |                          |             |
| `source`                            | `text`    | NOT NULL                                                | `.default('github.com')` |             |
| `owner`                             | `text`    | NOT NULL                                                |                          |             |
| `repo`                              | `text`    | NOT NULL                                                |                          |             |
| `branch`                            | `text`    | NOT NULL                                                |                          |             |
| `sha`                               | `text`    | NOT NULL                                                |                          |             |
| `version`                           | `text`    | NOT NULL                                                |                          |             |
| `object`                            | `text`    | NOT NULL                                                |                          |             |
| `lastCheckedAt` (`last_checked_at`) | `integer` | NOT NULL                                                | `.defaultNow()`          |             |

#### Definition

```sql
CREATE TABLE `config` (
	`id` integer PRIMARY KEY AUTOINCREMENT,
	`repository_id` integer NOT NULL,
	`source` text DEFAULT 'github.com' NOT NULL,
	`owner` text NOT NULL,
	`repo` text NOT NULL,
	`branch` text NOT NULL,
	`sha` text NOT NULL,
	`version` text NOT NULL,
	`object` text NOT NULL,
	`last_checked_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	CONSTRAINT `fk_config_repository_id_repository_id_fk` FOREIGN KEY (`repository_id`) REFERENCES `repository`(`id`) ON DELETE CASCADE
);

CREATE UNIQUE INDEX `idx_config_source_owner_repo_branch` ON `config` (`repository_id`,`branch`);
```

#### Indexes

- UNIQUE `repositoryId`, `branch`

#### References

- `repositoryId` → [repositoryTable.id](#table-repositoryTable) (many to one, on delete cascade)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of configTable.

```ts
db.select().from(configTable);
```

```sql
select "id", "repository_id", "source", "owner", "repo", "branch", "sha", "version", "object", "last_checked_at"
from "config"
```

**Count**: How many rows configTable has.

```ts
db.select({ count: count() }).from(configTable);
```

```sql
select count(*)
from "config"
```

**Find many**: The rows of configTable, through the relational query API.

```ts
db.query.configTable.findMany();
```

```sql
select "d0"."id" as "id", "d0"."repository_id" as "repositoryId", "d0"."source" as "source", "d0"."owner" as "owner", "d0"."repo" as "repo", "d0"."branch" as "branch", "d0"."sha" as "sha", "d0"."version" as "version", "d0"."object" as "object", "d0"."last_checked_at" as "lastCheckedAt"
from "config" as "d0"
```

**Find by primary key**: One row of configTable, through the relational query API.

```ts
db.query.configTable.findFirst({ where: { id: 1 } });
```

```sql
select "d0"."id" as "id", "d0"."repository_id" as "repositoryId", "d0"."source" as "source", "d0"."owner" as "owner", "d0"."repo" as "repo", "d0"."branch" as "branch", "d0"."sha" as "sha", "d0"."version" as "version", "d0"."object" as "object", "d0"."last_checked_at" as "lastCheckedAt"
from "config" as "d0"
where "d0"."id" = ?
limit ?
-- params: [1,1]
```

**Insert**: Adds a row to configTable, giving the columns that have no default.

```ts
db.insert(configTable).values({
  id: 1,
  repositoryId: 1,
  owner: "owner",
  repo: "repo",
  branch: "branch",
  sha: "sha",
  version: "version",
  object: "object",
});
```

```sql
insert into "config" ("id", "repository_id", "source", "owner", "repo", "branch", "sha", "version", "object", "last_checked_at")
values (?, ?, ?, ?, ?, ?, ?, ?, ?, (cast((julianday('now') - 2440587.5)*86400000 as integer)))
-- params: [1,1,"github.com","owner","repo","branch","sha","version","object"]
```

**Update**: Changes a row of configTable, found by its primary key.

```ts
db.update(configTable).set({ repositoryId: 1 }).where(eq(configTable.id, 1));
```

```sql
update "config"
set "repository_id" = ?
where "config"."id" = ?
-- params: [1,1]
```

**Delete**: Deletes a row of configTable, found by its primary key.

```ts
db.delete(configTable).where(eq(configTable.id, 1));
```

```sql
delete from "config"
where "config"."id" = ?
-- params: [1]
```

</details>

<a id="table-repositoryTable"></a>

### repositoryTable

Table `repository`.

![repositoryTable and the tables it relates to](tables/repositoryTable.svg)

| Column                            | Type      | Constraints | Default | Description |
| --------------------------------- | --------- | ----------- | ------- | ----------- |
| `id`                              | `integer` | PK NOT NULL |         |             |
| `source`                          | `text`    | NOT NULL    |         |             |
| `externalId` (`external_id`)      | `text`    | NULL        |         |             |
| `ownerId` (`owner_id`)            | `text`    | NULL        |         |             |
| `owner`                           | `text`    | NOT NULL    |         |             |
| `repo`                            | `text`    | NOT NULL    |         |             |
| `lastOpenedAt` (`last_opened_at`) | `integer` | NOT NULL    |         |             |

#### Definition

```sql
CREATE TABLE `repository` (
	`id` integer PRIMARY KEY AUTOINCREMENT,
	`source` text NOT NULL,
	`external_id` text,
	`owner_id` text,
	`owner` text NOT NULL,
	`repo` text NOT NULL,
	`last_opened_at` integer NOT NULL
);

CREATE UNIQUE INDEX `uq_repository_source_external_id` ON `repository` (`source`,`external_id`);

CREATE INDEX `idx_repository_owner` ON `repository` (`source`,`owner`);
```

#### Indexes

- UNIQUE `source`, `externalId`
- INDEX `source`, `owner`

#### Referenced by

- `id` → [configTable.repositoryId](#table-configTable) (one to many, on delete cascade)
- `id` → [repositoryAddressTable.repositoryId](#table-repositoryAddressTable) (one to many, on delete cascade)
- `id` → [cacheFileTable.repositoryId](#table-cacheFileTable) (one to many, on delete cascade)
- `id` → [cacheFileMetaTable.repositoryId](#table-cacheFileMetaTable) (one to many, on delete cascade)
- `id` → [activityTable.repositoryId](#table-activityTable) (one to many, on delete cascade)
- `id` → [actionRunTable.repositoryId](#table-actionRunTable) (one to many, on delete cascade)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of repositoryTable.

```ts
db.select().from(repositoryTable);
```

```sql
select "id", "source", "external_id", "owner_id", "owner", "repo", "last_opened_at"
from "repository"
```

**Count**: How many rows repositoryTable has.

```ts
db.select({ count: count() }).from(repositoryTable);
```

```sql
select count(*)
from "repository"
```

**Find many**: The rows of repositoryTable, through the relational query API.

```ts
db.query.repositoryTable.findMany();
```

```sql
select "d0"."id" as "id", "d0"."source" as "source", "d0"."external_id" as "externalId", "d0"."owner_id" as "ownerId", "d0"."owner" as "owner", "d0"."repo" as "repo", "d0"."last_opened_at" as "lastOpenedAt"
from "repository" as "d0"
```

**Find by primary key**: One row of repositoryTable, through the relational query API.

```ts
db.query.repositoryTable.findFirst({ where: { id: 1 } });
```

```sql
select "d0"."id" as "id", "d0"."source" as "source", "d0"."external_id" as "externalId", "d0"."owner_id" as "ownerId", "d0"."owner" as "owner", "d0"."repo" as "repo", "d0"."last_opened_at" as "lastOpenedAt"
from "repository" as "d0"
where "d0"."id" = ?
limit ?
-- params: [1,1]
```

**Insert**: Adds a row to repositoryTable, giving the columns that have no default.

```ts
db.insert(repositoryTable).values({
  id: 1,
  source: "source",
  owner: "owner",
  repo: "repo",
  lastOpenedAt: 1,
});
```

```sql
insert into "repository" ("id", "source", "external_id", "owner_id", "owner", "repo", "last_opened_at")
values (?, ?, null, null, ?, ?, ?)
-- params: [1,"source","owner","repo",1]
```

**Update**: Changes a row of repositoryTable, found by its primary key.

```ts
db.update(repositoryTable).set({ source: "source" }).where(eq(repositoryTable.id, 1));
```

```sql
update "repository"
set "source" = ?
where "repository"."id" = ?
-- params: ["source",1]
```

**Delete**: Deletes a row of repositoryTable, found by its primary key.

```ts
db.delete(repositoryTable).where(eq(repositoryTable.id, 1));
```

```sql
delete from "repository"
where "repository"."id" = ?
-- params: [1]
```

</details>

<a id="table-repositoryAddressTable"></a>

### repositoryAddressTable

Table `repository_address`.

![repositoryAddressTable and the tables it relates to](tables/repositoryAddressTable.svg)

| Column                           | Type      | Constraints                                             | Default | Description |
| -------------------------------- | --------- | ------------------------------------------------------- | ------- | ----------- |
| `source`                         | `text`    | NOT NULL                                                |         |             |
| `owner`                          | `text`    | NOT NULL                                                |         |             |
| `repo`                           | `text`    | NOT NULL                                                |         |             |
| `repositoryId` (`repository_id`) | `integer` | NOT NULL → [repositoryTable.id](#table-repositoryTable) |         |             |

#### Definition

```sql
CREATE TABLE `repository_address` (
	`source` text NOT NULL,
	`owner` text NOT NULL,
	`repo` text NOT NULL,
	`repository_id` integer NOT NULL,
	CONSTRAINT `fk_repository_address_repository_id_repository_id_fk` FOREIGN KEY (`repository_id`) REFERENCES `repository`(`id`) ON DELETE CASCADE
);

CREATE UNIQUE INDEX `uq_repository_address` ON `repository_address` (`source`,`owner`,`repo`);

CREATE INDEX `idx_repository_address_id` ON `repository_address` (`repository_id`);
```

#### Indexes

- UNIQUE `source`, `owner`, `repo`
- INDEX `repositoryId`

#### References

- `repositoryId` → [repositoryTable.id](#table-repositoryTable) (many to one, on delete cascade)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of repositoryAddressTable.

```ts
db.select().from(repositoryAddressTable);
```

```sql
select "source", "owner", "repo", "repository_id"
from "repository_address"
```

**Count**: How many rows repositoryAddressTable has.

```ts
db.select({ count: count() }).from(repositoryAddressTable);
```

```sql
select count(*)
from "repository_address"
```

**Find many**: The rows of repositoryAddressTable, through the relational query API.

```ts
db.query.repositoryAddressTable.findMany();
```

```sql
select "d0"."source" as "source", "d0"."owner" as "owner", "d0"."repo" as "repo", "d0"."repository_id" as "repositoryId"
from "repository_address" as "d0"
```

**Insert**: Adds a row to repositoryAddressTable, giving the columns that have no default.

```ts
db.insert(repositoryAddressTable).values({
  source: "source",
  owner: "owner",
  repo: "repo",
  repositoryId: 1,
});
```

```sql
insert into "repository_address" ("source", "owner", "repo", "repository_id")
values (?, ?, ?, ?)
-- params: ["source","owner","repo",1]
```

</details>

<a id="table-cacheFileTable"></a>

### cacheFileTable

Table `cache_file`.

![cacheFileTable and the tables it relates to](tables/cacheFileTable.svg)

| Column                                 | Type      | Constraints                                             | Default                  | Description                                                                     |
| -------------------------------------- | --------- | ------------------------------------------------------- | ------------------------ | ------------------------------------------------------------------------------- |
| `id`                                   | `integer` | PK NOT NULL                                             |                          |                                                                                 |
| `repositoryId` (`repository_id`)       | `integer` | NOT NULL → [repositoryTable.id](#table-repositoryTable) |                          |                                                                                 |
| `source`                               | `text`    | NOT NULL                                                | `.default('github.com')` |                                                                                 |
| `context`                              | `text`    | NOT NULL                                                | `.default('collection')` |                                                                                 |
| `owner`                                | `text`    | NOT NULL                                                |                          |                                                                                 |
| `repo`                                 | `text`    | NOT NULL                                                |                          |                                                                                 |
| `branch`                               | `text`    | NOT NULL                                                |                          |                                                                                 |
| `parentPath` (`parent_path`)           | `text`    | NOT NULL                                                |                          |                                                                                 |
| `name`                                 | `text`    | NOT NULL                                                |                          |                                                                                 |
| `path`                                 | `text`    | NOT NULL                                                |                          |                                                                                 |
| `type`                                 | `text`    | NOT NULL                                                |                          |                                                                                 |
| `content`                              | `text`    | NULL                                                    |                          |                                                                                 |
| `sha`                                  | `text`    | NULL                                                    |                          |                                                                                 |
| `size`                                 | `integer` | NULL                                                    |                          |                                                                                 |
| `commitSha` (`commit_sha`)             | `text`    | NULL                                                    |                          | Known file-change commit; directory snapshot revisions live in cache_file_meta. |
| `commitTimestamp` (`commit_timestamp`) | `integer` | NULL                                                    |                          |                                                                                 |
| `updatedAt` (`updated_at`)             | `integer` | NOT NULL                                                |                          |                                                                                 |

#### Definition

```sql
CREATE TABLE `cache_file` (
	`id` integer PRIMARY KEY AUTOINCREMENT,
	`repository_id` integer NOT NULL,
	`source` text DEFAULT 'github.com' NOT NULL,
	`context` text DEFAULT 'collection' NOT NULL,
	`owner` text NOT NULL,
	`repo` text NOT NULL,
	`branch` text NOT NULL,
	`parent_path` text NOT NULL,
	`name` text NOT NULL,
	`path` text NOT NULL,
	`type` text NOT NULL,
	`content` text,
	`sha` text,
	`size` integer,
	`commit_sha` text,
	`commit_timestamp` integer,
	`updated_at` integer NOT NULL,
	CONSTRAINT `fk_cache_file_repository_id_repository_id_fk` FOREIGN KEY (`repository_id`) REFERENCES `repository`(`id`) ON DELETE CASCADE
);

CREATE INDEX `idx_cache_file_source_owner_repo_branch_parentPath` ON `cache_file` (`repository_id`,`branch`,`parent_path`);

CREATE UNIQUE INDEX `idx_cache_file_source_owner_repo_branch_path_context` ON `cache_file` (`repository_id`,`branch`,`path`,`context`);
```

#### Indexes

- INDEX `repositoryId`, `branch`, `parentPath`
- UNIQUE `repositoryId`, `branch`, `path`, `context`

#### References

- `repositoryId` → [repositoryTable.id](#table-repositoryTable) (many to one, on delete cascade)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of cacheFileTable.

```ts
db.select().from(cacheFileTable);
```

```sql
select "id", "repository_id", "source", "context", "owner", "repo", "branch", "parent_path", "name", "path", "type", "content", "sha", "size", "commit_sha", "commit_timestamp", "updated_at"
from "cache_file"
```

**Count**: How many rows cacheFileTable has.

```ts
db.select({ count: count() }).from(cacheFileTable);
```

```sql
select count(*)
from "cache_file"
```

**Find many**: The rows of cacheFileTable, through the relational query API.

```ts
db.query.cacheFileTable.findMany();
```

```sql
select "d0"."id" as "id", "d0"."repository_id" as "repositoryId", "d0"."source" as "source", "d0"."context" as "context", "d0"."owner" as "owner", "d0"."repo" as "repo", "d0"."branch" as "branch", "d0"."parent_path" as "parentPath", "d0"."name" as "name", "d0"."path" as "path", "d0"."type" as "type", "d0"."content" as "content", "d0"."sha" as "sha", "d0"."size" as "size", "d0"."commit_sha" as "commitSha", "d0"."commit_timestamp" as "commitTimestamp", "d0"."updated_at" as "updatedAt"
from "cache_file" as "d0"
```

**Find by primary key**: One row of cacheFileTable, through the relational query API.

```ts
db.query.cacheFileTable.findFirst({ where: { id: 1 } });
```

```sql
select "d0"."id" as "id", "d0"."repository_id" as "repositoryId", "d0"."source" as "source", "d0"."context" as "context", "d0"."owner" as "owner", "d0"."repo" as "repo", "d0"."branch" as "branch", "d0"."parent_path" as "parentPath", "d0"."name" as "name", "d0"."path" as "path", "d0"."type" as "type", "d0"."content" as "content", "d0"."sha" as "sha", "d0"."size" as "size", "d0"."commit_sha" as "commitSha", "d0"."commit_timestamp" as "commitTimestamp", "d0"."updated_at" as "updatedAt"
from "cache_file" as "d0"
where "d0"."id" = ?
limit ?
-- params: [1,1]
```

**Insert**: Adds a row to cacheFileTable, giving the columns that have no default.

```ts
db.insert(cacheFileTable).values({
  id: 1,
  repositoryId: 1,
  owner: "owner",
  repo: "repo",
  branch: "branch",
  parentPath: "parentPath",
  name: "name",
  path: "path",
  type: "type",
  updatedAt: 1,
});
```

```sql
insert into "cache_file" ("id", "repository_id", "source", "context", "owner", "repo", "branch", "parent_path", "name", "path", "type", "content", "sha", "size", "commit_sha", "commit_timestamp", "updated_at")
values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, null, null, null, null, null, ?)
-- params: [1,1,"github.com","collection","owner","repo","branch","parentPath","name","path","type",1]
```

**Update**: Changes a row of cacheFileTable, found by its primary key.

```ts
db.update(cacheFileTable).set({ repositoryId: 1 }).where(eq(cacheFileTable.id, 1));
```

```sql
update "cache_file"
set "repository_id" = ?
where "cache_file"."id" = ?
-- params: [1,1]
```

**Delete**: Deletes a row of cacheFileTable, found by its primary key.

```ts
db.delete(cacheFileTable).where(eq(cacheFileTable.id, 1));
```

```sql
delete from "cache_file"
where "cache_file"."id" = ?
-- params: [1]
```

</details>

<a id="table-cacheFileMetaTable"></a>

### cacheFileMetaTable

Table `cache_file_meta`.

![cacheFileMetaTable and the tables it relates to](tables/cacheFileMetaTable.svg)

| Column                                   | Type      | Constraints                                             | Default                  | Description |
| ---------------------------------------- | --------- | ------------------------------------------------------- | ------------------------ | ----------- |
| `id`                                     | `integer` | PK NOT NULL                                             |                          |             |
| `repositoryId` (`repository_id`)         | `integer` | NOT NULL → [repositoryTable.id](#table-repositoryTable) |                          |             |
| `source`                                 | `text`    | NOT NULL                                                | `.default('github.com')` |             |
| `owner`                                  | `text`    | NOT NULL                                                |                          |             |
| `repo`                                   | `text`    | NOT NULL                                                |                          |             |
| `branch`                                 | `text`    | NOT NULL                                                |                          |             |
| `path`                                   | `text`    | NOT NULL                                                | `.default('')`           |             |
| `context`                                | `text`    | NOT NULL                                                | `.default('branch')`     |             |
| `commitSha` (`commit_sha`)               | `text`    | NULL                                                    |                          |             |
| `commitTimestamp` (`commit_timestamp`)   | `integer` | NULL                                                    |                          |             |
| `refreshedAt` (`refreshed_at`)           | `integer` | NULL                                                    |                          |             |
| `status`                                 | `text`    | NOT NULL                                                | `.default('ok')`         |             |
| `error`                                  | `text`    | NULL                                                    |                          |             |
| `publicationToken` (`publication_token`) | `text`    | NULL                                                    |                          |             |
| `updatedAt` (`updated_at`)               | `integer` | NOT NULL                                                | `.defaultNow()`          |             |
| `lastCheckedAt` (`last_checked_at`)      | `integer` | NOT NULL                                                | `.defaultNow()`          |             |

#### Definition

```sql
CREATE TABLE `cache_file_meta` (
	`id` integer PRIMARY KEY AUTOINCREMENT,
	`repository_id` integer NOT NULL,
	`source` text DEFAULT 'github.com' NOT NULL,
	`owner` text NOT NULL,
	`repo` text NOT NULL,
	`branch` text NOT NULL,
	`path` text DEFAULT '' NOT NULL,
	`context` text DEFAULT 'branch' NOT NULL,
	`commit_sha` text,
	`commit_timestamp` integer,
	`refreshed_at` integer,
	`status` text DEFAULT 'ok' NOT NULL,
	`error` text,
	`publication_token` text,
	`updated_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	`last_checked_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	CONSTRAINT `fk_cache_file_meta_repository_id_repository_id_fk` FOREIGN KEY (`repository_id`) REFERENCES `repository`(`id`) ON DELETE CASCADE
);

CREATE UNIQUE INDEX `idx_cache_file_meta_source_owner_repo_branch_path_context` ON `cache_file_meta` (`repository_id`,`branch`,`path`,`context`);
```

#### Indexes

- UNIQUE `repositoryId`, `branch`, `path`, `context`

#### References

- `repositoryId` → [repositoryTable.id](#table-repositoryTable) (many to one, on delete cascade)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of cacheFileMetaTable.

```ts
db.select().from(cacheFileMetaTable);
```

```sql
select "id", "repository_id", "source", "owner", "repo", "branch", "path", "context", "commit_sha", "commit_timestamp", "refreshed_at", "status", "error", "publication_token", "updated_at", "last_checked_at"
from "cache_file_meta"
```

**Count**: How many rows cacheFileMetaTable has.

```ts
db.select({ count: count() }).from(cacheFileMetaTable);
```

```sql
select count(*)
from "cache_file_meta"
```

**Find many**: The rows of cacheFileMetaTable, through the relational query API.

```ts
db.query.cacheFileMetaTable.findMany();
```

```sql
select "d0"."id" as "id", "d0"."repository_id" as "repositoryId", "d0"."source" as "source", "d0"."owner" as "owner", "d0"."repo" as "repo", "d0"."branch" as "branch", "d0"."path" as "path", "d0"."context" as "context", "d0"."commit_sha" as "commitSha", "d0"."commit_timestamp" as "commitTimestamp", "d0"."refreshed_at" as "refreshedAt", "d0"."status" as "status", "d0"."error" as "error", "d0"."publication_token" as "publicationToken", "d0"."updated_at" as "updatedAt", "d0"."last_checked_at" as "lastCheckedAt"
from "cache_file_meta" as "d0"
```

**Find by primary key**: One row of cacheFileMetaTable, through the relational query API.

```ts
db.query.cacheFileMetaTable.findFirst({ where: { id: 1 } });
```

```sql
select "d0"."id" as "id", "d0"."repository_id" as "repositoryId", "d0"."source" as "source", "d0"."owner" as "owner", "d0"."repo" as "repo", "d0"."branch" as "branch", "d0"."path" as "path", "d0"."context" as "context", "d0"."commit_sha" as "commitSha", "d0"."commit_timestamp" as "commitTimestamp", "d0"."refreshed_at" as "refreshedAt", "d0"."status" as "status", "d0"."error" as "error", "d0"."publication_token" as "publicationToken", "d0"."updated_at" as "updatedAt", "d0"."last_checked_at" as "lastCheckedAt"
from "cache_file_meta" as "d0"
where "d0"."id" = ?
limit ?
-- params: [1,1]
```

**Insert**: Adds a row to cacheFileMetaTable, giving the columns that have no default.

```ts
db.insert(cacheFileMetaTable).values({
  id: 1,
  repositoryId: 1,
  owner: "owner",
  repo: "repo",
  branch: "branch",
});
```

```sql
insert into "cache_file_meta" ("id", "repository_id", "source", "owner", "repo", "branch", "path", "context", "commit_sha", "commit_timestamp", "refreshed_at", "status", "error", "publication_token", "updated_at", "last_checked_at")
values (?, ?, ?, ?, ?, ?, ?, ?, null, null, null, ?, null, null, (cast((julianday('now') - 2440587.5)*86400000 as integer)), (cast((julianday('now') - 2440587.5)*86400000 as integer)))
-- params: [1,1,"github.com","owner","repo","branch","","branch","ok"]
```

**Update**: Changes a row of cacheFileMetaTable, found by its primary key.

```ts
db.update(cacheFileMetaTable).set({ repositoryId: 1 }).where(eq(cacheFileMetaTable.id, 1));
```

```sql
update "cache_file_meta"
set "repository_id" = ?
where "cache_file_meta"."id" = ?
-- params: [1,1]
```

**Delete**: Deletes a row of cacheFileMetaTable, found by its primary key.

```ts
db.delete(cacheFileMetaTable).where(eq(cacheFileMetaTable.id, 1));
```

```sql
delete from "cache_file_meta"
where "cache_file_meta"."id" = ?
-- params: [1]
```

</details>

<a id="table-activityTable"></a>

### activityTable

Table `activity`.

![activityTable and the tables it relates to](tables/activityTable.svg)

| Column                           | Type      | Constraints                                             | Default        | Description                                                                                 |
| -------------------------------- | --------- | ------------------------------------------------------- | -------------- | ------------------------------------------------------------------------------------------- |
| `id`                             | `text`    | PK NOT NULL                                             |                |                                                                                             |
| `repositoryId` (`repository_id`) | `integer` | NOT NULL → [repositoryTable.id](#table-repositoryTable) |                |                                                                                             |
| `source`                         | `text`    | NOT NULL                                                |                |                                                                                             |
| `owner`                          | `text`    | NOT NULL                                                |                |                                                                                             |
| `repo`                           | `text`    | NOT NULL                                                |                |                                                                                             |
| `branch`                         | `text`    | NOT NULL                                                |                | Empty branch is repository-wide activity, retained once rather than copied to every branch. |
| `kind`                           | `text`    | NOT NULL                                                |                |                                                                                             |
| `area`                           | `text`    | NOT NULL                                                |                |                                                                                             |
| `resource`                       | `text`    | NOT NULL                                                | `.default('')` |                                                                                             |
| `path`                           | `text`    | NOT NULL                                                | `.default('')` |                                                                                             |
| `previousPath` (`previous_path`) | `text`    | NULL                                                    |                |                                                                                             |
| `actor`                          | `text`    | NULL                                                    |                |                                                                                             |
| `actorImage` (`actor_image`)     | `text`    | NULL                                                    |                |                                                                                             |
| `actorId` (`actor_id`)           | `text`    | NULL                                                    |                |                                                                                             |
| `title`                          | `text`    | NULL                                                    |                |                                                                                             |
| `commitSha` (`commit_sha`)       | `text`    | NULL                                                    |                |                                                                                             |
| `origin`                         | `text`    | NOT NULL                                                |                |                                                                                             |
| `occurredAt` (`occurred_at`)     | `integer` | NOT NULL                                                |                |                                                                                             |

#### Definition

```sql
CREATE TABLE `activity` (
	`id` text PRIMARY KEY,
	`repository_id` integer NOT NULL,
	`source` text NOT NULL,
	`owner` text NOT NULL,
	`repo` text NOT NULL,
	`branch` text NOT NULL,
	`kind` text NOT NULL,
	`area` text NOT NULL,
	`resource` text DEFAULT '' NOT NULL,
	`path` text DEFAULT '' NOT NULL,
	`previous_path` text,
	`actor` text,
	`actor_image` text,
	`actor_id` text,
	`title` text,
	`commit_sha` text,
	`origin` text NOT NULL,
	`occurred_at` integer NOT NULL,
	CONSTRAINT `fk_activity_repository_id_repository_id_fk` FOREIGN KEY (`repository_id`) REFERENCES `repository`(`id`) ON DELETE CASCADE
);

CREATE INDEX `idx_activity_scope_time` ON `activity` (`repository_id`,`branch`,`occurred_at`,`id`);
```

#### Indexes

- INDEX `repositoryId`, `branch`, `occurredAt`, `id`

#### References

- `repositoryId` → [repositoryTable.id](#table-repositoryTable) (many to one, on delete cascade)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of activityTable.

```ts
db.select().from(activityTable);
```

```sql
select "id", "repository_id", "source", "owner", "repo", "branch", "kind", "area", "resource", "path", "previous_path", "actor", "actor_image", "actor_id", "title", "commit_sha", "origin", "occurred_at"
from "activity"
```

**Count**: How many rows activityTable has.

```ts
db.select({ count: count() }).from(activityTable);
```

```sql
select count(*)
from "activity"
```

**Find many**: The rows of activityTable, through the relational query API.

```ts
db.query.activityTable.findMany();
```

```sql
select "d0"."id" as "id", "d0"."repository_id" as "repositoryId", "d0"."source" as "source", "d0"."owner" as "owner", "d0"."repo" as "repo", "d0"."branch" as "branch", "d0"."kind" as "kind", "d0"."area" as "area", "d0"."resource" as "resource", "d0"."path" as "path", "d0"."previous_path" as "previousPath", "d0"."actor" as "actor", "d0"."actor_image" as "actorImage", "d0"."actor_id" as "actorId", "d0"."title" as "title", "d0"."commit_sha" as "commitSha", "d0"."origin" as "origin", "d0"."occurred_at" as "occurredAt"
from "activity" as "d0"
```

**Find by primary key**: One row of activityTable, through the relational query API.

```ts
db.query.activityTable.findFirst({ where: { id: "id" } });
```

```sql
select "d0"."id" as "id", "d0"."repository_id" as "repositoryId", "d0"."source" as "source", "d0"."owner" as "owner", "d0"."repo" as "repo", "d0"."branch" as "branch", "d0"."kind" as "kind", "d0"."area" as "area", "d0"."resource" as "resource", "d0"."path" as "path", "d0"."previous_path" as "previousPath", "d0"."actor" as "actor", "d0"."actor_image" as "actorImage", "d0"."actor_id" as "actorId", "d0"."title" as "title", "d0"."commit_sha" as "commitSha", "d0"."origin" as "origin", "d0"."occurred_at" as "occurredAt"
from "activity" as "d0"
where "d0"."id" = ?
limit ?
-- params: ["id",1]
```

**Insert**: Adds a row to activityTable, giving the columns that have no default.

```ts
db.insert(activityTable).values({
  id: "id",
  repositoryId: 1,
  source: "source",
  owner: "owner",
  repo: "repo",
  branch: "branch",
  kind: "kind",
  area: "area",
  origin: "origin",
  occurredAt: 1,
});
```

```sql
insert into "activity" ("id", "repository_id", "source", "owner", "repo", "branch", "kind", "area", "resource", "path", "previous_path", "actor", "actor_image", "actor_id", "title", "commit_sha", "origin", "occurred_at")
values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, null, null, null, null, null, null, ?, ?)
-- params: ["id",1,"source","owner","repo","branch","kind","area","","","origin",1]
```

**Update**: Changes a row of activityTable, found by its primary key.

```ts
db.update(activityTable).set({ repositoryId: 1 }).where(eq(activityTable.id, "id"));
```

```sql
update "activity"
set "repository_id" = ?
where "activity"."id" = ?
-- params: [1,"id"]
```

**Delete**: Deletes a row of activityTable, found by its primary key.

```ts
db.delete(activityTable).where(eq(activityTable.id, "id"));
```

```sql
delete from "activity"
where "activity"."id" = ?
-- params: ["id"]
```

</details>

<a id="table-actionRunTable"></a>

### actionRunTable

Table `action_run`.

![actionRunTable and the tables it relates to](tables/actionRunTable.svg)

| Column                              | Type      | Constraints                                             | Default         | Description |
| ----------------------------------- | --------- | ------------------------------------------------------- | --------------- | ----------- |
| `id`                                | `integer` | PK NOT NULL                                             |                 |             |
| `repositoryId` (`repository_id`)    | `integer` | NOT NULL → [repositoryTable.id](#table-repositoryTable) |                 |             |
| `owner`                             | `text`    | NOT NULL                                                |                 |             |
| `repo`                              | `text`    | NOT NULL                                                |                 |             |
| `ref`                               | `text`    | NOT NULL                                                |                 |             |
| `workflowRef` (`workflow_ref`)      | `text`    | NOT NULL                                                |                 |             |
| `sha`                               | `text`    | NOT NULL                                                |                 |             |
| `actionName` (`action_name`)        | `text`    | NOT NULL                                                |                 |             |
| `contextType` (`context_type`)      | `text`    | NOT NULL                                                |                 |             |
| `contextName` (`context_name`)      | `text`    | NULL                                                    |                 |             |
| `contextPath` (`context_path`)      | `text`    | NULL                                                    |                 |             |
| `workflow`                          | `text`    | NOT NULL                                                |                 |             |
| `workflowRunId` (`workflow_run_id`) | `integer` | NULL                                                    |                 |             |
| `status`                            | `text`    | NOT NULL                                                |                 |             |
| `conclusion`                        | `text`    | NULL                                                    |                 |             |
| `htmlUrl` (`html_url`)              | `text`    | NULL                                                    |                 |             |
| `triggeredBy` (`triggered_by`)      | `text`    | NOT NULL                                                |                 |             |
| `failure`                           | `text`    | NULL                                                    |                 |             |
| `payload`                           | `text`    | NOT NULL                                                |                 |             |
| `createdAt` (`created_at`)          | `integer` | NOT NULL                                                | `.defaultNow()` |             |
| `checkedAt` (`checked_at`)          | `integer` | NULL                                                    |                 |             |
| `updatedAt` (`updated_at`)          | `integer` | NOT NULL                                                | `.defaultNow()` |             |
| `completedAt` (`completed_at`)      | `integer` | NULL                                                    |                 |             |

#### Definition

```sql
CREATE TABLE `action_run` (
	`id` integer PRIMARY KEY AUTOINCREMENT,
	`repository_id` integer NOT NULL,
	`owner` text NOT NULL,
	`repo` text NOT NULL,
	`ref` text NOT NULL,
	`workflow_ref` text NOT NULL,
	`sha` text NOT NULL,
	`action_name` text NOT NULL,
	`context_type` text NOT NULL,
	`context_name` text,
	`context_path` text,
	`workflow` text NOT NULL,
	`workflow_run_id` integer,
	`status` text NOT NULL,
	`conclusion` text,
	`html_url` text,
	`triggered_by` text NOT NULL,
	`failure` text,
	`payload` text NOT NULL,
	`created_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	`checked_at` integer,
	`updated_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL,
	`completed_at` integer,
	CONSTRAINT `fk_action_run_repository_id_repository_id_fk` FOREIGN KEY (`repository_id`) REFERENCES `repository`(`id`) ON DELETE CASCADE
);

CREATE INDEX `idx_action_run_owner_repo_createdAt` ON `action_run` (`repository_id`,`created_at`);

CREATE INDEX `idx_action_run_scope_time_ci` ON `action_run` (`repository_id`,`ref`,`created_at`,`id`);

CREATE INDEX `idx_action_run_owner_repo_actionName` ON `action_run` (`repository_id`,`action_name`);

CREATE INDEX `idx_action_run_owner_repo_status` ON `action_run` (`repository_id`,`status`);

CREATE INDEX `idx_action_run_context` ON `action_run` (`repository_id`,`context_type`,`context_name`,`context_path`);

CREATE UNIQUE INDEX `idx_action_run_workflowRunId` ON `action_run` (`workflow_run_id`);
```

#### Indexes

- INDEX `repositoryId`, `createdAt`
- INDEX `repositoryId`, `ref`, `createdAt`, `id`
- INDEX `repositoryId`, `actionName`
- INDEX `repositoryId`, `status`
- INDEX `repositoryId`, `contextType`, `contextName`, `contextPath`
- UNIQUE `workflowRunId`

#### References

- `repositoryId` → [repositoryTable.id](#table-repositoryTable) (many to one, on delete cascade)

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of actionRunTable.

```ts
db.select().from(actionRunTable);
```

```sql
select "id", "repository_id", "owner", "repo", "ref", "workflow_ref", "sha", "action_name", "context_type", "context_name", "context_path", "workflow", "workflow_run_id", "status", "conclusion", "html_url", "triggered_by", "failure", "payload", "created_at", "checked_at", "updated_at", "completed_at"
from "action_run"
```

**Count**: How many rows actionRunTable has.

```ts
db.select({ count: count() }).from(actionRunTable);
```

```sql
select count(*)
from "action_run"
```

**Find many**: The rows of actionRunTable, through the relational query API.

```ts
db.query.actionRunTable.findMany();
```

```sql
select "d0"."id" as "id", "d0"."repository_id" as "repositoryId", "d0"."owner" as "owner", "d0"."repo" as "repo", "d0"."ref" as "ref", "d0"."workflow_ref" as "workflowRef", "d0"."sha" as "sha", "d0"."action_name" as "actionName", "d0"."context_type" as "contextType", "d0"."context_name" as "contextName", "d0"."context_path" as "contextPath", "d0"."workflow" as "workflow", "d0"."workflow_run_id" as "workflowRunId", "d0"."status" as "status", "d0"."conclusion" as "conclusion", "d0"."html_url" as "htmlUrl", "d0"."triggered_by" as "triggeredBy", "d0"."failure" as "failure", "d0"."payload" as "payload", "d0"."created_at" as "createdAt", "d0"."checked_at" as "checkedAt", "d0"."updated_at" as "updatedAt", "d0"."completed_at" as "completedAt"
from "action_run" as "d0"
```

**Find by primary key**: One row of actionRunTable, through the relational query API.

```ts
db.query.actionRunTable.findFirst({ where: { id: 1 } });
```

```sql
select "d0"."id" as "id", "d0"."repository_id" as "repositoryId", "d0"."owner" as "owner", "d0"."repo" as "repo", "d0"."ref" as "ref", "d0"."workflow_ref" as "workflowRef", "d0"."sha" as "sha", "d0"."action_name" as "actionName", "d0"."context_type" as "contextType", "d0"."context_name" as "contextName", "d0"."context_path" as "contextPath", "d0"."workflow" as "workflow", "d0"."workflow_run_id" as "workflowRunId", "d0"."status" as "status", "d0"."conclusion" as "conclusion", "d0"."html_url" as "htmlUrl", "d0"."triggered_by" as "triggeredBy", "d0"."failure" as "failure", "d0"."payload" as "payload", "d0"."created_at" as "createdAt", "d0"."checked_at" as "checkedAt", "d0"."updated_at" as "updatedAt", "d0"."completed_at" as "completedAt"
from "action_run" as "d0"
where "d0"."id" = ?
limit ?
-- params: [1,1]
```

**Insert**: Adds a row to actionRunTable, giving the columns that have no default.

```ts
db.insert(actionRunTable).values({
  id: 1,
  repositoryId: 1,
  owner: "owner",
  repo: "repo",
  ref: "ref",
  workflowRef: "workflowRef",
  sha: "sha",
  actionName: "actionName",
  contextType: "contextType",
  workflow: "workflow",
  status: "status",
  triggeredBy: "triggeredBy",
  payload: "payload",
});
```

```sql
insert into "action_run" ("id", "repository_id", "owner", "repo", "ref", "workflow_ref", "sha", "action_name", "context_type", "context_name", "context_path", "workflow", "workflow_run_id", "status", "conclusion", "html_url", "triggered_by", "failure", "payload", "created_at", "checked_at", "updated_at", "completed_at")
values (?, ?, ?, ?, ?, ?, ?, ?, ?, null, null, ?, null, ?, null, null, ?, null, ?, (cast((julianday('now') - 2440587.5)*86400000 as integer)), null, (cast((julianday('now') - 2440587.5)*86400000 as integer)), null)
-- params: [1,1,"owner","repo","ref","workflowRef","sha","actionName","contextType","workflow","status","\"triggeredBy\"","\"payload\""]
```

**Update**: Changes a row of actionRunTable, found by its primary key.

```ts
db.update(actionRunTable).set({ repositoryId: 1 }).where(eq(actionRunTable.id, 1));
```

```sql
update "action_run"
set "repository_id" = ?
where "action_run"."id" = ?
-- params: [1,1]
```

**Delete**: Deletes a row of actionRunTable, found by its primary key.

```ts
db.delete(actionRunTable).where(eq(actionRunTable.id, 1));
```

```sql
delete from "action_run"
where "action_run"."id" = ?
-- params: [1]
```

</details>

<a id="table-rateLimitTable"></a>

### rateLimitTable

Table `rate_limit`.

![rateLimitTable](tables/rateLimitTable.svg)

| Column                         | Type      | Constraints     | Default | Description |
| ------------------------------ | --------- | --------------- | ------- | ----------- |
| `id`                           | `text`    | PK NOT NULL     |         |             |
| `key`                          | `text`    | UNIQUE NOT NULL |         |             |
| `count`                        | `integer` | NOT NULL        |         |             |
| `lastRequest` (`last_request`) | `integer` | NOT NULL        |         |             |

#### Definition

```sql
CREATE TABLE `rate_limit` (
	`id` text PRIMARY KEY,
	`key` text NOT NULL UNIQUE,
	`count` integer NOT NULL,
	`last_request` integer NOT NULL
);
```

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of rateLimitTable.

```ts
db.select().from(rateLimitTable);
```

```sql
select "id", "key", "count", "last_request"
from "rate_limit"
```

**Count**: How many rows rateLimitTable has.

```ts
db.select({ count: count() }).from(rateLimitTable);
```

```sql
select count(*)
from "rate_limit"
```

**Find many**: The rows of rateLimitTable, through the relational query API.

```ts
db.query.rateLimitTable.findMany();
```

```sql
select "d0"."id" as "id", "d0"."key" as "key", "d0"."count" as "count", "d0"."last_request" as "lastRequest"
from "rate_limit" as "d0"
```

**Find by primary key**: One row of rateLimitTable, through the relational query API.

```ts
db.query.rateLimitTable.findFirst({ where: { id: "id" } });
```

```sql
select "d0"."id" as "id", "d0"."key" as "key", "d0"."count" as "count", "d0"."last_request" as "lastRequest"
from "rate_limit" as "d0"
where "d0"."id" = ?
limit ?
-- params: ["id",1]
```

**Insert**: Adds a row to rateLimitTable, giving the columns that have no default.

```ts
db.insert(rateLimitTable).values({ id: "id", key: "key", count: 1, lastRequest: 1 });
```

```sql
insert into "rate_limit" ("id", "key", "count", "last_request")
values (?, ?, ?, ?)
-- params: ["id","key",1,1]
```

**Update**: Changes a row of rateLimitTable, found by its primary key.

```ts
db.update(rateLimitTable).set({ key: "key" }).where(eq(rateLimitTable.id, "id"));
```

```sql
update "rate_limit"
set "key" = ?
where "rate_limit"."id" = ?
-- params: ["key","id"]
```

**Delete**: Deletes a row of rateLimitTable, found by its primary key.

```ts
db.delete(rateLimitTable).where(eq(rateLimitTable.id, "id"));
```

```sql
delete from "rate_limit"
where "rate_limit"."id" = ?
-- params: ["id"]
```

</details>

<a id="table-deploymentSettingsTable"></a>

### deploymentSettingsTable

Table `deployment_settings`.

![deploymentSettingsTable](tables/deploymentSettingsTable.svg)

| Column                                 | Type      | Constraints | Default | Description |
| -------------------------------------- | --------- | ----------- | ------- | ----------- |
| `id`                                   | `integer` | PK NOT NULL |         |             |
| `defaultLanguage` (`default_language`) | `text`    | NOT NULL    |         |             |

#### Definition

```sql
CREATE TABLE `deployment_settings` (
	`id` integer PRIMARY KEY,
	`default_language` text NOT NULL
);
```

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of deploymentSettingsTable.

```ts
db.select().from(deploymentSettingsTable);
```

```sql
select "id", "default_language"
from "deployment_settings"
```

**Count**: How many rows deploymentSettingsTable has.

```ts
db.select({ count: count() }).from(deploymentSettingsTable);
```

```sql
select count(*)
from "deployment_settings"
```

**Find many**: The rows of deploymentSettingsTable, through the relational query API.

```ts
db.query.deploymentSettingsTable.findMany();
```

```sql
select "d0"."id" as "id", "d0"."default_language" as "defaultLanguage"
from "deployment_settings" as "d0"
```

**Find by primary key**: One row of deploymentSettingsTable, through the relational query API.

```ts
db.query.deploymentSettingsTable.findFirst({ where: { id: 1 } });
```

```sql
select "d0"."id" as "id", "d0"."default_language" as "defaultLanguage"
from "deployment_settings" as "d0"
where "d0"."id" = ?
limit ?
-- params: [1,1]
```

**Insert**: Adds a row to deploymentSettingsTable, giving the columns that have no default.

```ts
db.insert(deploymentSettingsTable).values({ id: 1, defaultLanguage: "defaultLanguage" });
```

```sql
insert into "deployment_settings" ("id", "default_language")
values (?, ?)
-- params: [1,"defaultLanguage"]
```

**Update**: Changes a row of deploymentSettingsTable, found by its primary key.

```ts
db.update(deploymentSettingsTable)
  .set({ defaultLanguage: "defaultLanguage" })
  .where(eq(deploymentSettingsTable.id, 1));
```

```sql
update "deployment_settings"
set "default_language" = ?
where "deployment_settings"."id" = ?
-- params: ["defaultLanguage",1]
```

**Delete**: Deletes a row of deploymentSettingsTable, found by its primary key.

```ts
db.delete(deploymentSettingsTable).where(eq(deploymentSettingsTable.id, 1));
```

```sql
delete from "deployment_settings"
where "deployment_settings"."id" = ?
-- params: [1]
```

</details>

<a id="table-signInAllowlistTable"></a>

### signInAllowlistTable

Table `sign_in_allowlist`.

![signInAllowlistTable](tables/signInAllowlistTable.svg)

| Column                     | Type      | Constraints | Default         | Description |
| -------------------------- | --------- | ----------- | --------------- | ----------- |
| `id`                       | `text`    | PK NOT NULL |                 |             |
| `type`                     | `text`    | NOT NULL    |                 |             |
| `value`                    | `text`    | NOT NULL    |                 |             |
| `createdAt` (`created_at`) | `integer` | NOT NULL    | `.defaultNow()` |             |

#### Definition

```sql
CREATE TABLE `sign_in_allowlist` (
	`id` text PRIMARY KEY,
	`type` text NOT NULL,
	`value` text NOT NULL,
	`created_at` integer DEFAULT (cast((julianday('now') - 2440587.5)*86400000 as integer)) NOT NULL
);

CREATE UNIQUE INDEX `sign_in_allowlist_type_value_idx` ON `sign_in_allowlist` (`type`,`value`);
```

#### Indexes

- UNIQUE `type`, `value`

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of signInAllowlistTable.

```ts
db.select().from(signInAllowlistTable);
```

```sql
select "id", "type", "value", "created_at"
from "sign_in_allowlist"
```

**Count**: How many rows signInAllowlistTable has.

```ts
db.select({ count: count() }).from(signInAllowlistTable);
```

```sql
select count(*)
from "sign_in_allowlist"
```

**Find many**: The rows of signInAllowlistTable, through the relational query API.

```ts
db.query.signInAllowlistTable.findMany();
```

```sql
select "d0"."id" as "id", "d0"."type" as "type", "d0"."value" as "value", "d0"."created_at" as "createdAt"
from "sign_in_allowlist" as "d0"
```

**Find by primary key**: One row of signInAllowlistTable, through the relational query API.

```ts
db.query.signInAllowlistTable.findFirst({ where: { id: "id" } });
```

```sql
select "d0"."id" as "id", "d0"."type" as "type", "d0"."value" as "value", "d0"."created_at" as "createdAt"
from "sign_in_allowlist" as "d0"
where "d0"."id" = ?
limit ?
-- params: ["id",1]
```

**Insert**: Adds a row to signInAllowlistTable, giving the columns that have no default.

```ts
db.insert(signInAllowlistTable).values({ id: "id", type: "type", value: "value" });
```

```sql
insert into "sign_in_allowlist" ("id", "type", "value", "created_at")
values (?, ?, ?, (cast((julianday('now') - 2440587.5)*86400000 as integer)))
-- params: ["id","type","value"]
```

**Update**: Changes a row of signInAllowlistTable, found by its primary key.

```ts
db.update(signInAllowlistTable).set({ type: "type" }).where(eq(signInAllowlistTable.id, "id"));
```

```sql
update "sign_in_allowlist"
set "type" = ?
where "sign_in_allowlist"."id" = ?
-- params: ["type","id"]
```

**Delete**: Deletes a row of signInAllowlistTable, found by its primary key.

```ts
db.delete(signInAllowlistTable).where(eq(signInAllowlistTable.id, "id"));
```

```sql
delete from "sign_in_allowlist"
where "sign_in_allowlist"."id" = ?
-- params: ["id"]
```

</details>

<a id="table-authEmailRateTable"></a>

### authEmailRateTable

Table `auth_email_rate`.

![authEmailRateTable](tables/authEmailRateTable.svg)

| Column                     | Type      | Constraints | Default | Description |
| -------------------------- | --------- | ----------- | ------- | ----------- |
| `key`                      | `text`    | PK NOT NULL |         |             |
| `count`                    | `integer` | NOT NULL    |         |             |
| `startedAt` (`started_at`) | `integer` | NOT NULL    |         |             |

#### Definition

```sql
CREATE TABLE `auth_email_rate` (
	`key` text PRIMARY KEY,
	`count` integer NOT NULL,
	`started_at` integer NOT NULL
);

CREATE INDEX `auth_email_rate_started_at_idx` ON `auth_email_rate` (`started_at`);
```

#### Indexes

- INDEX `startedAt`

<details>
<summary>Queries and their SQL</summary>

**Select**: Every row of authEmailRateTable.

```ts
db.select().from(authEmailRateTable);
```

```sql
select "key", "count", "started_at"
from "auth_email_rate"
```

**Count**: How many rows authEmailRateTable has.

```ts
db.select({ count: count() }).from(authEmailRateTable);
```

```sql
select count(*)
from "auth_email_rate"
```

**Find many**: The rows of authEmailRateTable, through the relational query API.

```ts
db.query.authEmailRateTable.findMany();
```

```sql
select "d0"."key" as "key", "d0"."count" as "count", "d0"."started_at" as "startedAt"
from "auth_email_rate" as "d0"
```

**Find by primary key**: One row of authEmailRateTable, through the relational query API.

```ts
db.query.authEmailRateTable.findFirst({ where: { key: "key" } });
```

```sql
select "d0"."key" as "key", "d0"."count" as "count", "d0"."started_at" as "startedAt"
from "auth_email_rate" as "d0"
where "d0"."key" = ?
limit ?
-- params: ["key",1]
```

**Insert**: Adds a row to authEmailRateTable, giving the columns that have no default.

```ts
db.insert(authEmailRateTable).values({ key: "key", count: 1, startedAt: 1 });
```

```sql
insert into "auth_email_rate" ("key", "count", "started_at")
values (?, ?, ?)
-- params: ["key",1,1]
```

**Update**: Changes a row of authEmailRateTable, found by its primary key.

```ts
db.update(authEmailRateTable).set({ count: 1 }).where(eq(authEmailRateTable.key, "key"));
```

```sql
update "auth_email_rate"
set "count" = ?
where "auth_email_rate"."key" = ?
-- params: [1,"key"]
```

**Delete**: Deletes a row of authEmailRateTable, found by its primary key.

```ts
db.delete(authEmailRateTable).where(eq(authEmailRateTable.key, "key"));
```

```sql
delete from "auth_email_rate"
where "auth_email_rate"."key" = ?
-- params: ["key"]
```

</details>
