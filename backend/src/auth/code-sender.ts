import { Injectable, Logger } from '@nestjs/common';
import { createTransport } from 'nodemailer';

/** Sends one-time codes by SMTP. Without SMTP_URL they are logged, in development only. */
@Injectable()
export class CodeSender {
  private readonly logger = new Logger('CodeSender');

  async send(email: string, code: string, purpose: 'verify' | 'reset' = 'verify'): Promise<void> {
    const url = process.env.SMTP_URL;
    if (url) {
      const action = purpose === 'verify' ? 'verify your account' : 'reset your password';
      await createTransport(url).sendMail({
        from: process.env.MAIL_FROM,
        to: email,
        subject: 'Your SafeLink code',
        text: `Your SafeLink code to ${action} is ${code}. It expires in 10 minutes. SafeLink will never ask you to tell it to anyone.`,
      });
      return;
    }
    if (process.env.NODE_ENV !== 'development') throw new Error('No verification provider is configured');
    this.logger.warn(`DEVELOPMENT ONLY ${purpose === "verify" ? "verification" : "reset"} code for ${email}: ${code}`);
  }
}
