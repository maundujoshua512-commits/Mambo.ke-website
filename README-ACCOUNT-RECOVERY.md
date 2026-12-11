# Mambo.ke reader login, email alerts and password recovery

## What is included

- Reader account registration and sign-in using an email address and password.
- Secure HttpOnly session cookie; the signed-in email appears in the header profile.
- The floating Sign in button disappears while the reader is signed in and returns after sign-out.
- Show/Hide password control on the sign-in form.
- Incorrect credentials produce a clear sign-in error.
- Forgot password sends a 6-digit OTP to the account email. The OTP expires after 10 minutes, can be used once, and allows up to five attempts. A new OTP is rate-limited to one request per minute.
- Newsletter subscription is independent of reader accounts. The visitor enters an email and receives a confirmation link. The address is activated as a subscriber only after that link is clicked.

## Installation

1. Back up the current Vercel project.
2. In Neon SQL Editor, run `schema-password-auth.sql`. It creates/upgrades the `reader_accounts` table and adds the OTP recovery columns.
3. Upload the contents of this project ZIP to the existing Vercel project, replacing the corresponding files. Do not upload a local `.env.local` file.
4. In Vercel Project Settings → Environment Variables, configure:
   - `DATABASE_URL` — Neon PostgreSQL connection string.
   - `SESSION_SECRET` — a random secret of at least 32 characters.
   - `RESEND_API_KEY` — Resend API key for newsletter confirmation and password OTP delivery.
   - `EMAIL_FROM` — a sender address verified in Resend, for example `Mambo.ke <news@mambokedigitalnewspaper.online>`.
   - `SITE_URL` — `https://mambokedigitalnewspaper.online`.
5. Redeploy the project.
6. Test account creation, sign-in, sign-out, newsletter confirmation, and password recovery using an email inbox you control.

## Important

This package has passed static JavaScript syntax checks and ZIP integrity checks. It has not been deployed or live-tested against your Neon database, Resend account, or Vercel project. Email delivery requires a working Resend key and a verified sender domain. Existing newsletter subscribers who do not yet have reader-account passwords must create a reader account before using password sign-in.
