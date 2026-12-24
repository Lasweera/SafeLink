# Incident response: DRAFT

Bracketed items must be decided, and legal duties confirmed by a qualified person.

| Step | Action |
|---|---|
| Notice | [who is alerted, and how, day and night] |
| Contain | Revoke sessions (`UPDATE "Session" SET "revokedAt" = now()`), rotate `JWT_SECRET`, take the API offline if needed |
| Preserve | Keep request logs and audit events; copy the database before changing it |
| Assess | Which users and which data; use request ids and audit events |
| Notify | Users in plain language in their language; authorities within [legal deadline] |
| Recover | Fix, restore from a tested backup if needed, rotate other secrets |
| Review | Write down the cause and the change that prevents it |

Secrets to rotate: `JWT_SECRET`, database password, SMTP credentials, Android signing key (cannot be
replaced without the store's process).
