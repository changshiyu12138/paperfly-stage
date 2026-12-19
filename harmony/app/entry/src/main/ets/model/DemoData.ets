import { AppEntry, Combo, copyCombo } from './Models';

/**
 * 内置演示组合（5 套）。
 *
 * bundleName / abilityName 已按 2026-12-20 连接的 MatePad 11.5S（DMG-W00，HarmonyOS 7 / API 26）
 * 上 `bm dump -a` / `bm dump -n <bundle>` 的实际结果校对。
 * 若在其他设备上某项不可用，请在「编辑」里改成该机的实际值。
 */
export const DEMO_COMBOS: Combo[] = [
  {
    id: 'demo-study',
    name: '学习组合',
    description: '查资料 · 记笔记 · 算一算，一次进入专注状态',
    icon: '📚',
    tint: '#EAF2FF',
    apps: [
      { displayName: '华为浏览器', bundleName: 'com.huawei.hmos.browser', abilityName: 'MainAbility' },
      { displayName: '备忘录', bundleName: 'com.huawei.hmos.notepad', abilityName: 'MainAbility' },
      { displayName: '计算器', bundleName: 'com.huawei.hmos.calculator', abilityName: 'CalculatorAbility' }
    ]
  },
  {
    id: 'demo-office',
    name: '办公组合',
    description: '邮件、日历、文件，上午三件事',
    icon: '💼',
    tint: '#EAF7EF',
    apps: [
      { displayName: '电子邮件', bundleName: 'com.huawei.hmos.email', abilityName: 'EntryAbility' },
      { displayName: '日历', bundleName: 'com.huawei.hmos.calendar', abilityName: 'MainAbility' },
      { displayName: '文件管理', bundleName: 'com.huawei.hmos.filemanager', abilityName: 'MainAbility' }
    ]
  },
  {
    id: 'demo-read',
    name: '阅读组合',
    description: '书 + 书 + 备忘录，安静读一会儿',
    icon: '📖',
    tint: '#FFF4E5',
    apps: [
      { displayName: '华为阅读', bundleName: 'com.huawei.hmsapp.books', abilityName: 'MainAbility' },
      { displayName: '微信读书', bundleName: 'com.tencent.weread.hmos', abilityName: 'EntryAbility' },
      { displayName: '备忘录', bundleName: 'com.huawei.hmos.notepad', abilityName: 'MainAbility' }
    ]
  },
  {
    id: 'demo-media',
    name: '影音组合',
    description: '视频 · 音乐 · 图库，午间放松',
    icon: '🎬',
    tint: '#F3EBFF',
    apps: [
      { displayName: '华为视频', bundleName: 'com.huawei.hmos.videoplayer', abilityName: 'EntryAbility' },
      { displayName: '华为音乐', bundleName: 'com.huawei.hmsapp.music', abilityName: 'MainAbility' },
      { displayName: '图库', bundleName: 'com.huawei.hmos.photos', abilityName: 'com.huawei.hmos.photos.MainAbility' }
    ]
  },
  {
    id: 'demo-meeting',
    name: '会议组合',
    description: '会前看日程，会中随手记',
    icon: '🗓️',
    tint: '#FFEDEF',
    apps: [
      { displayName: '日历', bundleName: 'com.huawei.hmos.calendar', abilityName: 'MainAbility' },
      { displayName: '备忘录', bundleName: 'com.huawei.hmos.notepad', abilityName: 'MainAbility' },
      { displayName: '录音机', bundleName: 'com.huawei.hmos.soundrecorder', abilityName: 'MainAbility' }
    ]
  }
];

export function cloneDemoCombos(): Combo[] {
  const out: Combo[] = [];
  for (let i = 0; i < DEMO_COMBOS.length; i++) {
    out.push(copyCombo(DEMO_COMBOS[i]));
  }
  return out;
}

export function emptyApp(): AppEntry {
  return { displayName: '', bundleName: '', abilityName: '' };
}
