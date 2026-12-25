import { analyse } from './analyse';
import { parseLink } from './detectors';
import { imitatesOfficial } from './lookalike';

const domains = ['combank.lk', 'boc.lk', 'slpost.gov.lk'];

describe('look-alike domains', () => {
  it.each(['combank-login.com', 'c0mbank.lk', 'combnak.lk', 'combankk.lk', 'combank.xyz', 'secure.boc.verify.top', 'slpost-fee.info', 'mycombankonline.net'])(
    'flags %s',
    (host) => expect(imitatesOfficial(host, domains)).toBe(true),
  );

  it.each(['combank.lk', 'www.combank.lk', 'online.combank.lk', 'slpost.gov.lk', 'bop.lk', 'bocchi.com', 'example.com', 'company.lk'])(
    'leaves %s alone',
    (host) => expect(imitatesOfficial(host, domains)).toBe(false),
  );

  it('adds a finding without calling the link confirmed', () => {
    const result = analyse({ kind: 'url', link: parseLink('https://combank-login.com')! }, false);
    expect(result.findings).toContain('lookalike_domain');
    expect(result.band).toBe('high');
  });
});
