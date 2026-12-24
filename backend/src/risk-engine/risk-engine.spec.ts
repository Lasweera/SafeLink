import { LANGUAGES } from '../common/i18n';
import { ACTIONS, findProtocol, Protocol, PROTOCOLS } from '../protocols/protocols';
import { evaluate, explain } from './risk-engine';

const protocol = (action: string) => findProtocol(action)!;

/** Every complete combination of answers for a protocol. */
const combinations = (p: Protocol): Record<string, string>[] =>
  p.questions.reduce<Record<string, string>[]>(
    (all, q) => all.flatMap((a) => q.options.map((o) => ({ ...a, [q.id]: o.id }))),
    [{}],
  );

describe('protocols', () => {
  it('covers every action, six everyday and one for businesses, with text in every language', () => {
    expect(PROTOCOLS.map((p) => p.action)).toEqual([...ACTIONS]);
    for (const p of PROTOCOLS) {
      const texts = [p.title, ...p.questions.flatMap((q) => [q.text, ...q.options.map((o) => o.label)])];
      for (const text of texts) for (const l of LANGUAGES) expect(text[l]).toBeTruthy();
      expect(new Set(p.questions.map((q) => q.id)).size).toBe(p.questions.length);
    }
  });
});

describe('risk engine', () => {
  it('never downgrades an OTP/PIN/password request, whatever else is answered', () => {
    for (const p of PROTOCOLS) {
      for (const answers of combinations(p)) {
        const result = evaluate(p, answers);
        if (result.signals.includes('code_disclosure') || result.signals.includes('coercive_remote_access')) {
          expect(result.band).toBe('critical');
        }
      }
    }
  });

  it('stays critical for a code request that was "independently confirmed"', () => {
    const result = evaluate(protocol('share_code'), {
      code_type: 'secret', initiator: 'me', urgency: 'no', verification: 'confirmed',
    });
    expect(result.band).toBe('critical');
  });

  it('reports no major signs for a benign, fully answered payment', () => {
    const result = evaluate(protocol('send_money'), {
      initiator: 'me', urgency: 'no', secrecy: 'no', details_changed: 'no', asked_for_code: 'no', verification: 'confirmed',
    });
    expect(result).toMatchObject({ band: 'no_major_signs', score: 0, incomplete: false });
  });

  it('flags a pressured payment to changed details', () => {
    const result = evaluate(protocol('send_money'), {
      initiator: 'them', urgency: 'yes', secrecy: 'no', details_changed: 'yes', asked_for_code: 'no', verification: 'no',
    });
    expect(result.band).toBe('critical');
  });

  it('abstains instead of reassuring when little is known', () => {
    expect(evaluate(protocol('send_money'), {}).band).toBe('unable_to_assess');
  });

  it('explains every result with a next step, in every language', () => {
    for (const p of PROTOCOLS) {
      for (const answers of combinations(p)) {
        const result = evaluate(p, answers);
        for (const l of LANGUAGES) {
          const view = explain(result, l);
          expect(view.immediateAction && view.verification && view.label).toBeTruthy();
          if (result.band !== 'no_major_signs' && result.band !== 'unable_to_assess') {
            expect(view.reasons.length).toBeGreaterThan(0);
          }
        }
      }
    }
  });
});
