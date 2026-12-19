import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { Combo, LastCard } from '../model/Models';

const STORE_NAME: string = 'paperfly_lite_store';
const KEY_COMBOS: string = 'combos_v1';
const KEY_LAST: string = 'last_card_v1';

/**
 * Preferences-backed workspace storage.
 * Only local preferences — no network, no permissions required.
 */
export class WorkspaceRepo {
  private store: preferences.Preferences | null = null;

  init(context: common.UIAbilityContext): boolean {
    try {
      this.store = preferences.getPreferencesSync(context, { name: STORE_NAME });
      return true;
    } catch (err) {
      console.error('PaperFlyLite: preferences init failed: ' + JSON.stringify(err));
      this.store = null;
      return false;
    }
  }

  loadCombos(): Combo[] | null {
    if (this.store === null) {
      return null;
    }
    try {
      const raw = this.store.getSync(KEY_COMBOS, '');
      if (typeof raw === 'string' && raw.length > 0) {
        const parsed: Combo[] = JSON.parse(raw) as Combo[];
        if (parsed !== null && parsed.length > 0) {
          return parsed;
        }
      }
    } catch (err) {
      console.error('PaperFlyLite: loadCombos failed: ' + JSON.stringify(err));
    }
    return null;
  }

  saveCombos(combos: Combo[]): void {
    if (this.store === null) {
      return;
    }
    try {
      this.store.putSync(KEY_COMBOS, JSON.stringify(combos));
      this.store.flushSync();
    } catch (err) {
      console.error('PaperFlyLite: saveCombos failed: ' + JSON.stringify(err));
    }
  }

  loadLast(): LastCard | null {
    if (this.store === null) {
      return null;
    }
    try {
      const raw = this.store.getSync(KEY_LAST, '');
      if (typeof raw === 'string' && raw.length > 0) {
        return JSON.parse(raw) as LastCard;
      }
    } catch (err) {
      console.error('PaperFlyLite: loadLast failed: ' + JSON.stringify(err));
    }
    return null;
  }

  saveLast(last: LastCard): void {
    if (this.store === null) {
      return;
    }
    try {
      this.store.putSync(KEY_LAST, JSON.stringify(last));
      this.store.flushSync();
    } catch (err) {
      console.error('PaperFlyLite: saveLast failed: ' + JSON.stringify(err));
    }
  }

  clearLast(): void {
    if (this.store === null) {
      return;
    }
    try {
      this.store.putSync(KEY_LAST, '');
      this.store.flushSync();
    } catch (err) {
      console.error('PaperFlyLite: clearLast failed: ' + JSON.stringify(err));
    }
  }
}
