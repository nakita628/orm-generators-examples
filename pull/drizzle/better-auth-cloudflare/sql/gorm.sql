CREATE TABLE `rate_limits` (`id` text NOT NULL,`key` text NOT NULL,`count` integer NOT NULL,`last_request` integer NOT NULL,PRIMARY KEY (`id`));

CREATE UNIQUE INDEX `rate_limits_key_key` ON `rate_limits`(`key`);

CREATE TABLE `users` (`id` text NOT NULL,`name` text NOT NULL,`email` text NOT NULL,`email_verified` integer NOT NULL DEFAULT (false),`image` text,`created_at` integer NOT NULL DEFAULT (cast(unixepoch('subsecond') * 1000 as integer)),`updated_at` integer NOT NULL DEFAULT (cast(unixepoch('subsecond') * 1000 as integer)),`is_anonymous` integer DEFAULT (false),PRIMARY KEY (`id`));

CREATE UNIQUE INDEX `users_email_key` ON `users`(`email`);

CREATE TABLE `sessions` (`id` text NOT NULL,`expires_at` integer NOT NULL,`token` text NOT NULL,`created_at` integer NOT NULL DEFAULT (cast(unixepoch('subsecond') * 1000 as integer)),`updated_at` integer NOT NULL,`ip_address` text,`user_agent` text,`user_id` text NOT NULL,`timezone` text,`city` text,`country` text,`region` text,`region_code` text,`colo` text,`latitude` text,`longitude` text,PRIMARY KEY (`id`),CONSTRAINT `sessions_user_id_fkey` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE ON UPDATE NO ACTION);

CREATE INDEX `sessions_userId_idx` ON `sessions`(`user_id`);

CREATE UNIQUE INDEX `sessions_token_key` ON `sessions`(`token`);
