import { Injectable, Logger } from '@nestjs/common';
import { applicationDefault, getApps, initializeApp } from 'firebase-admin/app';
import { getMessaging } from 'firebase-admin/messaging';
import { t } from '../common/i18n';

export interface Target {
  token: string;
  language: string;
}

/** Says only that something is waiting: lock screens are not private (spec 11.3). */
export const BODY = t(
  'You have something new. Open SafeLink to see it.',
  'ඔබට අලුත් දෙයක් ඇත. බැලීමට SafeLink විවෘත කරන්න.',
  'உங்களுக்கு புதிய ஒன்று உள்ளது. பார்க்க SafeLink ஐத் திறக்கவும்.',
);

/** Firebase Cloud Messaging. Does nothing until a service account key is configured. */
@Injectable()
export class PushSender {
  private readonly logger = new Logger('Push');
  readonly enabled = !!process.env.GOOGLE_APPLICATION_CREDENTIALS && process.env.NODE_ENV !== 'test';

  /** Returns the tokens Firebase no longer knows, so they can be forgotten. */
  async send(targets: Target[]): Promise<string[]> {
    if (!this.enabled || !targets.length) return [];
    if (!getApps().length) initializeApp({ credential: applicationDefault() });
    const { responses } = await getMessaging().sendEach(
      targets.map(({ token, language }) => ({
        // The app registers by Firebase installation ID.
        fid: token,
        notification: { title: 'SafeLink', body: BODY[language as keyof typeof BODY] ?? BODY.en },
        android: { priority: 'high' as const, notification: { visibility: 'private' as const } },
      })),
    );
    const failed = responses.flatMap((r, i) => (r.success ? [] : [{ code: r.error?.code, token: targets[i].token }]));
    for (const { code } of failed) this.logger.warn(`Push not delivered: ${code}`);
    return failed.filter((f) => f.code === 'messaging/registration-token-not-registered').map((f) => f.token);
  }
}
