CREATE TABLE "rate_limits" ("id" text NOT NULL PRIMARY KEY, "key" text NOT NULL UNIQUE, "count" integer NOT NULL, "last_request" integer NOT NULL);

CREATE TABLE "users" ("id" text NOT NULL PRIMARY KEY, "name" text NOT NULL, "email" text NOT NULL UNIQUE, "email_verified" integer DEFAULT ((false)) NOT NULL, "image" text NULL, "created_at" integer DEFAULT (((cast(unixepoch('subsecond') * 1000 as integer)))) NOT NULL, "updated_at" integer DEFAULT (((cast(unixepoch('subsecond') * 1000 as integer)))) NOT NULL, "is_anonymous" integer DEFAULT ((false)) NULL);

CREATE TABLE "sessions" ("id" text NOT NULL PRIMARY KEY, "expires_at" integer NOT NULL, "token" text NOT NULL UNIQUE, "created_at" integer DEFAULT (((cast(unixepoch('subsecond') * 1000 as integer)))) NOT NULL, "updated_at" integer NOT NULL, "ip_address" text NULL, "user_agent" text NULL, "timezone" text NULL, "city" text NULL, "country" text NULL, "region" text NULL, "region_code" text NULL, "colo" text NULL, "latitude" text NULL, "longitude" text NULL, "user_id" text NOT NULL REFERENCES "users" ("id") DEFERRABLE INITIALLY DEFERRED);

CREATE INDEX "sessions_userId_idx" ON "sessions" ("user_id");
