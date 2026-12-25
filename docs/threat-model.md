# Threat model (first draft, not reviewed)

Written from the code on 23 December 2026. It needs review by someone independent.

## What is protected
Account credentials, check answers and results, shared reviews, circle membership,
the family phrase (device only) and submitted reports.

## Threats and current controls

| Threat | Control in the code | Still open |
|---|---|---|
| Password guessing | argon2id, request throttling, 15-minute pause after 8 failures | Two-step sign-in is optional; no breached-password check; someone can pause another person's sign-in; throttle is per instance |
| Code guessing (verify, reset) | 6 digits, 10 minutes, 5 attempts, not reissued while valid | Email account takeover takes over accounts without two-step sign-in (a password reset keeps the second step) |
| Account discovery | Register and reset answer the same way for any address | Response timing differs |
| Stolen refresh token | Rotation; reuse revokes the session | No alert to the user beyond the event list |
| Reading another user's data | Queries scoped by owner; not-found for others; tests | Independent penetration test |
| Helper keeps shared content | Preview before sharing, expiry, revoke | A screenshot cannot be prevented; an excerpt may contain personal details the owner typed |
| Fake advice from a helper | Only invited members can respond | A compromised helper account |
| Malicious links in input | No link is ever opened or fetched | |
| Poisoned threat list | Only a moderator creates indicators; they expire; audited | One moderator can decide alone; no appeal route for site owners |
| Report spam | Signed-in only, throttled, hostname only | |
| Lost or borrowed phone | Optional app lock; tokens in Keystore or Keychain | Screenshots and the app switcher preview are not blocked |
| Sensitive data in logs | Message text is not logged or stored | Confirm at the hosting and proxy layer |
| Data kept too long | Hourly cleanup job | Backup expiry depends on hosting |

## Not yet covered
Hosting, network, secrets management, incident response, dependency and supply chain review.

## Added services

- SMS codes can be used to run up gateway costs or to flood a number. Sign-up is rate limited per
  address of the caller; add per-number limits and spend alerts with the real gateway.
- Phone numbers can be reassigned or SIM-swapped, so encourage two-step sign-in for them.
- The crash report endpoint needs no account. It is rate limited and stores only code locations.
- The threat feed is trusted input from the operator's provider; official domains are excluded.
