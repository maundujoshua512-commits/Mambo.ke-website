# Mambo.ke Digital Newspaper — deployment package

This is the website root plus its Vercel serverless API. Deploy the **contents of this folder** as the Vercel project root. Do not deploy an inner duplicate folder.

## Reader accounts and email OTP password recovery

- Reader registration and sign-in use `/api/auth/register` and `/api/auth/login` with a secure, HttpOnly session cookie. The header displays the signed-in email address; the floating sign-in button is hidden until the reader signs out.
- Reader passwords are stored as salted scrypt hashes. The browser never stores the password or a bearer token.
- The **Forgot password?** flow sends a 6-digit code to the account email. The code expires after 10 minutes, is single-use, and permits up to five verification attempts. A new code can be requested once per minute.
- The newsletter form is separate from reader accounts. It sends a confirmation link through Resend; the address becomes an active newsletter subscriber only after the recipient clicks that link.
- Run `schema-password-auth.sql` in Neon SQL Editor if the reader-account table or OTP recovery columns have not yet been created.


## Included features

- Email newsletter subscription with double opt-in confirmation.
- Duplicate-subscription handling and unsubscribe links.
- One-time email sign-in links for confirmed subscribers.
- New-story email notifications to confirmed subscribers.
- Contact Us, Send a Tip and Advertise forms.
- Reader inquiries saved in Neon and emailed to the newsroom through Resend.
- A basic `/api/health` check for database connectivity and email configuration.

## 1. Neon database

1. Create a PostgreSQL project at https://neon.tech.
2. Copy the connection string from **Connect**. Use the pooled connection string for the Vercel serverless app when available.
3. Open Neon SQL Editor and run the complete `schema.sql` file in this package.
4. The schema creates `subscribers`, `contact_messages`, `stories` and `site_settings`; it is safe to run again. The CMS tables power article publishing and homepage controls.

## 2. Resend email

1. Create an account at https://resend.com.
2. Add and verify `mambokedigitalnewspaper.online` (or another domain you control).
3. Add the exact DNS records Resend gives you in Namecheap → Domain List → Manage → Advanced DNS.
4. Create a Resend API key with sending permission.
5. Use a sender address on the verified domain, for example `Mambo.ke <news@mambokedigitalnewspaper.online>`.

The sender address must be verified in Resend. `NEWSROOM_EMAIL` is the inbox that receives reader tips, contact messages and advertising inquiries; it can be a different address from the sender.

## 3. Vercel environment variables

In Vercel → Project → Settings → Environment Variables, add these for Production:

| Variable | Value |
|---|---|
| `DATABASE_URL` | Neon connection string |
| `RESEND_API_KEY` | Resend API key |
| `EMAIL_FROM` | `Mambo.ke <news@mambokedigitalnewspaper.online>` |
| `NEWSROOM_EMAIL` | Inbox monitored by the newsroom |
| `SITE_URL` | `https://mambokedigitalnewspaper.online` (no trailing slash) |
| `SESSION_SECRET` | Separate random secret, at least 32 random bytes |
| `ADMIN_NOTIFY_SECRET` | Another separate random secret, at least 32 random bytes |
| `ADMIN_PASSWORD` | A long, unique password for the private `/admin.html` dashboard |

Generate secrets locally, for example in PowerShell:

```powershell
[Convert]::ToBase64String([Security.Cryptography.RandomNumberGenerator]::GetBytes(48))
```

Run it separately for each secret. Never put real credentials in HTML, Git commits, this ZIP, or a public message. The `.env.example` file contains names and examples only; it has no production secrets.

After saving variables, redeploy the Vercel project.

## 4. Deploy the correct project root

Keep these together at the root:

- `index.html`
- `api/`
- `lib/`
- `package.json`
- `schema.sql`
- all image and website assets

Vercel should use the Node.js runtime specified in `package.json` (Node 20+). The API endpoints are:

- `POST /api/newsletter/subscribe`
- `GET /api/newsletter/unsubscribe?token=...`
- `POST /api/newsletter/notify` (protected by `x-admin-secret`)
- `POST /api/auth/magic-link`
- `GET /api/auth/verify?token=...&purpose=...`
- `GET /api/auth/me`
- `POST /api/contact`
- `GET /api/content` (public published CMS stories and homepage settings)
- `GET/POST/PATCH/DELETE /api/admin/content` (admin-only editorial CMS)
- `GET /api/health`

## 5. GitHub Actions: new-story notifications

The included workflow sends an email only when a push commit message begins with:

```text
[publish:STORY_ID] Your article headline
```

`STORY_ID` must match the story key used by the website. Add these repository Actions secrets in GitHub → Settings → Secrets and variables → Actions:

- `MAMBO_SITE_URL` = `https://mambokedigitalnewspaper.online`
- `MAMBO_ADMIN_NOTIFY_SECRET` = the same value as Vercel's `ADMIN_NOTIFY_SECRET`

The workflow waits briefly for Vercel deployment and calls `/api/newsletter/notify`. Ordinary commits do not trigger newsletter delivery. Test with a controlled subscriber first; do not use a publish commit for a test unless you intend to send an email to every confirmed subscriber.

## 6. Install the Mambo.ke app

The site is also configured as an installable Progressive Web App (PWA). Deploy the package over HTTPS, then:

- Android/desktop: open the site in a supported browser and use the **Install App** prompt/button or browser install menu.
- iPhone/iPad: open the site in Safari, tap Share, choose **Add to Home Screen**, then Add.
- The service worker caches the app shell and previously requested same-origin static assets for limited offline access. API requests are never cached.

The same installed app contains a link to the private admin dashboard at `/admin.html`.

## 7. Test after deployment

1. Open `https://mambokedigitalnewspaper.online/api/health`. Expected: `ok: true`, `database: connected`, `email: configured`.
2. Subscribe using an email address you control. Check your inbox and spam folder for the confirmation email.
3. Click the confirmation link. The address is now eligible for new-story alerts.
4. Open `/admin.html`, sign in, and use **Import existing website stories** to bring the current static story library into Neon. Choose a main story, select breaking headlines, and save homepage controls. Create a draft story, edit it, then publish it using a controlled test subscriber email.
5. Open the Contact, Send a Tip and Advertise forms and submit test messages. Check the `contact_messages` table in Neon and the `NEWSROOM_EMAIL` inbox.
6. Test the sign-in link and unsubscribe link.
7. Check Vercel → Logs and Resend → Emails/Logs if a message does not arrive.

## Important operational notes

- The API saves contact messages in Neon before attempting the Resend notification. If Resend is temporarily unavailable, the message remains saved; the website reports that the email alert failed.
- The contact/tip/advertise submissions are stored in Neon. Review them in the Neon SQL Editor (`SELECT * FROM contact_messages ORDER BY created_at DESC;`).
- Newsletter emails are sent only to confirmed and active subscribers.
- The sign-in link lasts 15 minutes; subscription confirmation lasts 24 hours; the signed-in cookie lasts seven days.
- The package includes a private `/admin.html` editorial control room. Set `ADMIN_PASSWORD` in Vercel before using it. The dashboard lets the newsroom create, edit, publish, unpublish and delete CMS articles; import the existing `stories.js` library into Neon; select the homepage main story; select up to 10 breaking headlines and their rotation interval; control a homepage advertising banner; review and update reader-message status; and view/export confirmed subscribers. When a new CMS story is published (or a draft is first published), the backend attempts to email confirmed subscribers through Resend. Editing an already-published story does not resend the alert. The existing hard-coded story library remains in `stories.js` until you use the admin dashboard’s **Import existing website stories** action. After importing, those stories can be edited from the CMS.
- Before collecting real reader data, publish a complete privacy policy and keep access to the Neon project and Resend account secure.
