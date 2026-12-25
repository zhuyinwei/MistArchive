import { describe, it, expect } from '@ohos/hypium';
import { EventCardState, GameState } from '../../../main/ets/models/GameModels';
import { ENDINGS, EVENTS, SCENES, TOTAL_CLUES, TOTAL_EVENTS, TOTAL_SCENES } from '../../../main/ets/data/StoryData';
import {
  canOpenFinalJudgment, createNewGame, decodeState, encodeState, getAvailableChoices, getEventBody,
  getEventCardState, getMissingClueCount, getProgressPercent, hasCompletedEvent, resolveChoice, submitJudgment
} from '../../../main/ets/engine/GameEngine';

function take(state: GameState, eventId: string, choiceId: string): GameState {
  const result = resolveChoice(state, eventId, choiceId);
  expect(result.ok).assertTrue();
  return result.state;
}

function afterBriefing(): GameState {
  return take(createNewGame(1000), 'e01', 'accept');
}

function strongPath(): GameState {
  let state: GameState = afterBriefing();
  state = take(state, 'e02', 'inspect_lock');
  state = take(state, 'e03', 'chat_guard');
  state = take(state, 'e03', 'check_monitor');
  state = take(state, 'e04', 'check_toolbox');
  state = take(state, 'e05', 'help_shelf');
  state = take(state, 'e06', 'check_register');
  state = take(state, 'e07', 'pull_special');
  state = take(state, 'e08', 'look_photos');
  state = take(state, 'e09', 'check_box');
  state = take(state, 'e10', 'read_last');
  state = take(state, 'e11', 'show_box');
  state = take(state, 'e12', 'build_timeline');
  return state;
}

function fourCluePathBeforeTimeline(): GameState {
  let state: GameState = afterBriefing();
  state = take(state, 'e02', 'inspect_lock');
  state = take(state, 'e03', 'check_monitor');
  state = take(state, 'e04', 'apologize_guard');
  state = take(state, 'e04', 'check_toolbox');
  state = take(state, 'e05', 'show_badge');
  state = take(state, 'e06', 'check_register');
  state = take(state, 'e08', 'look_photos');
  state = take(state, 'e11', 'ask_recording');
  return state;
}

export default function gameEngineTest() {
  describe('GameEngine', () => {
    it('normal_01_full_chain_reaches_dawn', 0, () => {
      const state: GameState = strongPath();
      expect(state.clues.length).assertEqual(TOTAL_CLUES);
      expect(state.clues.length).assertEqual(6);
      expect(hasCompletedEvent(state, 'e09')).assertTrue();
      expect(canOpenFinalJudgment(state)).assertTrue();
      expect(getMissingClueCount(state)).assertEqual(0);
      expect(getProgressPercent(state)).assertEqual(100);
      const result = submitJudgment(state, 'suhe', 'expose', 'open');
      expect(result.ok).assertTrue();
      expect(result.endingId).assertEqual('dawn');
      expect(result.state.stage).assertEqual(4);
    });

    it('normal_02_non_completing_action_keeps_event_open', 0, () => {
      let state: GameState = afterBriefing();
      const before: EventCardState = getEventCardState(state, EVENTS[1]);
      expect(before.status).assertEqual('available');
      state = take(state, 'e02', 'walk_around');
      expect(hasCompletedEvent(state, 'e02')).assertFalse();
      expect(getAvailableChoices(state, 'e02').length).assertEqual(1);
      expect(getAvailableChoices(state, 'e02')[0].id).assertEqual('inspect_lock');
      state = take(state, 'e02', 'inspect_lock');
      expect(hasCompletedEvent(state, 'e02')).assertTrue();
      expect(state.clues.length).assertEqual(1);
    });

    it('normal_03_choice_changes_later_event_and_availability', 0, () => {
      let state: GameState = afterBriefing();
      state = take(state, 'e02', 'inspect_lock');
      state = take(state, 'e03', 'check_monitor');
      const pressed: EventCardState = getEventCardState(state, EVENTS[3]);
      expect(pressed.status).assertEqual('available');
      expect(getEventBody(state, EVENTS[3]).includes('抱着胳膊')).assertTrue();
      let choices = getAvailableChoices(state, 'e04');
      let hasToolbox: boolean = false;
      for (let i = 0; i < choices.length; i++) {
        if (choices[i].id === 'check_toolbox') {
          hasToolbox = true;
        }
      }
      expect(hasToolbox).assertFalse();
      state = take(state, 'e04', 'apologize_guard');
      const calm: EventCardState = getEventCardState(state, EVENTS[3]);
      expect(calm.status).assertEqual('available');
      expect(getEventBody(state, EVENTS[3]).includes('主动打开工具柜')).assertTrue();
      choices = getAvailableChoices(state, 'e04');
      hasToolbox = false;
      for (let i = 0; i < choices.length; i++) {
        if (choices[i].id === 'check_toolbox') {
          hasToolbox = true;
        }
      }
      expect(hasToolbox).assertTrue();
    });

    it('boundary_01_four_clues_can_judge_but_fog', 0, () => {
      let state: GameState = fourCluePathBeforeTimeline();
      expect(state.clues.length).assertEqual(4);
      expect(state.stage).assertEqual(2);
      expect(canOpenFinalJudgment(state)).assertFalse();
      const early = submitJudgment(state, 'suhe', 'expose', 'open');
      expect(early.ok).assertFalse();
      state = take(state, 'e12', 'build_timeline');
      expect(canOpenFinalJudgment(state)).assertTrue();
      expect(state.stage).assertEqual(3);
      const result = submitJudgment(state, 'suhe', 'expose', 'open');
      expect(result.ok).assertTrue();
      expect(result.endingId).assertEqual('fog');
      expect(result.state.stage).assertEqual(4);
    });

    it('boundary_02_complete_clues_but_wrong_disposal_is_fog', 0, () => {
      const state: GameState = strongPath();
      const hidden = submitJudgment(state, 'suhe', 'expose', 'hide');
      expect(hidden.ok).assertTrue();
      expect(hidden.endingId).assertEqual('fog');
      const wrongSuspect = submitJudgment(state, 'cheng', 'expose', 'open');
      expect(wrongSuspect.endingId).assertEqual('fog');
    });

    it('exception_01_locked_event_cannot_resolve_or_mutate', 0, () => {
      const state: GameState = fourCluePathBeforeTimeline();
      const locked: EventCardState = getEventCardState(state, EVENTS[8]);
      expect(locked.status).assertEqual('locked');
      const before: string = encodeState(state);
      const result = resolveChoice(state, 'e09', 'check_box');
      expect(result.ok).assertFalse();
      expect(result.message).assertEqual('当前线索不足以调查该事件');
      expect(encodeState(state)).assertEqual(before);
      expect(result.state.clues.length).assertEqual(state.clues.length);
    });

    it('exception_02_invalid_ids_and_repeat_choice_fail', 0, () => {
      const state: GameState = afterBriefing();
      const turns: number = state.turns;
      expect(resolveChoice(state, 'missing', 'x').ok).assertFalse();
      expect(resolveChoice(state, 'e02', 'missing').ok).assertFalse();
      const repeated = resolveChoice(state, 'e01', 'accept');
      expect(repeated.ok).assertFalse();
      expect(repeated.state.turns).assertEqual(turns);
      expect(repeated.state.clues.length).assertEqual(0);
    });

    it('boundary_03_invalid_final_option_rejected', 0, () => {
      const state: GameState = strongPath();
      const bad = submitJudgment(state, 'nobody', 'expose', 'open');
      expect(bad.ok).assertFalse();
      expect(bad.message).assertEqual('最终判断的选项不完整或无效');
      expect(state.endingId).assertEqual('');
    });

    it('state_01_stage_and_progress_follow_rules', 0, () => {
      let state: GameState = createNewGame(1000);
      expect(state.stage).assertEqual(0);
      expect(getProgressPercent(state)).assertEqual(0);
      state = take(state, 'e01', 'accept');
      expect(state.stage).assertEqual(1);
      state = take(state, 'e02', 'inspect_lock');
      state = take(state, 'e03', 'check_monitor');
      state = take(state, 'e04', 'apologize_guard');
      state = take(state, 'e04', 'check_toolbox');
      expect(state.clues.length).assertEqual(3);
      expect(state.stage).assertEqual(1);
      state = take(state, 'e05', 'show_badge');
      state = take(state, 'e06', 'check_register');
      expect(state.clues.length).assertEqual(4);
      expect(state.stage).assertEqual(2);
      expect(getProgressPercent(state)).assertEqual(67);
    });

    it('save_01_codec_round_trip_and_corruption', 0, () => {
      const state: GameState = strongPath();
      const raw: string = encodeState(state);
      const loaded: GameState = decodeState(raw);
      expect(loaded.caseId).assertEqual(state.caseId);
      expect(loaded.turns).assertEqual(state.turns);
      expect(loaded.clues.length).assertEqual(6);
      expect(hasCompletedEvent(loaded, 'e12')).assertTrue();
      expect(getEventBody(loaded, EVENTS[11]).includes('六条线索')).assertTrue();
      expect(() => decodeState('')).assertThrowError('存档内容为空');
      expect(() => decodeState('{broken json')).assertThrowError('存档格式损坏，无法解析');
    });

    it('data_01_story_scale_matches_design', 0, () => {
      expect(SCENES.length).assertEqual(TOTAL_SCENES);
      expect(EVENTS.length).assertEqual(TOTAL_EVENTS);
      expect(ENDINGS.length).assertEqual(2);
      expect(SCENES.length).assertEqual(3);
      expect(EVENTS.length).assertEqual(12);
      expect(TOTAL_CLUES).assertEqual(6);
    });
  });
}
