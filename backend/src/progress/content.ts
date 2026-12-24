import { readFileSync } from 'fs';
import { join } from 'path';
import { Language, Text } from '../common/i18n';

export interface GuideDefinition {
  id: string;
  title: Text;
  steps: Text[];
}

export interface LessonDefinition {
  id: string;
  title: Text;
  scenario: Text;
  explanation: Text;
  question: Text;
  options: Text[];
  answer: number;
}

const load = <T>(name: string): T[] => JSON.parse(readFileSync(join(process.cwd(), 'content', name), 'utf8'));

export const GUIDES = load<GuideDefinition>('recovery.json');
export const LESSONS = load<LessonDefinition>('lessons.json');

export const findGuide = (id: string) => GUIDES.find((g) => g.id === id);

export const guidesView = (language: Language) =>
  GUIDES.map((g) => ({ id: g.id, title: g.title[language], steps: g.steps.map((s) => s[language]) }));

export const lessonsView = (language: Language) =>
  LESSONS.map((l) => ({
    id: l.id,
    title: l.title[language],
    scenario: l.scenario[language],
    explanation: l.explanation[language],
    question: l.question[language],
    options: l.options.map((o) => o[language]),
    answer: l.answer,
  }));
