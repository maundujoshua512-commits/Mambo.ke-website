CREATE TABLE IF NOT EXISTS subscribers (
 id BIGSERIAL PRIMARY KEY,
 email TEXT NOT NULL UNIQUE,
 subscribed BOOLEAN NOT NULL DEFAULT TRUE,
 confirmed_at TIMESTAMPTZ,
 verify_token_hash TEXT,
 verify_purpose TEXT CHECK (verify_purpose IN ('subscribe','login') OR verify_purpose IS NULL),
 verify_expires_at TIMESTAMPTZ,
 unsubscribe_token TEXT NOT NULL UNIQUE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
 updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS subscribers_active_idx ON subscribers(subscribed,confirmed_at);
