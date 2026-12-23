# Before launch: work only people can finish

- [ ] Choose an email provider; set `SMTP_URL` and `MAIL_FROM`; configure SPF, DKIM, DMARC
- [ ] Choose hosting; HTTPS; a reverse proxy with shared rate limits; backups and a tested restore
- [ ] Monitoring and alerting
- [ ] Android: create a keystore and `app/android/key.properties`
      (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`); decide the final application id
- [ ] iOS: a Mac, an Apple developer account, a share extension target in Xcode, device testing
- [ ] Push notifications (needs a Firebase/APNs account); today notifications are in-app only
- [ ] Appoint moderators (`npm run grant:moderator -- address`) and agree the review and appeal rules
- [ ] A source for known harmful sites, with permission to use it
- [ ] Native-speaker review of all Sinhala and Tamil text, including `recovery.json` and `lessons.json`
- [ ] Verify and date recovery steps, official websites and any telephone numbers
- [ ] A scenario corpus to tune detection and risk weights
- [ ] Upgrade Prisma to clear 4 high audit findings in its CLI dependencies, then tighten the CI audit level
- [ ] Independent security test; review `threat-model.md`
- [ ] Privacy policy, terms, age limit, legal review
- [ ] Pilot with real users
