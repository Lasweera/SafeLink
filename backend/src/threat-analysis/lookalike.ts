import { readFileSync } from 'fs';
import { resolve } from 'path';

/** Replace the file, or point OFFICIAL_DOMAINS_FILE at another one. */
function load(): string[] {
  const file = process.env.OFFICIAL_DOMAINS_FILE || resolve(__dirname, '../../data/official-domains.json');
  return (JSON.parse(readFileSync(file, 'utf8')) as { domains: string[] }).domains.map((d) => d.toLowerCase());
}

let official: string[] | undefined;

/** Characters and pairs that are easy to mistake for one another. */
const plain = (label: string) => label.replace(/0/g, 'o').replace(/1/g, 'l').replace(/rn/g, 'm').replace(/vv/g, 'w');

/** One letter added, missing, changed or swapped with its neighbour. */
function oneEditApart(a: string, b: string): boolean {
  if (a === b || Math.abs(a.length - b.length) > 1) return false;
  let i = 0;
  while (i < a.length && a[i] === b[i]) i++;
  if (a.length !== b.length) {
    const [long, short] = a.length > b.length ? [a, b] : [b, a];
    return long.slice(i + 1) === short.slice(i);
  }
  const swapped = a[i] === b[i + 1] && a[i + 1] === b[i] && a.slice(i + 2) === b.slice(i + 2);
  return swapped || a.slice(i + 1) === b.slice(i + 1);
}

/** A listed address or a name under one. */
export const isOfficial = (host: string, domains = (official ??= load())) =>
  domains.some((d) => host === d || host.endsWith(`.${d}`));

/**
 * Whether a host name imitates a listed one. Short names (under five letters) are only matched
 * when spelled exactly, because one letter's difference is usually another, unrelated name.
 */
export function imitatesOfficial(hostname: string, domains = (official ??= load())): boolean {
  const host = hostname.toLowerCase().replace(/^www\./, '');
  if (isOfficial(host, domains)) return false;
  const words = host.split(/[.-]/);
  return domains.some((domain) => {
    const brand = domain.split('.')[0];
    return words.some((word) => {
      if (word === brand) return true;
      if (plain(word) === plain(brand)) return true;
      if (brand.length < 5) return false;
      return oneEditApart(word, brand) || (word.length > brand.length && word.includes(brand));
    });
  });
}
