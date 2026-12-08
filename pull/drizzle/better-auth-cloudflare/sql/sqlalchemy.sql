CREATE TABLE rate_limits (
	id TEXT NOT NULL, 
	"key" TEXT NOT NULL, 
	count INTEGER NOT NULL, 
	last_request INTEGER NOT NULL, 
	PRIMARY KEY (id)
);

CREATE UNIQUE INDEX rate_limits_key_key ON rate_limits ("key");

CREATE TABLE users (
	id TEXT NOT NULL, 
	name TEXT NOT NULL, 
	email TEXT NOT NULL, 
	email_verified INTEGER DEFAULT false NOT NULL, 
	image TEXT, 
	created_at INTEGER DEFAULT (cast(unixepoch('subsecond') * 1000 as integer)) NOT NULL, 
	updated_at INTEGER DEFAULT (cast(unixepoch('subsecond') * 1000 as integer)) NOT NULL, 
	is_anonymous INTEGER DEFAULT false, 
	PRIMARY KEY (id)
);

CREATE UNIQUE INDEX users_email_key ON users (email);

CREATE TABLE sessions (
	id TEXT NOT NULL, 
	expires_at INTEGER NOT NULL, 
	token TEXT NOT NULL, 
	created_at INTEGER DEFAULT (cast(unixepoch('subsecond') * 1000 as integer)) NOT NULL, 
	updated_at INTEGER NOT NULL, 
	ip_address TEXT, 
	user_agent TEXT, 
	user_id TEXT NOT NULL, 
	timezone TEXT, 
	city TEXT, 
	country TEXT, 
	region TEXT, 
	region_code TEXT, 
	colo TEXT, 
	latitude TEXT, 
	longitude TEXT, 
	PRIMARY KEY (id), 
	CONSTRAINT sessions_user_id_fkey FOREIGN KEY(user_id) REFERENCES users (id) ON DELETE CASCADE ON UPDATE NO ACTION
);

CREATE INDEX "sessions_userId_idx" ON sessions (user_id);

CREATE UNIQUE INDEX sessions_token_key ON sessions (token);
