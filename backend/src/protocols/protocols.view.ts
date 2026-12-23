import { Language } from '../common/i18n';
import { PROTOCOL_VERSION, PROTOCOLS } from './protocols';

/** Public form of the protocols. Signals and weights stay on the server. */
export const protocolsView = (language: Language) => ({
  version: PROTOCOL_VERSION,
  protocols: PROTOCOLS.map((p) => ({
    action: p.action,
    title: p.title[language],
    questions: p.questions.map((q) => ({
      id: q.id,
      text: q.text[language],
      options: q.options.map((o) => ({ id: o.id, label: o.label[language] })),
    })),
  })),
});
