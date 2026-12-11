-- Run this entire file in Neon SQL Editor.
-- Safe to run more than once.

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

CREATE INDEX IF NOT EXISTS subscribers_active_idx
  ON subscribers(subscribed, confirmed_at);

CREATE TABLE IF NOT EXISTS contact_messages (
  id BIGSERIAL PRIMARY KEY,
  name TEXT NOT NULL DEFAULT '',
  email TEXT NOT NULL DEFAULT '',
  message TEXT NOT NULL,
  subject TEXT NOT NULL DEFAULT 'contact',
  status TEXT NOT NULL DEFAULT 'new',
  admin_notified_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- These ALTER statements also upgrade an older contact_messages table.
ALTER TABLE contact_messages ADD COLUMN IF NOT EXISTS status TEXT NOT NULL DEFAULT 'new';
ALTER TABLE contact_messages ADD COLUMN IF NOT EXISTS admin_notified_at TIMESTAMPTZ;
ALTER TABLE contact_messages ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

CREATE INDEX IF NOT EXISTS contact_messages_created_idx
  ON contact_messages(created_at DESC);
CREATE INDEX IF NOT EXISTS contact_messages_subject_idx
  ON contact_messages(subject);
CREATE INDEX IF NOT EXISTS contact_messages_status_idx
  ON contact_messages(status);

-- Editorial CMS: articles and homepage controls.
CREATE TABLE IF NOT EXISTS stories (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  category TEXT NOT NULL DEFAULT 'NEWS',
  image TEXT NOT NULL DEFAULT '',
  summary TEXT NOT NULL DEFAULT '',
  body TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','published')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS stories_status_updated_idx ON stories(status, updated_at DESC);

CREATE TABLE IF NOT EXISTS site_settings (
  key TEXT PRIMARY KEY,
  value JSONB NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- Reader accounts for email + password sign-in (separate from newsletter subscriptions).
CREATE TABLE IF NOT EXISTS reader_accounts (
  id BIGSERIAL PRIMARY KEY,
  email TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  last_login_at TIMESTAMPTZ,
  password_reset_otp_hash TEXT,
  password_reset_expires_at TIMESTAMPTZ,
  password_reset_attempts INTEGER NOT NULL DEFAULT 0,
  password_reset_requested_at TIMESTAMPTZ
);
ALTER TABLE reader_accounts ADD COLUMN IF NOT EXISTS password_reset_otp_hash TEXT;
ALTER TABLE reader_accounts ADD COLUMN IF NOT EXISTS password_reset_expires_at TIMESTAMPTZ;
ALTER TABLE reader_accounts ADD COLUMN IF NOT EXISTS password_reset_attempts INTEGER NOT NULL DEFAULT 0;
ALTER TABLE reader_accounts ADD COLUMN IF NOT EXISTS password_reset_requested_at TIMESTAMPTZ;
CREATE INDEX IF NOT EXISTS reader_accounts_email_idx ON reader_accounts(LOWER(email));
