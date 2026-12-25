import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import { GameState } from '../models/GameModels';
import { decodeState, encodeState } from '../engine/GameEngine';

const STORE_NAME: string = 'mist_archive_store_v1';
const SAVE_KEY: string = 'investigation_save_v1';

export class GameStore {
  private store: preferences.Preferences | undefined = undefined;

  async init(context: common.UIAbilityContext): Promise<void> {
    this.store = await preferences.getPreferences(context, { name: STORE_NAME });
  }

  async load(): Promise<GameState | null> {
    if (this.store === undefined) {
      return null;
    }
    const raw: preferences.ValueType = await this.store.get(SAVE_KEY, '');
    if (typeof raw !== 'string' || raw.length === 0) {
      return null;
    }
    return decodeState(raw);
  }

  async save(state: GameState): Promise<void> {
    if (this.store === undefined) {
      throw new Error('存档尚未初始化');
    }
    await this.store.put(SAVE_KEY, encodeState(state));
    await this.store.flush();
  }

  async clear(): Promise<void> {
    if (this.store === undefined) {
      return;
    }
    await this.store.delete(SAVE_KEY);
    await this.store.flush();
  }
}
