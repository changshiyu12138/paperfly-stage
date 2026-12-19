import { common, bundleManager, wantAgent } from '@kit.AbilityKit';
import { deviceInfo, BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window, floatView, screenshot, display } from '@kit.ArkUI';
import { accessibility } from '@kit.AccessibilityKit';
import { backgroundTaskManager } from '@kit.BackgroundTasksKit';

export interface ProbeResult {
  id: string;
  group: string;
  title: string;
  status: string; // PASS | FAIL | INFO | ERROR
  detail: string;
}

const PROBE_TAG: string = 'PaperFlyProbe';
interface CandidateApp {
  bundleName: string;
  abilityName: string;
}

// 2026-12-20 实机 bm dump 校对：以下 bundle + ability 存在（MainAbility / EntryAbility）
const CANDIDATE_APPS: CandidateApp[] = [
  { bundleName: 'com.huawei.hmos.browser', abilityName: 'MainAbility' },
  { bundleName: 'com.huawei.hmos.notepad', abilityName: 'MainAbility' },
  { bundleName: 'com.huawei.hmos.calendar', abilityName: 'MainAbility' },
  { bundleName: 'com.huawei.hmos.email', abilityName: 'EntryAbility' },
  { bundleName: 'com.huawei.hmos.videoplayer', abilityName: 'EntryAbility' }
];

function mk(id: string, group: string, title: string, status: string, detail: string): ProbeResult {
  return { id: id, group: group, title: title, status: status, detail: detail };
}

function describe(err: Object): string {
  const e = err as BusinessError;
  const code = e.code === undefined ? -1 : e.code;
  const msg = e.message === undefined ? '' : e.message;
  return 'code=' + code + ' message=' + msg;
}

/**
 * P1–P5 真机探针。每条结果都带 PASS/FAIL/INFO 与原始码，并写入 hilog。
 * 仅做只读查询 + 一次性 API 调用；不改系统设置。
 */
export class ProbeRunner {
  private static log(r: ProbeResult): void {
    hilog.info(0x0000, PROBE_TAG, '[%{public}s] %{public}s | %{public}s | %{public}s | %{public}s',
      r.group, r.id, r.status, r.title, r.detail);
  }

  static async runAll(context: common.UIAbilityContext): Promise<ProbeResult[]> {
    const out: ProbeResult[] = [];
    hilog.info(0x0000, PROBE_TAG, '===== PaperFly Probe runAll start =====');
    await ProbeRunner.p1(context, out);
    await ProbeRunner.p2(context, out);
    await ProbeRunner.p3(context, out);
    ProbeRunner.p4(context, out);
    await ProbeRunner.p5(context, out);
    hilog.info(0x0000, PROBE_TAG, '===== PaperFly Probe runAll end, n=%{public}d =====', out.length);
    return out;
  }

  private static async p1(context: common.UIAbilityContext, out: ProbeResult[]): Promise<void> {
    try {
      const can = canIUse('SystemCapability.Window.SessionManager');
      out.push(mk('P1.1', 'P1', 'canIUse(SystemCapability.Window.SessionManager)', can ? 'PASS' : 'FAIL', 'canIUse=' + can));
    } catch (err) {
      out.push(mk('P1.1', 'P1', 'canIUse(SystemCapability.Window.SessionManager)', 'ERROR', describe(err)));
    }

    try {
      out.push(mk('P1.2', 'P1', 'deviceInfo.sdkApiVersion', 'INFO',
        'sdkApiVersion=' + deviceInfo.sdkApiVersion + ', productModel=' + deviceInfo.productModel + ', osFullName=' + deviceInfo.osFullName));
    } catch (err) {
      out.push(mk('P1.2', 'P1', 'deviceInfo.sdkApiVersion', 'ERROR', describe(err)));
    }

    try {
      const enabled = floatView.isFloatViewEnabled();
      out.push(mk('P1.3', 'P1', 'floatView.isFloatViewEnabled()', enabled ? 'PASS' : 'FAIL', 'isFloatViewEnabled=' + enabled));
    } catch (err) {
      out.push(mk('P1.3', 'P1', 'floatView.isFloatViewEnabled()', 'ERROR', describe(err)));
    }

    let mainWin: window.Window | null = null;
    try {
      mainWin = await window.getLastWindow(context);
      const inFree = mainWin.isInFreeWindowMode();
      out.push(mk('P1.4', 'P1', 'window.isInFreeWindowMode()', inFree ? 'PASS' : 'FAIL', 'isInFreeWindowMode=' + inFree));
    } catch (err) {
      out.push(mk('P1.4', 'P1', 'window.isInFreeWindowMode()', 'ERROR', describe(err)));
    }

    try {
      if (mainWin === null) {
        mainWin = await window.getLastWindow(context);
      }
      const sub = await mainWin.createSubWindowWithOptions('probe-sub', { title: 'ProbeSub', decorEnabled: true });
      out.push(mk('P1.5', 'P1', 'window.createSubWindowWithOptions()', 'PASS', 'returned sub window object'));
      try {
        sub.destroyWindow();
      } catch (ignored) {
      }
    } catch (err) {
      out.push(mk('P1.5', 'P1', 'window.createSubWindowWithOptions()', 'FAIL', describe(err)));
    }
  }

  private static async p2(context: common.UIAbilityContext, out: ProbeResult[]): Promise<void> {
    let okCount = 0;
    let firstErr = '';
    let totalMs = 0;
    let bytes = 0;
    for (let i = 0; i < 10; i++) {
      const t0 = Date.now();
      try {
        const pm = await screenshot.capture({ displayId: 0 });
        totalMs += Date.now() - t0;
        okCount++;
        bytes = pm.getPixelBytesNumber();
        pm.release();
      } catch (err) {
        if (firstErr.length === 0) {
          firstErr = describe(err);
        }
      }
    }
    const avg = okCount > 0 ? Math.round(totalMs / okCount) : -1;
    out.push(mk('P2.1', 'P2', 'screenshot.capture() x10', okCount > 0 ? 'PASS' : 'FAIL',
      'ok=' + okCount + '/10, avgMs=' + avg + ', bytes=' + bytes + (firstErr.length > 0 ? ', firstErr=' + firstErr : '')));

    try {
      const pick = await screenshot.pick();
      out.push(mk('P2.2', 'P2', 'screenshot.pick()', 'PASS', 'pickRect=' + JSON.stringify(pick.pickRect)));
      pick.pixelMap.release();
    } catch (err) {
      out.push(mk('P2.2', 'P2', 'screenshot.pick()', 'FAIL', describe(err)));
    }

    try {
      const enabled = accessibility.isOpenAccessibilitySync();
      out.push(mk('P2.3', 'P2', 'accessibility.isOpenAccessibilitySync()', enabled ? 'PASS' : 'FAIL', 'accessibilityEnabled=' + enabled));
    } catch (err) {
      out.push(mk('P2.3', 'P2', 'accessibility.isOpenAccessibilitySync()', 'ERROR', describe(err)));
    }
  }

  private static async p3(context: common.UIAbilityContext, out: ProbeResult[]): Promise<void> {
    try {
      const info: wantAgent.WantAgentInfo = {
        wants: [
          {
            bundleName: 'cn.paperfly.probe',
            abilityName: 'EntryAbility'
          }
        ],
        operationType: wantAgent.OperationType.START_ABILITY,
        requestCode: 0,
        wantAgentFlags: [wantAgent.WantAgentFlags.UPDATE_PRESENT_FLAG]
      };
      const agent = await wantAgent.getWantAgent(info);
      await backgroundTaskManager.startBackgroundRunning(context, backgroundTaskManager.BackgroundMode.DATA_TRANSFER, agent);
      out.push(mk('P3.1', 'P3', 'backgroundTaskManager.startBackgroundRunning(DATA_TRANSFER)', 'PASS',
        'startBackgroundRunning resolved; 请按 Home 键切后台 5 分钟再回来观察（或看 hilog）'));
    } catch (err) {
      out.push(mk('P3.1', 'P3', 'backgroundTaskManager.startBackgroundRunning(DATA_TRANSFER)', 'FAIL', describe(err)));
    }
  }

  private static p4(context: common.UIAbilityContext, out: ProbeResult[]): void {
    out.push(mk('P4.1', 'P4', 'AccessibilityExtensionAbility（说明）', 'INFO',
      '需另装 AccessibilityExtensionAbility 并在设置中开启无障碍；本探针只测 isOpenAccessibilitySync 开关。injectGesture 属该扩展上下文，未在本页直接调用。'));
  }

  private static async p5(context: common.UIAbilityContext, out: ProbeResult[]): Promise<void> {
    try {
      const other = await bundleManager.getBundleInfo('com.huawei.hmos.settings', bundleManager.BundleFlag.GET_BUNDLE_INFO_DEFAULT);
      out.push(mk('P5.1', 'P5', 'bundleManager.getBundleInfo(其他包)', 'PASS', 'got: ' + other.name));
    } catch (err) {
      out.push(mk('P5.1', 'P5', 'bundleManager.getBundleInfo(其他包)', 'FAIL', describe(err)));
    }

    try {
      const self = await bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION);
      out.push(mk('P5.2', 'P5', 'bundleManager.getBundleInfoForSelf()', 'PASS',
        'bundle=' + self.name + ', version=' + self.versionName));
    } catch (err) {
      out.push(mk('P5.2', 'P5', 'bundleManager.getBundleInfoForSelf()', 'ERROR', describe(err)));
    }

    let started = 0;
    let summary = '';
    for (let i = 0; i < CANDIDATE_APPS.length; i++) {
      const b = CANDIDATE_APPS[i].bundleName;
      try {
        await context.startAbility({ bundleName: b, abilityName: CANDIDATE_APPS[i].abilityName });
        started++;
        summary += b + ':ok ';
      } catch (err) {
        const e = err as BusinessError;
        summary += b + ':code' + e.code + ' ';
      }
    }
    out.push(mk('P5.3', 'P5', 'startAbility 5 个候选 App（MainAbility）', started > 0 ? 'PASS' : 'FAIL',
      'started=' + started + '/5; ' + summary));

    try {
      const id = await display.createVirtualScreen({
        name: 'probe-vs',
        width: 640,
        height: 480,
        density: 160,
        surfaceId: ''
      });
      out.push(mk('P5.4', 'P5', 'display.createVirtualScreen()', 'PASS', 'virtualScreenId=' + id));
      try {
        await display.destroyVirtualScreen(id);
      } catch (ignored) {
      }
    } catch (err) {
      out.push(mk('P5.4', 'P5', 'display.createVirtualScreen()', 'FAIL', describe(err)));
    }
  }
}
