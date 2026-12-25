export interface ClueDef {
  id: string;
  name: string;
  tag: string;
  icon: string;
  summary: string;
  detail: string;
  source: string;
}

export interface SceneDef {
  id: string;
  name: string;
  subtitle: string;
  icon: string;
  accent: string;
  description: string;
  unlockHint: string;
  requiresEvents: string[];
  requiresClues: string[];
  requiresFlags: string[];
}

export interface BodyVariant {
  requiresClues: string[];
  requiresFlags: string[];
  forbiddenFlags: string[];
  text: string;
}

export interface ChoiceDef {
  id: string;
  label: string;
  result: string;
  addClueId: string;
  setFlags: string[];
  requiresClues: string[];
  requiresFlags: string[];
  forbiddenFlags: string[];
  completesEvent: boolean;
}

export interface EventDef {
  id: string;
  sceneId: string;
  sequence: number;
  title: string;
  kicker: string;
  icon: string;
  body: string;
  bodyVariants: BodyVariant[];
  lockHint: string;
  requiresEvents: string[];
  requiresClues: string[];
  requiresFlags: string[];
  minClues: number;
  choices: ChoiceDef[];
}

export interface EndingDef {
  id: string;
  code: string;
  label: string;
  title: string;
  subtitle: string;
  narrative: string;
  closing: string;
}

export interface JudgmentOption {
  id: string;
  label: string;
  hint: string;
}

export interface GameState {
  caseId: string;
  version: number;
  startedAt: number;
  savedAt: number;
  stage: number;
  turns: number;
  clues: string[];
  completedEvents: string[];
  usedChoices: string[];
  flags: string[];
  activeScene: string;
  endingId: string;
  suspectId: string;
  motiveId: string;
  actionId: string;
}

export interface ChoiceResolution {
  ok: boolean;
  message: string;
  state: GameState;
  gainedClueId: string;
}

export interface FinalResult {
  ok: boolean;
  message: string;
  state: GameState;
  endingId: string;
}

export interface SceneCardState {
  unlocked: boolean;
  hint: string;
}

export interface EventCardState {
  status: string;
  hint: string;
}
