# Before launch: work only people can finish

- [ ] Choose an email provider; set `SMTP_URL` and `MAIL_FROM`; configure SPF, DKIM, DMARC
- [ ] Choose hosting; HTTPS; a reverse proxy with shared rate limits; backups and a tested restore
- [ ] Monitoring and alerting
- [ ] Android: create a keystore and `app/android/key.properties`
      (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`); decide the final application id
- [ ] iOS: a Mac, an Apple developer account, a share extension target in Xcode, device testing
- [ ] Push: give the production server its own Firebase key; test on real phones; disclose Google in the
      Play data safety form. iOS still needs an APNs key
- [ ] Appoint moderators (`npm run grant:moderator -- address`) and agree the review and appeal rules
- [ ] A source for known harmful sites, with permission to use it (`THREAT_FEED`)
- [ ] An SMS gateway behind `SMS_WEBHOOK_URL`, with per-number limits, if phone sign-up is offered
- [ ] Verify `backend/data/official-domains.json`
- [ ] A ClamAV service (`CLAMAV_HOST`)
- [ ] Native-speaker review of all Sinhala and Tamil text, including `recovery.json` and `lessons.json`
- [ ] Verify and date recovery steps, official websites and any telephone numbers
- [ ] A scenario corpus to tune detection and risk weights
- [ ] Drop the `effect` and `deepmerge-ts` overrides in `backend/package.json` once Prisma ships patched versions
- [ ] Switch on private vulnerability reporting and add a contact to `SECURITY.md`; finish the incident plan
- [ ] Independent security test; review `threat-model.md`
- [ ] Privacy policy, terms, age limit, legal review
- [ ] Appoint support staff; agree `operations.md`; test a restore; fill in `terms-draft.md`
- [ ] Persistent disk or object storage for shared screenshots, with a malware scan
- [ ] Pilot with real users (`pilot-plan.md`)
