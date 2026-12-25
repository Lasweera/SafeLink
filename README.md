# SafeLink

Personal digital safety companion. The baseline is *SafeLink Full Product Specification v1.0*.

## Layout

| Folder | What it is |
| --- | --- |
| `backend/` | NestJS + Prisma + PostgreSQL API, including the deterministic risk engine |
| `app/` | Flutter app (Riverpod, GoRouter, Dio) |

## Run locally (PowerShell)

Start Docker Desktop first. In `backend/`:

```powershell
docker compose -f ../docker-compose.yml up -d --wait
```
```powershell
npm install
```
```powershell
Copy-Item .env.example .env
```

Set `JWT_SECRET` in `.env` (32 or more random characters; skip the copy if `.env` already exists). Then:

```powershell
npx prisma migrate deploy
```
```powershell
npx prisma generate
```
```powershell
npm run start:dev
```

API docs: http://localhost:3000/api/docs. Without `SMTP_URL`, codes are printed in the server log in development.

The Flutter version is pinned with [FVM](https://fvm.app) in `app/.fvmrc` (`fvm install` fetches it). In `app/`, with an Android emulator running:

```powershell
fvm flutter run
```

A physical phone needs `--dart-define=API_URL=...` pointing at a server it can reach.

## Push notifications (optional)

Needs a Firebase project. Put `google-services.json` in `app/android/app/`, save a service account key
outside the project, and set `GOOGLE_APPLICATION_CREDENTIALS` in `backend/.env` to its path. Neither
file is committed. Without them the app builds and notifications stay inside the app.

## Tests

`npm test` in `backend/` (needs the database), `fvm flutter test` in `app/`.

After changing `backend/src/protocols`, run `npm run export:protocols` so the app's bundled
questions match, and bump `PROTOCOL_VERSION` if answers or meaning changed.

## Status against the specification

Built:
- Six Safe Action protocols, versioned rules, critical overrides, explained results
- Registration, verification, login, refresh rotation with reuse detection, password reset, sign out other devices
- Check history, deleting checks, history off, data export, account deletion, hourly retention cleanup
- Text and link analysis (no link is ever requested, submitted content is not stored); screenshot text is read
  on the phone (English letters only); Android share sheet
- Trusted Circle with scoped, expiring shares of guided, message and link checks, and in-app notifications
- Reporting a harmful website, with a moderator screen to approve, reject and withdraw listings
  (`npm run grant:moderator -- address`)
- App lock, security events, lessons with quizzes, identity check guidance, family phrase, offline recovery
- A received message or link can be added to a guided check, and can only raise its result
- Text excerpts with message checks, and asking the circle for help from a recovery checklist
- Settings: notification choices, what works on this device, clearing data on the phone, limits
- Lessons and recovery guides served by the API, with opt-in progress backup
- Android push notifications through Firebase, off until switched on, with general lock-screen text and
  quiet hours (see "Push notifications" below)
- Optional two-step sign-in with an authenticator app and one-time backup codes, in the Security centre.
  Set `TWO_STEP_KEY` in production (see [docs/operations.md](docs/operations.md))
- Text size and high contrast settings
- A screenshot can be added to a share: checked, stripped of hidden details, on private disk, signed
  five-minute links, deleted on revoke or expiry
- Optional alerts to chosen circle members when a check is high risk (off until chosen)
- Help and support requests, answered in the app by a support role
- A check for a supplier's changed payment details, and recovery steps for a clicked link
- Totals for administrators with small groups withheld; retention dry run and legal hold
- Appeals: a site owner can ask for a listing to be removed, from the report screen (needs an account)
- Sign-in pause after repeated wrong passwords, `/api/v1/health`, request ids, one error shape
- SMTP email (set `SMTP_URL`, `MAIL_FROM`), Android release signing, CI with a secret scan, backend Dockerfile

Stand-ins to replace before launch:

| Part | Now | Replace with |
| --- | --- | --- |
| Official domains, for look-alike checks | `backend/data/official-domains.json`, unverified draft | A verified list (`OFFICIAL_DOMAINS_FILE`) |
| Harmful sites feed | Off; `backend/data/sample-threat-feed.json` shows the shape | A licensed provider (`THREAT_FEED`) |
| SMS codes | Printed in the development log | A gateway behind `SMS_WEBHOOK_URL` |
| Upload storage | Local disk | A private bucket (`S3_BUCKET`; `S3_ENDPOINT` for S3-compatible servers) |
| Malware scan | Off | ClamAV (`CLAMAV_HOST`) |
| Contacts | `app/assets/contacts.json`, unverified, no numbers | Checked and dated entries |

Scheduled jobs are claimed through the database. Crash reports are off until the person switches them on.

Not built:
- Push notifications on iOS
- iOS share extension; nothing has been built or run on iOS
- A real threat-intelligence provider, SMS gateway or object store (see the stand-ins below)
- Passkeys: they need the app's real web domain
- Official telephone numbers (none are listed until verified)
- Android call and SMS features (spec: later phase)

See [docs/before-launch.md](docs/before-launch.md), [docs/threat-model.md](docs/threat-model.md),
[docs/operations.md](docs/operations.md), [docs/device-support.md](docs/device-support.md),
[docs/pilot-plan.md](docs/pilot-plan.md), [docs/terms-draft.md](docs/terms-draft.md),
[docs/incident-response-draft.md](docs/incident-response-draft.md) and
[docs/privacy-notice-draft.md](docs/privacy-notice-draft.md).

Without `SMTP_URL`, development prints codes in the server log. The Sinhala and Tamil text, recovery steps,
lessons, risk weights and detection patterns are unreviewed drafts. Registration is by email only (an
assumption; spec 21.3 leaves it open).
