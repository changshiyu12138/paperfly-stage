import { common, Want } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { AppEntry } from '../model/Models';

export interface LaunchResult {
  ok: boolean;
  code: number;
  message: string;
}

/**
 * 一键拉起：通过 UIAbilityContext.startAbility(Want) 拉起目标 App。
 * 这是 HarmonyOS 7 上普通三方 App 可用的唯一「拉起别的应用」通道。
 */
export class LaunchService {
  static async launch(context: common.UIAbilityContext, app: AppEntry): Promise<LaunchResult> {
    if (app.bundleName.length === 0 || app.abilityName.length === 0) {
      return { ok: false, code: -1, message: app.displayName + '：缺少 bundleName / abilityName' };
    }
    const want: Want = {
      bundleName: app.bundleName,
      abilityName: app.abilityName
    };
    try {
      await context.startAbility(want);
      return { ok: true, code: 0, message: '已拉起 ' + app.displayName };
    } catch (err) {
      const e = err as BusinessError;
      return {
        ok: false,
        code: e.code === undefined ? -1 : e.code,
        message: app.displayName + ' 拉起失败（' + e.code + '）'
      };
    }
  }
}
