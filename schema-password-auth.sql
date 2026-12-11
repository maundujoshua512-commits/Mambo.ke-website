-- Mambo.ke reader password authentication + email OTP recovery migration.
-- Run in Neon SQL Editor. Safe to run repeatedly.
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
