# Mambo.ke — Vercel website + email subscriptions

This package combines the latest `index(4).html` supplied in this chat with the API backend from the uploaded subscription ZIP. API routes are at the project root so Vercel can detect them.

## Before deployment

1. Create a Neon Postgres database.
2. In Neon SQL Editor, run `schema.sql`.
3. Create a Resend account and verify `mambokedigitalnewspaper.online` (or another sending domain you control). Add the DNS records Resend provides in Namecheap.
4. Create a Resend API key.
5. Import this project folder into the correct Vercel project. The old `.vercel/project.json` link was intentionally not copied, so this package will not accidentally link to the old `20th-november-update` project.

## Vercel environment variables

Set these under Project → Settings → Environment Variables (Production):

- `DATABASE_URL` — Neon connection string.
- `RESEND_API_KEY` — Resend API key.
- `EMAIL_FROM` — a sender address on the domain verified in Resend, e.g. `Mambo.ke <news@mambokedigitalnewspaper.online>`.
- `SITE_URL` — `https://mambokedigitalnewspaper.online` (no trailing slash).
- `SESSION_SECRET` — a long random secret (at least 32 random bytes).
- `ADMIN_NOTIFY_SECRET` — a separate long random secret (at least 32 random bytes).

Keep secrets in Vercel only. Do not paste them into HTML, GitHub commits, or public messages. Redeploy after adding or changing environment variables.

## Deploy

Deploy the contents of this folder as the project root. Keep `index.html`, `api/`, `lib/`, `package.json`, and all image/assets together at the root.

## Newsletter behaviour

- A new subscriber receives a confirmation email (double opt-in).
- New-story emails go only to confirmed, active subscribers.
- Subscribers can unsubscribe using the link in each story email.
- Existing confirmed subscribers can request a one-time sign-in link; it expires after 15 minutes.
- Confirmation links expire after 24 hours.
- The sign-in cookie lasts seven days and is HTTP-only and secure.

## Automatic new-story notifications

The included GitHub Action sends an email only when a commit message starts with:

`[publish:STORY_ID] Your article headline`

`STORY_ID` must match the story key used by the website. Add these GitHub Actions repository secrets:

- `MAMBO_SITE_URL` — `https://mambokedigitalnewspaper.online`
- `MAMBO_ADMIN_NOTIFY_SECRET` — the exact same value as Vercel's `ADMIN_NOTIFY_SECRET`

The workflow waits 45 seconds after the push, then calls `/api/newsletter/notify`. Check the GitHub Actions run, Vercel Function logs, and Resend logs when testing.

## Test after deployment

1. Subscribe using an email address you control.
2. Confirm the email using the link received.
3. Request a sign-in link.
4. Test unsubscribe from a newsletter email.
5. Test a new-story notification using the special commit-message format.

## Important

The package is prepared but is not live until the database, Resend sender domain, Vercel environment variables, GitHub secrets (for automatic notifications), DNS, and deployment are configured. Add a privacy policy and contact details before collecting real subscriber emails. The sign-in feature is email-link authentication, not a full user-profile dashboard.
