CREATE TABLE "rate_limits" (
    "id" TEXT NOT NULL CONSTRAINT "rate_limits_pkey" PRIMARY KEY,
    "key" TEXT NOT NULL,
    "count" INTEGER NOT NULL,
    "last_request" INTEGER NOT NULL
);

CREATE TABLE "users" (
    "id" TEXT NOT NULL CONSTRAINT "users_pkey" PRIMARY KEY,
    "name" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "email_verified" INTEGER NOT NULL DEFAULT (false),
    "image" TEXT NULL,
    "created_at" INTEGER NOT NULL DEFAULT ((cast(unixepoch('subsecond') * 1000 as integer))),
    "updated_at" INTEGER NOT NULL DEFAULT ((cast(unixepoch('subsecond') * 1000 as integer))),
    "is_anonymous" INTEGER NULL DEFAULT (false)
);

CREATE TABLE "sessions" (
    "id" TEXT NOT NULL CONSTRAINT "sessions_pkey" PRIMARY KEY,
    "expires_at" INTEGER NOT NULL,
    "token" TEXT NOT NULL,
    "created_at" INTEGER NOT NULL DEFAULT ((cast(unixepoch('subsecond') * 1000 as integer))),
    "updated_at" INTEGER NOT NULL,
    "ip_address" TEXT NULL,
    "user_agent" TEXT NULL,
    "user_id" TEXT NOT NULL,
    "timezone" TEXT NULL,
    "city" TEXT NULL,
    "country" TEXT NULL,
    "region" TEXT NULL,
    "region_code" TEXT NULL,
    "colo" TEXT NULL,
    "latitude" TEXT NULL,
    "longitude" TEXT NULL,
    CONSTRAINT "sessions_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users" ("id") ON DELETE CASCADE
);

CREATE UNIQUE INDEX "rate_limits_key_key" ON "rate_limits" ("key");

CREATE UNIQUE INDEX "sessions_token_key" ON "sessions" ("token");

CREATE INDEX "sessions_userId_idx" ON "sessions" ("user_id");

CREATE UNIQUE INDEX "users_email_key" ON "users" ("email");
