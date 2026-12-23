export const LANGUAGES = ['en', 'si', 'ta'] as const;
export type Language = (typeof LANGUAGES)[number];

/** Sinhala and Tamil are drafts until a native-language reviewer approves them (spec 20.2). */
export type Text = Record<Language, string>;

export const t = (en: string, si: string, ta: string): Text => ({ en, si, ta });

export const toLanguage = (value: unknown): Language =>
  LANGUAGES.includes(value as Language) ? (value as Language) : 'en';
