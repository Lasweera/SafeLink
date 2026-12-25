# Operations: proposed defaults, to be agreed before launch

## Roles

Granted on the server with `npm run grant:moderator -- address role`; `user` removes a role.

| Role | Can | Cannot |
|---|---|---|
| moderator | Review reports and appeals, list and unlist sites | See any private check |
| support | Read open support requests and reply | See the sender, their checks or attachments |
| admin | Read 30-day totals at `/api/v1/admin/metrics` | See content; groups under 5 are withheld |

## Two-step sign-in

Secrets are encrypted with `TWO_STEP_KEY`, or with `JWT_SECRET` if that is not set. Give production its
own `TWO_STEP_KEY` before anyone switches it on: changing whichever key is in use locks those people out.

Someone who lost both the authenticator and the backup codes needs
`npm run reset:two-step -- address`. This removes the second step and signs every device out. Agree how
identity is checked first; an email asking for it is not enough on its own. It is optional for moderator,
support and administrator accounts today; decide whether to require it.

## Moderation and appeals

- Approve a site only with evidence someone else can check. A report alone is not evidence.
- Every listing expires. Renew it only after looking again.
- An appeal is handled by a different moderator from the one who approved, within [3] working days.
- When in doubt, do not list. A listing warns everyone who checks that site.
- Accepting an appeal unlists the site at once. Decisions are in the audit log.

## Support escalation

1. Money just sent, or a code just shared: reply at once with the recovery checklist and tell the
   person to call their bank on the number on their card. Never ask for a code, password or card number.
2. Threats, or someone at risk: direct them to the police. [Verified contact to be added.]
3. Possible security fault in SafeLink: follow `incident-response-draft.md`.
4. Privacy request: pass to [privacy contact]; answer within [period set by law].

Support requests are read inside the app (Help and support, shown to the support role).

## Retention

| Data | Removed |
|---|---|
| Uploaded screenshot never shared | after 15 minutes |
| Shared screenshot | on revoke or expiry |
| Shared review | on expiry (at most 7 days) |
| Checks and message results | 90 days, or 1 day with history off |
| Notifications | 30 days |
| Answered support requests | 90 days after the reply |
| Sign-in and audit events | 1 year |
| Unverified accounts | 7 days |
| Threat reports | [decide] |

`npm run retention:dry-run` shows what the next cleanup would delete. To hold one person's records
(only on legal advice): set `legalHold` to true on their `User` row. It stops scheduled deletion,
not the person's own deletion of their account or records.

## Backup and restore (not yet tested)

Proposed: daily encrypted backup, kept 30 days; lose at most 24 hours (RPO), restored within 4 (RTO).

```
pg_dump --format=custom --file=safelink.dump "$DATABASE_URL"
pg_restore --clean --if-exists --no-owner --dbname="$RESTORE_URL" safelink.dump
```

- `UPLOAD_DIR` needs no backup: its files last at most 7 days.
- Restore into an empty database first, run `npx prisma migrate status`, then sign in and run a check.
- After any restore, run the retention cleanup before serving users, so deleted data does not return.
  Accounts deleted after the backup must be deleted again: keep a list of deleted ids outside the database.

## Jobs, feed, scanner and crash reports

- Cleanup and the threat feed are scheduled in the `JobRun` table; `lastError` shows a failing job.
- `THREAT_FEED` entries expire after `THREAT_FEED_DAYS` (7) if the feed stops answering. A feed cannot
  list an official domain or a site whose appeal was accepted.
- With `CLAMAV_HOST` set, uploads are refused while the scanner cannot be reached.
- Administrators read crash reports in the app under Profile, or at `GET /api/v1/admin/crash-reports`.
  They are kept 30 days.
- With `S3_BUCKET` set, screenshots go to that bucket under `S3_PREFIX`. Block public access, turn on
  encryption, and give each environment its own prefix: cleanup deletes files its database does not know.
