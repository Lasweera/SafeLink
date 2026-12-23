import { inspectText } from './detectors';
import { analyse } from './analyse';
import { extractLinks, parseLink } from './detectors';

const text = (value: string) => analyse({ kind: 'text', text: value }, false);
const url = (value: string) => analyse({ kind: 'url', link: parseLink(value)! }, false);

// A starter corpus, not a measure of real-world accuracy.
describe('message analysis', () => {
  it.each([
    'Please send me the OTP you just received.',
    'Do not tell anyone. Send me your PIN now',
    'Sir your account will be blocked today, reply with your password',
    'ඔබට ලැබුණු OTP එක මට එවන්න',
    'உங்கள் OTP ஐ எனக்கு அனுப்புங்கள்',
    'OTP eka mata evanna ikmanin',
    'Plea\u200bse share your O\u200bTP with our officer',
  ])('treats a request for a code as critical: %s', (message) => {
    expect(text(message).findings).toContain('code_request');
    expect(text(message).band).toBe('critical');
  });

  it.each([
    'Your OTP is 4821. Do not share it with anyone.',
    'We will never ask you for your password.',
    'ඔබේ OTP කේතය කිසිවෙකුට නොකියන්න.',
    'உங்கள் OTP ஐ யாரிடமும் பகிர வேண்டாம்.',
    'Are we still meeting for lunch on Friday afternoon?',
  ])('does not treat a warning or ordinary message as a request: %s', (message) => {
    expect(text(message).findings).not.toContain('code_request');
    expect(text(message).band).toBe('no_major_signs');
  });

  it('flags a parcel fee with a shortened link', () => {
    const result = text('Your parcel is held. Pay the delivery fee immediately: bit.ly/abc12');
    expect(result.findings).toEqual(expect.arrayContaining(['payment_request', 'urgency', 'shortened_link']));
    expect(result.band).toBe('critical');
  });

  it('abstains on text it cannot read', () => {
    expect(text('hi').band).toBe('unable_to_assess');
    expect(text('这是一条用其他语言写的很长的消息内容').band).toBe('unable_to_assess');
  });
});

describe('link analysis', () => {
  it.each([
    ['http://192.168.4.7/login', 'numeric_address'],
    ['https://mybank.lk@evil.example.com/', 'disguised_link'],
    ['https://bаnk.com', 'disguised_link'], // Cyrillic "а"
    ['https://example.com/update.apk', 'app_download'],
    ['bit.ly/xyz', 'shortened_link'],
  ])('inspects %s', (link, finding) => {
    expect(url(link).findings).toContain(finding);
  });

  it('reports nothing for an ordinary link and a match for a listed one', () => {
    expect(url('https://www.cbsl.gov.lk/').band).toBe('no_major_signs');
    expect(analyse({ kind: 'url', link: parseLink('https://example.com')! }, true).band).toBe('high');
  });

  it('accepts only web links and ignores email addresses', () => {
    expect(parseLink('file:///etc/passwd')).toBeNull();
    expect(parseLink('javascript:alert(1)')).toBeNull();
    expect(extractLinks('Write to nimal@example.com today')).toEqual([]);
  });
});

describe('delivery-fee pressure and requests for details', () => {
  const found = (text: string) => inspectText(text);

  it('flags them', () => {
    expect(found('Your parcel is held. Pay the delivery fee today.')).toEqual(expect.arrayContaining(['urgency', 'payment_request']));
    expect(found('Final notice: your electricity will be disconnected.')).toContain('urgency');
    expect(found('Please enter your card details to release the package.')).toContain('details_request');
    expect(found('Send a copy of your NIC and bank details.')).toContain('details_request');
  });

  it('leaves ordinary messages and warnings alone', () => {
    for (const text of [
      'See you today at the office for lunch.',
      'Never share your card details with anyone.',
      'We will never ask you to send your bank details.',
      'We will never ask you to share your OTP.',
      'Your monthly statement is ready to view in the app.',
    ]) {
      expect(found(text)).toEqual([]);
    }
  });
});
