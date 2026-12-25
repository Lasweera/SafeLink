import { isEmail, ValidateBy } from 'class-validator';
import { Transform } from 'class-transformer';
import { applyDecorators } from '@nestjs/common';

/** Sri Lankan mobile numbers, stored as +947XXXXXXXX. */
const PHONE = /^\+947\d{8}$/;

export const isPhone = (address: string) => PHONE.test(address);

/** One spelling for each email address or mobile number. */
export function tidyAddress(value: unknown): unknown {
  if (typeof value !== 'string') return value;
  const text = value.trim();
  if (text.includes('@')) return text.toLowerCase();
  const digits = text.replace(/[\s()-]/g, '');
  return /^07\d{8}$/.test(digits) ? `+94${digits.slice(1)}` : digits;
}

/** The sign-in address: an email address or a mobile number. */
export const IsAddress = () =>
  applyDecorators(
    Transform(({ value }) => tidyAddress(value)),
    ValidateBy({
      name: 'isAddress',
      validator: {
        validate: (v: unknown) => typeof v === 'string' && v.length <= 254 && (isEmail(v) || isPhone(v)),
        defaultMessage: () => 'Enter an email address or a Sri Lankan mobile number',
      },
    }),
  ) as PropertyDecorator;
