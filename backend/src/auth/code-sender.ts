import { Injectable, Logger } from '@nestjs/common';
import { createTransport } from 'nodemailer';
import { isPhone } from './address';

/** Whether a code could reach this kind of address. */
export const canSendTo = (address: string) =>
  process.env.NODE_ENV !== 'production' || !!(isPhone(address) ? process.env.SMS_WEBHOOK_URL : process.env.SMTP_URL);

/**
 * Sends one-time codes by SMTP, or by SMS through SMS_WEBHOOK_URL.
 * Without a provider they are logged, in development only.
 */
@Injectable()
export class CodeSender {
  private readonly logger = new Logger('CodeSender');

  async send(email: string, code: string, purpose: 'verify' | 'reset' = 'verify'): Promise<void> {
    const action = purpose === 'verify' ? 'verify your account' : 'reset your password';
    const message = `Your SafeLink code to ${action} is ${code}. It expires in 10 minutes. SafeLink will never ask you to tell it to anyone.`;
    const phone = isPhone(email);
    const url = phone ? undefined : process.env.SMTP_URL;
    if (phone && process.env.SMS_WEBHOOK_URL) {
      // Most SMS gateways can be put behind this shape; replace it to call one directly.
      const token = process.env.SMS_WEBHOOK_TOKEN;
      const response = await fetch(process.env.SMS_WEBHOOK_URL, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', ...(token ? { Authorization: `Bearer ${token}` } : {}) },
        body: JSON.stringify({ to: email, message }),
        signal: AbortSignal.timeout(10_000),
      });
      if (!response.ok) throw new Error(`SMS gateway answered ${response.status}`);
      return;
    }
    if (url) {
      await createTransport(url).sendMail({
        from: process.env.MAIL_FROM,
        to: email,
        subject: 'Your SafeLink code',
        text: message,
      });
      return;
    }
    if (process.env.NODE_ENV !== 'development') throw new Error('No verification provider is configured');
    this.logger.warn(`DEVELOPMENT ONLY ${purpose === "verify" ? "verification" : "reset"} code for ${email}: ${code}`);
  }
}
