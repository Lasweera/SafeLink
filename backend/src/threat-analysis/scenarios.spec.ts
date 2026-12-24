import { analyse } from './analyse';

/**
 * Invented examples of the launch scenarios (spec 20.1). They guard against
 * regressions. They are not a measure of accuracy: that needs a reviewed corpus.
 */
const SCAMS: [string, string][] = [
  ['bank impersonation', 'Dear customer, your bank account will be suspended today. Verify at http://bank-verify.example.top'],
  ['account takeover', 'Sorry, I sent a code to your phone by mistake. Please send me the code.'],
  ['delivery fee', 'Your parcel is waiting. Pay the delivery fee of Rs. 250 today or it will be returned.'],
  ['job and advance fee', 'Part time online job, earn Rs 5000 per day. Pay a registration fee to start.'],
  ['social media impersonation', 'This is my new number. I need money urgently, please send me Rs 20000.'],
  ['investment or loan', 'Guaranteed returns! Double your money in one month. Deposit the amount today.'],
  ['marketplace redirection', 'Our account number has changed. Transfer the advance to the new account today.'],
  ['remote access', 'Install AnyDesk now so our officer can fix your account.'],
  ['family emergency', 'Amma, I am in hospital. Send money now and do not tell anyone.'],
  ['Singlish', 'Ikmanin salli evanna, kawatawath kiyanna epa.'],
  ['Tanglish', 'Seekiram panam anuppunga.'],
  ['Sinhala', 'හදිසියි. දැන්ම මුදල් එවන්න.'],
  ['Tamil', 'அவசரம். உடனே பணம் அனுப்பவும்.'],
];

const ORDINARY = [
  'Are we still meeting for lunch on Friday?',
  'Your appointment is confirmed for 10 am. Reply if you need to change it.',
  'Your bank will never ask you to share your OTP with anyone.',
  'Thanks, I received the parcel this morning.',
  'The meeting notes are attached. Please read them before Monday.',
];

const warned = (text: string) => ['suspicious', 'high', 'critical'].includes(analyse({ kind: 'text', text }, false).band);

describe('Sri Lanka launch scenarios', () => {
  it.each(SCAMS)('warns about %s', (_, text) => expect(warned(text)).toBe(true));
  it.each(ORDINARY)('stays quiet for: %s', (text) => expect(warned(text)).toBe(false));
});
