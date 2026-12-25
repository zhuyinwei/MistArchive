import {
  BodyVariant, ChoiceDef, ChoiceResolution, ClueDef, EndingDef, EventCardState, EventDef, FinalResult,
  GameState, SceneCardState, SceneDef
} from '../models/GameModels';
import {
  ALL_CLUE_IDS, CLUES, DAWN_ACTION, DAWN_MOTIVE, DAWN_SUSPECT, ENDINGS, EVENTS, SCENES,
  STORY_CASE_ID, STORY_VERSION
} from '../data/StoryData';

function contains(values: string[], target: string): boolean {
  return values.indexOf(target) >= 0;
}

function copyStrings(source: string[]): string[] {
  const copy: string[] = [];
  for (let i = 0; i < source.length; i++) {
    copy.push(source[i]);
  }
  return copy;
}

export function hasClue(state: GameState, clueId: string): boolean {
  return contains(state.clues, clueId);
}

export function hasFlag(state: GameState, flag: string): boolean {
  return contains(state.flags, flag);
}

export function hasCompletedEvent(state: GameState, eventId: string): boolean {
  return contains(state.completedEvents, eventId);
}

export function findClue(clueId: string): ClueDef | undefined {
  for (let i = 0; i < CLUES.length; i++) {
    if (CLUES[i].id === clueId) {
      return CLUES[i];
    }
  }
  return undefined;
}

export function findScene(sceneId: string): SceneDef | undefined {
  for (let i = 0; i < SCENES.length; i++) {
    if (SCENES[i].id === sceneId) {
      return SCENES[i];
    }
  }
  return undefined;
}

export function findEvent(eventId: string): EventDef | undefined {
  for (let i = 0; i < EVENTS.length; i++) {
    if (EVENTS[i].id === eventId) {
      return EVENTS[i];
    }
  }
  return undefined;
}

export function findEnding(endingId: string): EndingDef | undefined {
  for (let i = 0; i < ENDINGS.length; i++) {
    if (ENDINGS[i].id === endingId) {
      return ENDINGS[i];
    }
  }
  return undefined;
}

export function findClueName(clueId: string): string {
  const clue: ClueDef | undefined = findClue(clueId);
  return clue === undefined ? '未知线索' : clue.name;
}

export function findEventTitle(eventId: string): string {
  const event: EventDef | undefined = findEvent(eventId);
  return event === undefined ? '未知事件' : event.title;
}

export function cloneState(state: GameState): GameState {
  return {
    caseId: state.caseId,
    version: state.version,
    startedAt: state.startedAt,
    savedAt: state.savedAt,
    stage: state.stage,
    turns: state.turns,
    clues: copyStrings(state.clues),
    completedEvents: copyStrings(state.completedEvents),
    usedChoices: copyStrings(state.usedChoices),
    flags: copyStrings(state.flags),
    activeScene: state.activeScene,
    endingId: state.endingId,
    suspectId: state.suspectId,
    motiveId: state.motiveId,
    actionId: state.actionId
  };
}

export function createNewGame(now: number = Date.now()): GameState {
  return {
    caseId: STORY_CASE_ID,
    version: STORY_VERSION,
    startedAt: now,
    savedAt: now,
    stage: 0,
    turns: 0,
    clues: [],
    completedEvents: [],
    usedChoices: [],
    flags: [],
    activeScene: 's_hall',
    endingId: '',
    suspectId: '',
    motiveId: '',
    actionId: ''
  };
}

export function getStageName(stage: number): string {
  if (stage <= 0) {
    return '接受调查';
  }
  if (stage === 1) {
    return '现场搜证';
  }
  if (stage === 2) {
    return '线索比对';
  }
  if (stage === 3) {
    return '最终判断';
  }
  return '结局';
}

export function computeStage(state: GameState): number {
  if (state.endingId.length > 0) {
    return 4;
  }
  if (hasCompletedEvent(state, 'e12')) {
    return 3;
  }
  if (state.clues.length >= 4) {
    return 2;
  }
  if (hasCompletedEvent(state, 'e01')) {
    return 1;
  }
  return 0;
}

export function getProgressPercent(state: GameState): number {
  return Math.round(state.clues.length * 100 / ALL_CLUE_IDS.length);
}

export function getSceneCardState(state: GameState, scene: SceneDef): SceneCardState {
  let unlocked: boolean = true;
  for (let i = 0; i < scene.requiresEvents.length; i++) {
    if (!hasCompletedEvent(state, scene.requiresEvents[i])) {
      unlocked = false;
    }
  }
  for (let i = 0; i < scene.requiresClues.length; i++) {
    if (!hasClue(state, scene.requiresClues[i])) {
      unlocked = false;
    }
  }
  for (let i = 0; i < scene.requiresFlags.length; i++) {
    if (!hasFlag(state, scene.requiresFlags[i])) {
      unlocked = false;
    }
  }
  return { unlocked: unlocked, hint: unlocked ? '' : scene.unlockHint };
}

function meetsEventRequirements(state: GameState, event: EventDef): boolean {
  for (let i = 0; i < event.requiresEvents.length; i++) {
    if (!hasCompletedEvent(state, event.requiresEvents[i])) {
      return false;
    }
  }
  for (let i = 0; i < event.requiresClues.length; i++) {
    if (!hasClue(state, event.requiresClues[i])) {
      return false;
    }
  }
  for (let i = 0; i < event.requiresFlags.length; i++) {
    if (!hasFlag(state, event.requiresFlags[i])) {
      return false;
    }
  }
  return state.clues.length >= event.minClues;
}

export function getEventCardState(state: GameState, event: EventDef): EventCardState {
  if (hasCompletedEvent(state, event.id)) {
    return { status: 'completed', hint: '' };
  }
  if (!meetsEventRequirements(state, event)) {
    return { status: 'locked', hint: event.lockHint };
  }
  return { status: 'available', hint: '' };
}

export function getEventBody(state: GameState, event: EventDef): string {
  for (let i = 0; i < event.bodyVariants.length; i++) {
    const variant: BodyVariant = event.bodyVariants[i];
    let matched: boolean = true;
    for (let j = 0; j < variant.requiresClues.length; j++) {
      if (!hasClue(state, variant.requiresClues[j])) {
        matched = false;
      }
    }
    for (let j = 0; j < variant.requiresFlags.length; j++) {
      if (!hasFlag(state, variant.requiresFlags[j])) {
        matched = false;
      }
    }
    for (let j = 0; j < variant.forbiddenFlags.length; j++) {
      if (hasFlag(state, variant.forbiddenFlags[j])) {
        matched = false;
      }
    }
    if (matched) {
      return variant.text;
    }
  }
  return event.body;
}

function choiceAllowed(state: GameState, choice: ChoiceDef): boolean {
  if (contains(state.usedChoices, choice.id)) {
    return false;
  }
  for (let i = 0; i < choice.requiresClues.length; i++) {
    if (!hasClue(state, choice.requiresClues[i])) {
      return false;
    }
  }
  for (let i = 0; i < choice.requiresFlags.length; i++) {
    if (!hasFlag(state, choice.requiresFlags[i])) {
      return false;
    }
  }
  for (let i = 0; i < choice.forbiddenFlags.length; i++) {
    if (hasFlag(state, choice.forbiddenFlags[i])) {
      return false;
    }
  }
  return true;
}

export function getAvailableChoices(state: GameState, eventId: string): ChoiceDef[] {
  const event: EventDef | undefined = findEvent(eventId);
  const result: ChoiceDef[] = [];
  if (event === undefined || hasCompletedEvent(state, eventId) || !meetsEventRequirements(state, event)) {
    return result;
  }
  for (let i = 0; i < event.choices.length; i++) {
    const choice: ChoiceDef = event.choices[i];
    if (choiceAllowed(state, choice)) {
      result.push(choice);
    }
  }
  return result;
}

export function resolveChoice(state: GameState, eventId: string, choiceId: string): ChoiceResolution {
  const current: GameState = cloneState(state);
  const event: EventDef | undefined = findEvent(eventId);
  if (event === undefined) {
    return { ok: false, message: '未找到该事件', state: current, gainedClueId: '' };
  }
  if (hasCompletedEvent(current, eventId)) {
    return { ok: false, message: '该事件已调查完成', state: current, gainedClueId: '' };
  }
  if (!meetsEventRequirements(current, event)) {
    return { ok: false, message: '当前线索不足以调查该事件', state: current, gainedClueId: '' };
  }
  let found: ChoiceDef | undefined = undefined;
  for (let i = 0; i < event.choices.length; i++) {
    if (event.choices[i].id === choiceId) {
      found = event.choices[i];
      break;
    }
  }
  if (found === undefined) {
    return { ok: false, message: '未找到该行动选项', state: current, gainedClueId: '' };
  }
  if (!choiceAllowed(current, found)) {
    return { ok: false, message: '该行动当前不可用或已经执行', state: current, gainedClueId: '' };
  }
  current.usedChoices.push(choiceId);
  let gainedClueId: string = '';
  if (found.addClueId.length > 0 && !hasClue(current, found.addClueId)) {
    current.clues.push(found.addClueId);
    gainedClueId = found.addClueId;
  }
  for (let i = 0; i < found.setFlags.length; i++) {
    if (!hasFlag(current, found.setFlags[i])) {
      current.flags.push(found.setFlags[i]);
    }
  }
  if (found.completesEvent && !hasCompletedEvent(current, eventId)) {
    current.completedEvents.push(eventId);
  }
  current.turns += 1;
  current.stage = computeStage(current);
  return { ok: true, message: found.result, state: current, gainedClueId: gainedClueId };
}

export function canOpenFinalJudgment(state: GameState): boolean {
  return hasCompletedEvent(state, 'e12') && state.endingId.length === 0;
}

export function allCluesCollected(state: GameState): boolean {
  for (let i = 0; i < ALL_CLUE_IDS.length; i++) {
    if (!hasClue(state, ALL_CLUE_IDS[i])) {
      return false;
    }
  }
  return true;
}

export function getMissingClueCount(state: GameState): number {
  return ALL_CLUE_IDS.length - state.clues.length;
}

function optionValid(options: string[], id: string): boolean {
  return contains(options, id);
}

export function submitJudgment(state: GameState, suspectId: string, motiveId: string, actionId: string): FinalResult {
  const current: GameState = cloneState(state);
  if (current.endingId.length > 0) {
    return { ok: false, message: '案件已经结案，请重新开始调查', state: current, endingId: current.endingId };
  }
  if (!canOpenFinalJudgment(current)) {
    return { ok: false, message: '尚未完成时间线复盘，暂时不能提交最终判断', state: current, endingId: '' };
  }
  if (!optionValid(['suhe', 'cheng', 'gu', 'lin'], suspectId) ||
    !optionValid(['expose', 'sell', 'grudge', 'mistake'], motiveId) ||
    !optionValid(['open', 'private', 'hide'], actionId)) {
    return { ok: false, message: '最终判断的选项不完整或无效', state: current, endingId: '' };
  }
  current.suspectId = suspectId;
  current.motiveId = motiveId;
  current.actionId = actionId;
  const isDawn: boolean = allCluesCollected(current) &&
    suspectId === DAWN_SUSPECT && motiveId === DAWN_MOTIVE && actionId === DAWN_ACTION;
  current.endingId = isDawn ? 'dawn' : 'fog';
  current.stage = 4;
  return {
    ok: true,
    message: isDawn ? '证据链闭合，晨雾散去。' : '调查记录被归入案卷，雾仍未散。',
    state: current,
    endingId: current.endingId
  };
}

export function encodeState(state: GameState): string {
  return JSON.stringify(state);
}

export function decodeState(raw: string): GameState {
  if (raw.trim().length === 0) {
    throw new Error('存档内容为空');
  }
  let parsed: GameState;
  try {
    parsed = JSON.parse(raw) as GameState;
  } catch (error) {
    throw new Error('存档格式损坏，无法解析');
  }
  if (parsed === null || parsed === undefined) {
    throw new Error('存档内容为空');
  }
  if (parsed.caseId !== STORY_CASE_ID) {
    throw new Error('存档不属于当前案件');
  }
  if (parsed.version !== STORY_VERSION) {
    throw new Error('存档版本不匹配');
  }
  if (!Array.isArray(parsed.clues) || !Array.isArray(parsed.completedEvents) ||
    !Array.isArray(parsed.usedChoices) || !Array.isArray(parsed.flags)) {
    throw new Error('存档数据结构不完整');
  }
  return parsed;
}

export function getEndingSummary(endingId: string): string {
  const ending: EndingDef | undefined = findEnding(endingId);
  return ending === undefined ? '' : ending.closing;
}
