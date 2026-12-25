import common from '@ohos.app.ability.common';
import { promptAction } from '@kit.ArkUI';
import {
  ChoiceDef, ChoiceResolution, ClueDef, EndingDef, EventCardState, EventDef, FinalResult, GameState,
  JudgmentOption, SceneCardState, SceneDef
} from '../models/GameModels';
import {
  ACTION_OPTIONS, ALL_CLUE_IDS, CLUES, ENDINGS, EVENTS, MOTIVE_OPTIONS, SCENES, SUSPECT_OPTIONS,
  STORY_SUBTITLE, STORY_TITLE, TOTAL_CLUES, TOTAL_EVENTS, TOTAL_SCENES
} from '../data/StoryData';
import {
  canOpenFinalJudgment, cloneState, createNewGame, findClue, findClueName, findEnding, findEvent,
  findScene, getAvailableChoices, getEndingSummary, getEventBody, getEventCardState, getProgressPercent,
  getSceneCardState, getStageName, hasClue, hasCompletedEvent, resolveChoice, submitJudgment
} from '../engine/GameEngine';
import { GameStore } from '../storage/GameStore';

const COLOR_BG: string = '#08111D';
const COLOR_CARD: string = '#111F2F';
const COLOR_CARD_2: string = '#182A3D';
const COLOR_PANEL: string = '#0F1B29';
const COLOR_LINE: string = '#2A3C50';
const COLOR_TEXT: string = '#F3EEE3';
const COLOR_MUTED: string = '#93A6B7';
const COLOR_ACCENT: string = '#E7B567';
const COLOR_TEAL: string = '#73C9C2';
const COLOR_RED: string = '#E58C7D';
const COLOR_DARK: string = '#132033';
const STAGE_LABELS: string[] = ['委托', '搜证', '比对', '判断', '结局'];
const STATUS_COMPLETED: string = 'completed';
const STATUS_AVAILABLE: string = 'available';
const STATUS_LOCKED: string = 'locked';

@Entry
@Component
struct Index {
  @State private game: GameState = createNewGame();
  @State private loaded: boolean = false;
  @State private showHome: boolean = true;
  @State private hasSave: boolean = false;
  @State private panel: string = '';
  @State private activeSceneId: string = 's_hall';
  @State private activeEvent: EventDef = EVENTS[0];
  @State private activeClueId: string = '';
  @State private eventResult: string = '';
  @State private gainedClueId: string = '';
  @State private saveLabel: string = '尚未存档';
  @State private suspectId: string = '';
  @State private motiveId: string = '';
  @State private actionId: string = '';
  private store: GameStore = new GameStore();

  aboutToAppear(): void {
    this.boot();
  }

  private async boot(): Promise<void> {
    const context = getContext(this) as common.UIAbilityContext;
    try {
      await this.store.init(context);
      const saved: GameState | null = await this.store.load();
      if (saved !== null) {
        this.game = saved;
        this.hasSave = true;
        this.activeSceneId = saved.activeScene.length > 0 ? saved.activeScene : 's_hall';
        this.saveLabel = '已保存 ' + this.clock(saved.savedAt);
      }
    } catch (error) {
      this.game = createNewGame();
      this.hasSave = false;
      this.activeSceneId = 's_hall';
      this.saveLabel = '存档不可用';
      try {
        await this.store.clear();
      } catch (clearError) {
      }
      promptAction.showToast({ message: '存档读取失败，已开始新的调查' });
    }
    this.loaded = true;
  }

  private clock(millis: number): string {
    const date: Date = new Date(millis);
    const hours: string = date.getHours().toString().padStart(2, '0');
    const minutes: string = date.getMinutes().toString().padStart(2, '0');
    return hours + ':' + minutes;
  }

  private async persist(): Promise<void> {
    this.game.savedAt = Date.now();
    this.game.activeScene = this.activeSceneId;
    this.game = cloneState(this.game);
    this.hasSave = true;
    this.saveLabel = '已保存 ' + this.clock(this.game.savedAt);
    try {
      await this.store.save(this.game);
    } catch (error) {
      promptAction.showToast({ message: '存档失败，请检查设备存储空间' });
    }
  }

  private async startNewGame(): Promise<void> {
    this.game = createNewGame();
    this.activeSceneId = 's_hall';
    this.activeEvent = EVENTS[0];
    this.activeClueId = '';
    this.eventResult = '';
    this.gainedClueId = '';
    this.showHome = false;
    this.panel = 'event';
    await this.persist();
  }

  private continueGame(): void {
    this.activeSceneId = this.game.activeScene.length > 0 ? this.game.activeScene : 's_hall';
    this.showHome = false;
    this.panel = this.game.endingId.length > 0 ? 'ending' : '';
  }

  private confirmRestart(): void {
    AlertDialog.show({
      title: '重新调查？',
      message: '当前线索与调查进度将被清空，并从「林老师的委托」重新开始。',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '重新调查',
        action: () => {
          this.restartRun();
        }
      }
    });
  }

  private async restartRun(): Promise<void> {
    this.game = createNewGame();
    this.activeSceneId = 's_hall';
    this.activeEvent = EVENTS[0];
    this.activeClueId = '';
    this.eventResult = '';
    this.gainedClueId = '';
    this.showHome = false;
    this.panel = 'event';
    await this.persist();
  }

  private currentScene(): SceneDef {
    const scene: SceneDef | undefined = findScene(this.activeSceneId);
    return scene === undefined ? SCENES[0] : scene;
  }

  private sceneCardState(scene: SceneDef): SceneCardState {
    return getSceneCardState(this.game, scene);
  }

  private pickScene(scene: SceneDef): void {
    const state: SceneCardState = this.sceneCardState(scene);
    if (!state.unlocked) {
      promptAction.showToast({ message: state.hint });
      return;
    }
    this.activeSceneId = scene.id;
    this.game.activeScene = scene.id;
    this.persist();
  }

  private sceneEvents(): EventDef[] {
    const result: EventDef[] = [];
    for (let i = 0; i < EVENTS.length; i++) {
      if (EVENTS[i].sceneId === this.activeSceneId) {
        result.push(EVENTS[i]);
      }
    }
    return result;
  }

  private eventCardState(event: EventDef): EventCardState {
    return getEventCardState(this.game, event);
  }

  private eventStatusLabel(event: EventDef): string {
    const status: string = this.eventCardState(event).status;
    if (status === STATUS_COMPLETED) {
      return '已归档';
    }
    if (status === STATUS_AVAILABLE) {
      return '可调查';
    }
    return '未解锁';
  }

  private eventStatusColor(event: EventDef): string {
    const status: string = this.eventCardState(event).status;
    if (status === STATUS_COMPLETED) {
      return COLOR_TEAL;
    }
    if (status === STATUS_AVAILABLE) {
      return COLOR_ACCENT;
    }
    return COLOR_MUTED;
  }

  private eventBorderColor(event: EventDef): string {
    const status: string = this.eventCardState(event).status;
    if (status === STATUS_AVAILABLE) {
      return '#6A5634';
    }
    return COLOR_LINE;
  }

  private openEvent(event: EventDef): void {
    const card: EventCardState = this.eventCardState(event);
    if (card.status === STATUS_LOCKED) {
      promptAction.showToast({ message: card.hint.length > 0 ? card.hint : '前置条件未满足' });
      return;
    }
    if (card.status === STATUS_COMPLETED) {
      promptAction.showToast({ message: '该事件已调查完成，关键内容已收录到线索板' });
      return;
    }
    this.activeEvent = event;
    this.eventResult = '';
    this.gainedClueId = '';
    this.panel = 'event';
  }

  private closePanel(): void {
    if (this.panel === 'event') {
      this.eventResult = '';
      this.gainedClueId = '';
    }
    if (this.panel === 'clues') {
      this.activeClueId = '';
    }
    this.panel = '';
  }

  private choicesForActiveEvent(): ChoiceDef[] {
    return getAvailableChoices(this.game, this.activeEvent.id);
  }

  private chooseChoice(choiceId: string): void {
    const result: ChoiceResolution = resolveChoice(this.game, this.activeEvent.id, choiceId);
    if (!result.ok) {
      promptAction.showToast({ message: result.message });
      return;
    }
    this.game = result.state;
    this.eventResult = result.message;
    this.gainedClueId = result.gainedClueId;
    if (result.gainedClueId.length > 0) {
      promptAction.showToast({ message: '获得线索 · ' + findClueName(result.gainedClueId) });
    }
    this.persist();
  }

  private openClues(): void {
    this.activeClueId = '';
    this.panel = 'clues';
  }

  private openCluesAfterResult(): void {
    this.eventResult = '';
    this.gainedClueId = '';
    this.activeClueId = '';
    this.panel = 'clues';
  }

  private selectClue(clueId: string): void {
    if (!hasClue(this.game, clueId)) {
      promptAction.showToast({ message: '这条线索尚未发现' });
      return;
    }
    this.activeClueId = clueId;
  }

  private selectedClue(): ClueDef | undefined {
    return findClue(this.activeClueId);
  }

  private openFinal(): void {
    if (!canOpenFinalJudgment(this.game)) {
      promptAction.showToast({ message: '先完成时间线复盘，才能进入最终判断' });
      return;
    }
    this.suspectId = this.game.suspectId;
    this.motiveId = this.game.motiveId;
    this.actionId = this.game.actionId;
    this.panel = 'final';
  }

  private closeFinal(): void {
    this.panel = '';
  }

  private isOptionSelected(optionId: string, group: string): boolean {
    if (group === 'suspect') {
      return this.suspectId === optionId;
    }
    if (group === 'motive') {
      return this.motiveId === optionId;
    }
    return this.actionId === optionId;
  }

  private pickFinalOption(optionId: string, group: string): void {
    if (group === 'suspect') {
      this.suspectId = optionId;
    } else if (group === 'motive') {
      this.motiveId = optionId;
    } else {
      this.actionId = optionId;
    }
  }

  private async submitVerdict(): Promise<void> {
    if (this.suspectId.length === 0 || this.motiveId.length === 0 || this.actionId.length === 0) {
      promptAction.showToast({ message: '请完成三项最终判断' });
      return;
    }
    const result: FinalResult = submitJudgment(this.game, this.suspectId, this.motiveId, this.actionId);
    if (!result.ok) {
      promptAction.showToast({ message: result.message });
      return;
    }
    this.game = result.state;
    this.panel = 'ending';
    await this.persist();
  }

  private endingDef(): EndingDef {
    const ending: EndingDef | undefined = findEnding(this.game.endingId);
    return ending === undefined ? ENDINGS[1] : ending;
  }

  private isDawnEnding(): boolean {
    return this.game.endingId === 'dawn';
  }

  private endingToneColor(): string {
    return this.isDawnEnding() ? COLOR_ACCENT : '#9EB4C5';
  }

  private endingIcon(): string {
    return this.isDawnEnding() ? '🌤' : '🌫';
  }

  private optionLabel(options: JudgmentOption[], id: string): string {
    for (let i = 0; i < options.length; i++) {
      if (options[i].id === id) {
        return options[i].label;
      }
    }
    return '未选择';
  }

  private judgmentText(): string {
    if (this.game.suspectId.length === 0) {
      return '尚未提交最终判断';
    }
    return '你提交的判断：' + this.optionLabel(SUSPECT_OPTIONS, this.game.suspectId) + ' · ' +
      this.optionLabel(MOTIVE_OPTIONS, this.game.motiveId) + ' · ' +
      this.optionLabel(ACTION_OPTIONS, this.game.actionId);
  }

  private currentSceneName(): string {
    const scene: SceneDef | undefined = findScene(this.activeSceneId);
    return scene === undefined ? '校史馆' : scene.name;
  }

  private sceneNameById(sceneId: string): string {
    const scene: SceneDef | undefined = findScene(sceneId);
    return scene === undefined ? '未知场景' : scene.name;
  }

  private stageDone(index: number): boolean {
    return index < this.game.stage;
  }

  private stageActive(index: number): boolean {
    return index <= this.game.stage;
  }

  private stageTextColor(index: number): string {
    return this.stageActive(index) ? COLOR_TEXT : COLOR_MUTED;
  }

  private sequenceCode(sequence: number): string {
    return sequence < 10 ? '0' + sequence : '' + sequence;
  }

  private clueBoardKey(clue: ClueDef): string {
    const found: string = hasClue(this.game, clue.id) ? 'f' : 'n';
    return clue.id + '_' + found + '_' + (this.activeClueId === clue.id ? 's' : 'i');
  }

  private eventSummaryText(event: EventDef): string {
    if (this.eventCardState(event).status === STATUS_AVAILABLE) {
      return '点击进入事件，查看现场细节并作出调查选择';
    }
    if (this.eventCardState(event).status === STATUS_COMPLETED) {
      return '关键内容已收录到线索板';
    }
    return this.eventCardState(event).hint;
  }

  private sceneUnlockText(scene: SceneDef): string {
    const state: SceneCardState = this.sceneCardState(scene);
    return state.unlocked ? '' : state.hint;
  }

  @Builder
  primaryButton(label: string, action: () => void) {
    Button(label)
      .width('100%')
      .height(52)
      .backgroundColor(COLOR_ACCENT)
      .fontColor(COLOR_DARK)
      .fontSize(16)
      .fontWeight(FontWeight.Bold)
      .onClick(action);
  }

  @Builder
  ghostButton(label: string, action: () => void) {
    Button(label)
      .width('100%')
      .height(44)
      .backgroundColor('#00000000')
      .fontColor(COLOR_TEXT)
      .fontSize(14)
      .border({ width: 1, color: COLOR_LINE })
      .onClick(action);
  }

  @Builder
  homeStat(value: string, label: string) {
    Column({ space: 3 }) {
      Text(value)
        .fontSize(21)
        .fontWeight(FontWeight.Bold)
        .fontColor(COLOR_ACCENT);
      Text(label)
        .fontSize(11)
        .fontColor(COLOR_MUTED);
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start);
  }

  @Builder
  homeView() {
    Scroll() {
      Column() {
        Row() {
          Text('CAMPUS CASE FILE')
            .fontSize(10)
            .fontColor(COLOR_ACCENT)
            .letterSpacing(3);
          Blank();
          Text('NO. 01')
            .fontSize(10)
            .fontColor(COLOR_MUTED)
            .letterSpacing(2);
        }
        .width('100%');

        Text(STORY_TITLE)
          .fontSize(48)
          .fontWeight(FontWeight.Bold)
          .fontColor(COLOR_TEXT)
          .letterSpacing(7)
          .margin({ top: 30 });
        Text(STORY_SUBTITLE)
          .fontSize(22)
          .fontColor(COLOR_ACCENT)
          .letterSpacing(2)
          .margin({ top: 8 });
        Text('临江大学 · 七十周年校庆前夜 · 一桩发生在闭馆后的失踪案')
          .fontSize(12)
          .fontColor(COLOR_MUTED)
          .margin({ top: 14 });

        Column({ space: 14 }) {
          Row() {
            Text('案情摘要')
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_ACCENT)
              .letterSpacing(1);
            Blank();
            Text('17 MINUTES')
              .fontSize(10)
              .fontColor(COLOR_MUTED)
              .letterSpacing(1);
          }
          .width('100%');
          Text('校史馆镇馆之宝「启明徽章」在闭馆后的十七分钟里消失。监控恰好黑屏，展柜却完好无损。你是校史志愿讲解员，要在天亮前查清：这十七分钟里，究竟有人拿走了什么，又想藏住什么。')
            .fontSize(14)
            .fontColor(COLOR_TEXT)
            .lineHeight(25);
        }
        .width('100%')
        .padding(20)
        .margin({ top: 28 })
        .backgroundColor(COLOR_CARD)
        .borderRadius(22)
        .border({ width: 1, color: COLOR_LINE })
        .alignItems(HorizontalAlign.Start);

        Row() {
          this.homeStat('03', '可探索场景');
          this.homeStat('12', '事件节点');
          this.homeStat('06', '可查阅线索');
          this.homeStat('02', '不同结局');
        }
        .width('100%')
        .padding({ top: 20, bottom: 20 })
        .margin({ top: 18 })
        .border({ width: { top: 1, bottom: 1 }, color: COLOR_LINE });

        if (this.loaded && this.hasSave) {
          Column({ space: 12 }) {
            Row() {
              Text(this.game.endingId.length > 0 ? '调查已归档' : '调查进行中')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor(COLOR_TEXT);
              Blank();
              Text('线索 ' + this.game.clues.length + ' / ' + TOTAL_CLUES)
                .fontSize(12)
                .fontColor(COLOR_ACCENT);
            }
            .width('100%');
            Row({ space: 6 }) {
              Text(this.game.endingId.length > 0 ? '已结案' : getStageName(this.game.stage))
                .fontSize(12)
                .fontColor(COLOR_TEAL);
              Text('·')
                .fontSize(12)
                .fontColor(COLOR_MUTED);
              Text(this.sceneNameById(this.activeSceneId))
                .fontSize(12)
                .fontColor(COLOR_MUTED);
              Text('·')
                .fontSize(12)
                .fontColor(COLOR_MUTED);
              Text(this.saveLabel)
                .fontSize(12)
                .fontColor(COLOR_MUTED);
            }
            .width('100%');
            if (this.game.endingId.length > 0) {
              this.primaryButton('查看结局', () => {
                this.continueGame();
              });
            } else {
              this.primaryButton('继续调查', () => {
                this.continueGame();
              });
            }
            this.ghostButton('重新调查', () => {
              this.confirmRestart();
            });
          }
          .width('100%')
          .padding(20)
          .margin({ top: 20 })
          .backgroundColor(COLOR_CARD_2)
          .borderRadius(22)
          .border({ width: 1, color: COLOR_LINE })
          .alignItems(HorizontalAlign.Start);
        } else if (this.loaded) {
          Column({ space: 12 }) {
            Text('今晚，从一间亮着灯的校史馆开始。')
              .fontSize(14)
              .fontColor(COLOR_TEXT);
            this.primaryButton('开始调查', () => {
              this.startNewGame();
            });
          }
          .width('100%')
          .margin({ top: 24 })
          .alignItems(HorizontalAlign.Start);
        } else {
          Text('正在读取存档……')
            .fontSize(14)
            .fontColor(COLOR_MUTED)
            .margin({ top: 24 });
        }

        Row({ space: 10 }) {
          Text('⌁')
            .fontSize(18)
            .fontColor(COLOR_ACCENT);
          Text('所有线索都会留在案卷里，做出选择之前，先多看一眼。')
            .fontSize(11)
            .fontColor(COLOR_MUTED)
            .layoutWeight(1);
        }
        .width('100%')
        .margin({ top: 24 });

        Text('课程设计作品 · 人物、地点与事件均为虚构')
          .fontSize(10)
          .fontColor('#63778A')
          .margin({ top: 28 });
      }
      .width('100%')
      .padding({ left: 24, right: 24, top: 26, bottom: 32 })
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .align(Alignment.Top);
  }

  @Builder
  stageBar() {
    Column({ space: 10 }) {
      Row() {
        Text('阶段 · ' + getStageName(this.game.stage))
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(COLOR_TEXT);
        Blank();
        Text('线索 ' + this.game.clues.length + ' / ' + TOTAL_CLUES)
          .fontSize(12)
          .fontColor(COLOR_ACCENT);
      }
      .width('100%');

      Stack({ alignContent: Alignment.Start }) {
        Row()
          .width('100%')
          .height(5)
          .backgroundColor('#243548')
          .borderRadius(3);
        Row()
          .width(getProgressPercent(this.game) + '%')
          .height(5)
          .backgroundColor(COLOR_ACCENT)
          .borderRadius(3)
          .animation({ duration: 260, curve: Curve.EaseOut });
      }
      .width('100%')
      .height(5);

      Row() {
        ForEach(STAGE_LABELS, (label: string, index: number) => {
          Column({ space: 5 }) {
            Text(this.stageDone(index) ? '✓' : '' + (index + 1))
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.stageActive(index) ? COLOR_DARK : COLOR_MUTED)
              .width(20)
              .height(20)
              .textAlign(TextAlign.Center)
              .borderRadius(10)
              .backgroundColor(this.stageActive(index) ? COLOR_ACCENT : COLOR_CARD_2);
            Text(label)
              .fontSize(10)
              .fontColor(this.stageTextColor(index));
          }
          .layoutWeight(1);
        }, (label: string, index: number) => index + '_' + label + '_' + this.game.stage);
      }
      .width('100%');
    }
    .width('100%')
    .padding(16)
    .backgroundColor(COLOR_CARD)
    .borderRadius(20)
    .border({ width: 1, color: COLOR_LINE });
  }

  @Builder
  sceneCard(scene: SceneDef) {
    Column({ space: 5 }) {
      Row() {
        Text(scene.icon)
          .fontSize(22);
        Blank();
        if (this.sceneCardState(scene).unlocked) {
          if (this.activeSceneId === scene.id) {
            Text('●')
              .fontSize(11)
              .fontColor(scene.accent);
          } else {
            Text('○')
              .fontSize(11)
              .fontColor(COLOR_MUTED);
          }
        } else {
          Text('🔒')
            .fontSize(12);
        }
      }
      .width('100%');
      Text(scene.name)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.sceneCardState(scene).unlocked ? COLOR_TEXT : COLOR_MUTED);
      Text(scene.subtitle)
        .fontSize(9)
        .fontColor(COLOR_MUTED)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis });
    }
    .width(198)
    .height(92)
    .padding(12)
    .backgroundColor(this.activeSceneId === scene.id ? COLOR_CARD_2 : COLOR_CARD)
    .borderRadius(16)
    .border({
      width: this.activeSceneId === scene.id ? 1.5 : 1,
      color: this.activeSceneId === scene.id ? scene.accent : COLOR_LINE
    })
    .opacity(this.sceneCardState(scene).unlocked ? 1 : 0.56)
    .alignItems(HorizontalAlign.Start)
    .onClick(() => {
      this.pickScene(scene);
    });
  }

  @Builder
  eventCard(event: EventDef) {
    Row({ space: 12 }) {
      Column() {
        Text(this.sequenceCode(event.sequence))
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.eventCardState(event).status === STATUS_COMPLETED ? COLOR_DARK : COLOR_ACCENT);
        Text(event.icon)
          .fontSize(16)
          .margin({ top: 4 });
      }
      .width(42)
      .height(56)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(this.eventCardState(event).status === STATUS_COMPLETED ? COLOR_TEAL : COLOR_CARD_2)
      .borderRadius(13);

      Column({ space: 4 }) {
        Row() {
          Text(event.title)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.eventCardState(event).status === STATUS_LOCKED ? COLOR_MUTED : COLOR_TEXT)
            .layoutWeight(1);
          Text(this.eventStatusLabel(event))
            .fontSize(10)
            .fontColor(this.eventStatusColor(event));
        }
        .width('100%');
        Text(event.kicker)
          .fontSize(10)
          .fontColor(COLOR_MUTED);
        Text(this.eventSummaryText(event))
          .fontSize(11)
          .fontColor(this.eventCardState(event).status === STATUS_LOCKED ? '#72869A' : COLOR_MUTED)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .padding(14)
    .backgroundColor(COLOR_CARD)
    .borderRadius(18)
    .border({ width: 1, color: this.eventBorderColor(event) })
    .onClick(() => {
      this.openEvent(event);
    });
  }

  @Builder
  gameView() {
    Scroll() {
      Column({ space: 14 }) {
        Row({ space: 8 }) {
          Column({ space: 3 }) {
            Text(STORY_TITLE)
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_TEXT)
              .letterSpacing(2);
            Text('CASE 01 · ' + this.saveLabel)
              .fontSize(10)
              .fontColor(COLOR_MUTED);
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start);
          Button('线索 ' + this.game.clues.length + '/' + TOTAL_CLUES)
            .height(32)
            .padding({ left: 11, right: 11 })
            .fontSize(11)
            .fontColor(COLOR_ACCENT)
            .backgroundColor(COLOR_CARD)
            .border({ width: 1, color: '#5A4A32' })
            .onClick(() => {
              this.openClues();
            });
          Button('重开')
            .height(32)
            .padding({ left: 10, right: 10 })
            .fontSize(11)
            .fontColor(COLOR_MUTED)
            .backgroundColor('#00000000')
            .border({ width: 1, color: COLOR_LINE })
            .onClick(() => {
              this.confirmRestart();
            });
        }
        .width('100%');

        this.stageBar();

        Scroll() {
          Row({ space: 10 }) {
            ForEach(SCENES, (scene: SceneDef) => {
              this.sceneCard(scene);
            }, (scene: SceneDef) => scene.id + '_' + this.game.turns + '_' + this.activeSceneId);
          }
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')

        Column({ space: 6 }) {
          Row() {
            Text(this.currentScene().name)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_TEXT);
            Text('  /  ' + this.currentScene().subtitle)
              .fontSize(10)
              .fontColor(COLOR_MUTED);
          }
          .width('100%');
          Text(this.currentScene().description)
            .fontSize(12)
            .fontColor(COLOR_MUTED)
            .lineHeight(20);
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .margin({ top: 2 });

        if (this.game.endingId.length > 0) {
          Column({ space: 10 }) {
            Row() {
              Text(this.endingIcon())
                .fontSize(22);
              Text('案件已归档 · ' + this.endingDef().title)
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor(COLOR_TEXT)
                .margin({ left: 8 });
            }
            .width('100%');
            Text('你可以在线索板里回看全部证据，也可以重新调查，走向另一种结局。')
              .fontSize(12)
              .fontColor(COLOR_MUTED);
            this.primaryButton('查看结局', () => {
              this.panel = 'ending';
            });
          }
          .width('100%')
          .padding(16)
          .backgroundColor(COLOR_CARD_2)
          .borderRadius(18)
          .border({ width: 1, color: '#5A4A32' })
          .alignItems(HorizontalAlign.Start);
        }

        ForEach(this.sceneEvents(), (event: EventDef) => {
          this.eventCard(event);
        }, (event: EventDef) => event.id + '_' + this.game.turns + '_' + this.game.clues.length + '_' +
          this.game.completedEvents.length);

        if (this.game.endingId.length === 0) {
          if (canOpenFinalJudgment(this.game)) {
            Column({ space: 8 }) {
              Text('时间线已经排完，证据链是否闭合？')
                .fontSize(12)
                .fontColor(COLOR_MUTED);
              this.primaryButton('进入最终判断', () => {
                this.openFinal();
              });
            }
            .width('100%')
            .margin({ top: 4 })
            .alignItems(HorizontalAlign.Start);
          } else {
            Row({ space: 8 }) {
              Text('◇')
                .fontSize(14)
                .fontColor(COLOR_MUTED);
              Text('完成「把线索排成时间线」后开启最终判断')
                .fontSize(11)
                .fontColor(COLOR_MUTED);
            }
            .width('100%')
            .padding({ top: 6, bottom: 6 })
            .justifyContent(FlexAlign.Center);
          }
        }

        Text('进度自动保存 · 关闭应用后可从首页继续调查')
          .fontSize(10)
          .fontColor('#62768A')
          .margin({ top: 8, bottom: 18 });
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 14, bottom: 20 })
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .align(Alignment.Top);
  }

  @Builder
  eventOption(choice: ChoiceDef) {
    Row({ space: 10 }) {
      Text('›')
        .fontSize(21)
        .fontColor(COLOR_ACCENT);
      Text(choice.label)
        .fontSize(14)
        .fontColor(COLOR_TEXT)
        .lineHeight(22)
        .layoutWeight(1);
    }
    .width('100%')
    .padding({ left: 15, right: 15, top: 14, bottom: 14 })
    .backgroundColor(COLOR_CARD_2)
    .borderRadius(14)
    .border({ width: 1, color: COLOR_LINE })
    .onClick(() => {
      this.chooseChoice(choice.id);
    });
  }

  @Builder
  eventPanel() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#B8000000')
        .onClick(() => {
        });
      Column() {
        Row() {
          Column({ space: 4 }) {
            Text('事件 ' + this.sequenceCode(this.activeEvent.sequence) + ' / ' + TOTAL_EVENTS)
              .fontSize(10)
              .fontColor(COLOR_ACCENT)
              .letterSpacing(1);
            Text(this.activeEvent.title)
              .fontSize(23)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_TEXT);
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start);
          Text('关闭')
            .fontSize(13)
            .fontColor(COLOR_MUTED)
            .padding(8)
            .onClick(() => {
              this.closePanel();
            });
        }
        .width('100%');

        Row({ space: 8 }) {
          Text(this.activeEvent.icon)
            .fontSize(16);
          Text(this.activeEvent.kicker)
            .fontSize(11)
            .fontColor(COLOR_MUTED);
        }
        .width('100%')
        .margin({ top: 8, bottom: 14 });

        Scroll() {
          Column({ space: 14 }) {
            Text(getEventBody(this.game, this.activeEvent))
              .fontSize(15)
              .fontColor(COLOR_TEXT)
              .lineHeight(27);

            if (this.eventResult.length > 0) {
              Column({ space: 10 }) {
                Text('调查记录')
                  .fontSize(11)
                  .fontColor(COLOR_ACCENT)
                  .letterSpacing(1);
                Text(this.eventResult)
                  .fontSize(14)
                  .fontColor(COLOR_TEXT)
                  .lineHeight(25);
                if (this.gainedClueId.length > 0) {
                  Row({ space: 8 }) {
                    Text('＋')
                      .fontSize(15)
                      .fontColor(COLOR_ACCENT);
                    Text('新线索 · ' + findClueName(this.gainedClueId))
                      .fontSize(12)
                      .fontWeight(FontWeight.Bold)
                      .fontColor(COLOR_ACCENT);
                    Blank();
                    Text('查看线索板')
                      .fontSize(11)
                      .fontColor(COLOR_TEAL)
                      .onClick(() => {
                        this.openCluesAfterResult();
                      });
                  }
                  .width('100%');
                }
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#142538')
              .borderRadius(16)
              .border({ width: 1, color: '#4E4433' })
              .alignItems(HorizontalAlign.Start);
            }

            if (this.choicesForActiveEvent().length > 0) {
              Text('如何行动')
                .fontSize(12)
                .fontColor(COLOR_MUTED)
                .margin({ top: 2 });
              ForEach(this.choicesForActiveEvent(), (choice: ChoiceDef) => {
                this.eventOption(choice);
              }, (choice: ChoiceDef) => choice.id + '_' + this.game.turns);
            } else if (this.eventResult.length > 0) {
              Row({ space: 8 }) {
                Text('✓')
                  .fontSize(14)
                  .fontColor(COLOR_TEAL);
                Text('事件已归档，关键内容已经进入线索板。')
                  .fontSize(12)
                  .fontColor(COLOR_TEAL);
              }
              .width('100%')
              .padding(12)
              .backgroundColor('#102A2B')
              .borderRadius(12);
            }

            if (this.eventResult.length === 0) {
              Text('选择会改变你之后能调查什么，也会改变别人对你说的话。')
                .fontSize(11)
                .fontColor('#6E8295')
                .margin({ top: 4, bottom: 6 });
            }
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding({ bottom: 18 });
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .width('100%');

        if (this.choicesForActiveEvent().length === 0) {
          Button('返回现场')
            .width('100%')
            .height(48)
            .backgroundColor(COLOR_ACCENT)
            .fontColor(COLOR_DARK)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 10 })
            .onClick(() => {
              this.closePanel();
            });
        } else {
          Button('收起记录')
            .width('100%')
            .height(46)
            .backgroundColor('#00000000')
            .fontColor(COLOR_TEXT)
            .fontSize(14)
            .border({ width: 1, color: COLOR_LINE })
            .margin({ top: 10 })
            .onClick(() => {
              this.closePanel();
            });
        }
      }
      .width('100%')
      .height('88%')
      .padding({ left: 20, right: 20, top: 18, bottom: 18 })
      .backgroundColor(COLOR_PANEL)
      .borderRadius({ topLeft: 28, topRight: 28 })
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .height('100%');
  }

  @Builder
  clueCard(clue: ClueDef) {
    Row({ space: 12 }) {
      Text(clue.icon)
        .fontSize(23)
        .width(38)
        .height(38)
        .textAlign(TextAlign.Center)
        .backgroundColor(COLOR_CARD_2)
        .borderRadius(12);
      Column({ space: 4 }) {
        Row() {
          Text(clue.name)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(COLOR_TEXT)
            .layoutWeight(1);
          Text(clue.tag)
            .fontSize(10)
            .fontColor(COLOR_TEAL);
        }
        .width('100%');
        Text(clue.summary)
          .fontSize(12)
          .fontColor(COLOR_MUTED)
          .lineHeight(19)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .padding(14)
    .backgroundColor(this.activeClueId === clue.id ? COLOR_CARD_2 : COLOR_CARD)
    .borderRadius(16)
    .border({
      width: this.activeClueId === clue.id ? 1.5 : 1,
      color: this.activeClueId === clue.id ? COLOR_ACCENT : COLOR_LINE
    })
    .onClick(() => {
      this.selectClue(clue.id);
    });
  }

  @Builder
  lockedClueCard(clue: ClueDef) {
    Row({ space: 12 }) {
      Text('?')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#5D7388')
        .width(38)
        .height(38)
        .textAlign(TextAlign.Center)
        .backgroundColor('#0E1A28')
        .borderRadius(12);
      Column({ space: 4 }) {
        Text('尚未发现')
          .fontSize(14)
          .fontColor('#60758A');
        Text('回到现场，继续调查')
          .fontSize(11)
          .fontColor('#506477');
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#0C1724')
    .borderRadius(16)
    .border({ width: 1, color: '#1D3044' });
  }

  @Builder
  clueDetail() {
    if (this.selectedClue() !== undefined) {
      Column({ space: 8 }) {
        Row() {
          Text(this.selectedClue()!.icon + '  ' + this.selectedClue()!.name)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(COLOR_ACCENT);
          Blank();
          Text(this.selectedClue()!.tag)
            .fontSize(10)
            .fontColor(COLOR_TEAL);
        }
        .width('100%');
        Text(this.selectedClue()!.detail)
          .fontSize(13)
          .fontColor(COLOR_TEXT)
          .lineHeight(23);
        Row({ space: 6 }) {
          Text('来源')
            .fontSize(10)
            .fontColor(COLOR_MUTED);
          Text(this.selectedClue()!.source)
            .fontSize(10)
            .fontColor(COLOR_TEAL);
        }
        .width('100%');
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#15273A')
      .borderRadius(16)
      .border({ width: 1, color: '#5B4A33' })
      .alignItems(HorizontalAlign.Start);
    }
  }

  @Builder
  clueBoard() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#B8000000')
        .onClick(() => {
        });
      Column() {
        Row() {
          Column({ space: 4 }) {
            Text('线索板')
              .fontSize(25)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_TEXT);
            Text('每一次发现，都要能回答：它从哪里来，又指向谁。')
              .fontSize(11)
              .fontColor(COLOR_MUTED);
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start);
          Text('关闭')
            .fontSize(13)
            .fontColor(COLOR_MUTED)
            .padding(8)
            .onClick(() => {
              this.closePanel();
            });
        }
        .width('100%');

        Row() {
          Text('证据完整度')
            .fontSize(11)
            .fontColor(COLOR_MUTED);
          Blank();
          Text(this.game.clues.length + ' / ' + TOTAL_CLUES)
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(COLOR_ACCENT);
        }
        .width('100%')
        .margin({ top: 16 });

        Stack({ alignContent: Alignment.Start }) {
          Row()
            .width('100%')
            .height(5)
            .backgroundColor('#243548')
            .borderRadius(3);
          Row()
            .width(getProgressPercent(this.game) + '%')
            .height(5)
            .backgroundColor(COLOR_ACCENT)
            .borderRadius(3)
            .animation({ duration: 260, curve: Curve.EaseOut });
        }
        .width('100%')
        .height(5)
        .margin({ top: 9, bottom: 14 });

        Scroll() {
          Column({ space: 10 }) {
            this.clueDetail();
            ForEach(CLUES, (clue: ClueDef) => {
              if (hasClue(this.game, clue.id)) {
                this.clueCard(clue);
              } else {
                this.lockedClueCard(clue);
              }
            }, (clue: ClueDef) => this.clueBoardKey(clue));
            Text('线索不会消失。选错行动也仍有补救的机会，但有些事件只会在条件满足后出现。')
              .fontSize(11)
              .fontColor('#62768A')
              .lineHeight(19)
              .margin({ top: 4, bottom: 10 });
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start);
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .width('100%');
      }
      .width('100%')
      .height('88%')
      .padding({ left: 20, right: 20, top: 18, bottom: 18 })
      .backgroundColor(COLOR_PANEL)
      .borderRadius({ topLeft: 28, topRight: 28 })
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .height('100%');
  }

  @Builder
  judgmentOptionCard(option: JudgmentOption, group: string) {
    Row({ space: 12 }) {
      Text(this.isOptionSelected(option.id, group) ? '●' : '○')
        .fontSize(17)
        .fontColor(this.isOptionSelected(option.id, group) ? COLOR_ACCENT : COLOR_MUTED);
      Column({ space: 3 }) {
        Text(option.label)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(COLOR_TEXT);
        Text(option.hint)
          .fontSize(11)
          .fontColor(COLOR_MUTED)
          .lineHeight(17);
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .padding(13)
    .backgroundColor(this.isOptionSelected(option.id, group) ? '#172B3F' : COLOR_CARD)
    .borderRadius(14)
    .border({
      width: this.isOptionSelected(option.id, group) ? 1.5 : 1,
      color: this.isOptionSelected(option.id, group) ? COLOR_ACCENT : COLOR_LINE
    })
    .onClick(() => {
      this.pickFinalOption(option.id, group);
    });
  }

  @Builder
  finalPanel() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#C7000000')
        .onClick(() => {
        });
      Column() {
        Row() {
          Column({ space: 4 }) {
            Text('最终判断')
              .fontSize(25)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_TEXT);
            Text('把所有线索放在一起之后，你愿意为哪一个答案负责？')
              .fontSize(11)
              .fontColor(COLOR_MUTED);
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start);
          Text('关闭')
            .fontSize(13)
            .fontColor(COLOR_MUTED)
            .padding(8)
            .onClick(() => {
              this.closeFinal();
            });
        }
        .width('100%');

        Scroll() {
          Column({ space: 12 }) {
            Row() {
              Text('证据 ' + this.game.clues.length + ' / ' + TOTAL_CLUES)
                .fontSize(12)
                .fontColor(this.game.clues.length === TOTAL_CLUES ? COLOR_TEAL : COLOR_ACCENT);
              Blank();
              if (this.game.clues.length === TOTAL_CLUES) {
                Text('✓ 证据链完整')
                  .fontSize(11)
                  .fontColor(COLOR_TEAL);
              }
            }
            .width('100%')
            .margin({ top: 12 });

            if (this.game.clues.length < TOTAL_CLUES) {
              Column({ space: 4 }) {
                Text('还有 ' + (TOTAL_CLUES - this.game.clues.length) + ' 条线索没有被发现。')
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(COLOR_RED);
                Text('现在提交最终判断，也可能会进入「雾锁钟楼」。你可以返回现场继续调查。')
                  .fontSize(11)
                  .fontColor(COLOR_MUTED)
                  .lineHeight(18);
              }
              .width('100%')
              .padding(13)
              .backgroundColor('#2A1C1D')
              .borderRadius(14)
              .alignItems(HorizontalAlign.Start);
            }

            Text('01  谁取走了启明徽章？')
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_ACCENT)
              .margin({ top: 4 });
            ForEach(SUSPECT_OPTIONS, (option: JudgmentOption) => {
              this.judgmentOptionCard(option, 'suspect');
            }, (option: JudgmentOption) => option.id + '_' + this.suspectId);

            Text('02  她为什么这样做？')
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_ACCENT)
              .margin({ top: 6 });
            ForEach(MOTIVE_OPTIONS, (option: JudgmentOption) => {
              this.judgmentOptionCard(option, 'motive');
            }, (option: JudgmentOption) => option.id + '_' + this.motiveId);

            Text('03  你决定怎样处理这起事件？')
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_ACCENT)
              .margin({ top: 6 });
            ForEach(ACTION_OPTIONS, (option: JudgmentOption) => {
              this.judgmentOptionCard(option, 'action');
            }, (option: JudgmentOption) => option.id + '_' + this.actionId);

            Text('不同的证据完整度、嫌疑人与处置方式，会共同决定你走向哪一个结局。')
              .fontSize(11)
              .fontColor(COLOR_MUTED)
              .lineHeight(18)
              .margin({ top: 2, bottom: 12 });
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start);
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .width('100%');

        Button('提交最终判断')
          .width('100%')
          .height(50)
          .backgroundColor(COLOR_ACCENT)
          .fontColor(COLOR_DARK)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 10 })
          .onClick(() => {
            this.submitVerdict();
          });
        Text('提交后将生成结局，调查记录仍会保留在该案卷中。')
          .fontSize(10)
          .fontColor('#62768A')
          .margin({ top: 8 });
      }
      .width('100%')
      .height('92%')
      .padding({ left: 20, right: 20, top: 18, bottom: 16 })
      .backgroundColor(COLOR_PANEL)
      .borderRadius({ topLeft: 28, topRight: 28 })
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .height('100%');
  }

  @Builder
  endingPanel() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#B8000000')
        .onClick(() => {
        });
      Column() {
        Scroll() {
          Column({ space: 10 }) {
            Row() {
              Text(this.endingDef().code)
                .fontSize(11)
                .fontColor(this.endingToneColor())
                .letterSpacing(2);
              Blank();
              Text(this.endingDef().label)
                .fontSize(11)
                .fontColor(this.endingToneColor());
            }
            .width('100%');
            Text(this.endingIcon())
              .fontSize(46)
              .margin({ top: 12 });
            Text(this.endingDef().title)
              .fontSize(40)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLOR_TEXT)
              .letterSpacing(3);
            Text(this.endingDef().subtitle)
              .fontSize(14)
              .fontColor(this.endingToneColor())
              .margin({ top: 4 });
            Divider()
              .color(COLOR_LINE)
              .margin({ top: 14, bottom: 6 });
            Text(this.endingDef().narrative)
              .fontSize(14)
              .fontColor(COLOR_TEXT)
              .lineHeight(26);
            Column({ space: 6 }) {
              Row() {
                Text('证据回收')
                  .fontSize(11)
                  .fontColor(COLOR_MUTED);
                Blank();
                Text(this.game.clues.length + ' / ' + TOTAL_CLUES)
                  .fontSize(12)
                  .fontColor(COLOR_ACCENT);
              }
              .width('100%');
              Row() {
                Text('事件归档')
                  .fontSize(11)
                  .fontColor(COLOR_MUTED);
                Blank();
                Text(this.game.completedEvents.length + ' / ' + TOTAL_EVENTS)
                  .fontSize(12)
                  .fontColor(COLOR_ACCENT);
              }
              .width('100%');
              Text(this.judgmentText())
                .fontSize(11)
                .fontColor(COLOR_MUTED)
                .lineHeight(18)
                .margin({ top: 4 });
            }
            .width('100%')
            .padding(14)
            .margin({ top: 8 })
            .backgroundColor(COLOR_CARD)
            .borderRadius(14)
            .alignItems(HorizontalAlign.Start);
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding({ bottom: 12 });
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .width('100%');

        Row({ space: 10 }) {
          Button('查看线索板')
            .layoutWeight(1)
            .height(46)
            .backgroundColor('#00000000')
            .fontColor(COLOR_TEXT)
            .fontSize(13)
            .border({ width: 1, color: COLOR_LINE })
            .onClick(() => {
              this.openCluesAfterResult();
            });
          Button('重新调查')
            .layoutWeight(1)
            .height(46)
            .backgroundColor(COLOR_ACCENT)
            .fontColor(COLOR_DARK)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .onClick(() => {
              this.confirmRestart();
            });
        }
        .width('100%')
        .margin({ top: 10 });
      }
      .width('100%')
      .height('94%')
      .padding({ left: 22, right: 22, top: 22, bottom: 18 })
      .backgroundColor(COLOR_PANEL)
      .borderRadius({ topLeft: 30, topRight: 30 })
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .height('100%');
  }

  build() {
    Stack() {
      if (this.showHome) {
        this.homeView();
      } else {
        this.gameView();
      }
      if (this.panel === 'event') {
        this.eventPanel();
      }
      if (this.panel === 'clues') {
        this.clueBoard();
      }
      if (this.panel === 'final') {
        this.finalPanel();
      }
      if (this.panel === 'ending') {
        this.endingPanel();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(COLOR_BG)
    .linearGradient({
      angle: 165,
      colors: [['#071019', 0.0], ['#0E1D2D', 0.55], ['#1A2B3B', 1.0]]
    });
  }
}
