# HarmonyOS 7 能力审计与 PaperFly 移植架构判定

- 日期：2026-12-20
- 作者：engineering-lead（Chief of Staff 只读分析）
- 结论：**No-Go 1:1 移植；Conditional Go 做「PaperFly Lite v0.1」。**

## 平台事实

- HarmonyOS 7 = **API 26**（26.0.1 于 2026-11-30，26.0.0 于 2026-08-28）；配套 DevEco Studio 26.0.1。
- 应用模型：ArkTS / ArkUI **Stage 模型**（UIAbility），安装包 **.hap**。
- HarmonyOS 5.0+ 官方 FAQ：不再兼容 Android 系统，只运行 hap 应用。→ 不是移植，是原生重写。

## 能力矩阵（上游机制 → HarmonyOS 7 判定）

| # | 上游机制 | 上游证据 | HarmonyOS 7 能力 | 判定 |
|---|---|---|---|---|
| 1 | 实时卡片预览（VirtualDisplay Surface 直喂） | LiveWindowEngine.java:29；LiveDisplay.java:125,200 | display.createVirtualScreen 需 ACCESS_VIRTUAL_SCREEN（系统权限） | 不可行（系统权限） |
| 2 | 截屏轮询退路 | 上游明确不用 | screenshot.capture 需 CUSTOM_SCREEN_CAPTURE（22+）/CUSTOM_SCREEN_RECORDING；仅全屏；pick 仅 2in1 | 待验证 |
| 3 | 点按切主 | LiveWindowEngine.java:415,1180 | 无三方 API 重排他人任务；应用任务管理模型仅系统应用开放 | 不可行 |
| 4 | 分屏 / 12 种布局 | ParallelLayout.java:15-27；StageLayout.java | 智慧多窗由用户触发；App 只能 setSupportedWindowModes 管自己 | 不可行 |
| 5 | 自由窗口 | WorkspaceCard.java:20 | 自己可入自由窗口；createSubWindowWithOptions 仅自由窗口设备；floatView 26.0.0 需 FLOAT_VIEW（受限，每 App 1 个，只显示自己内容） | 部分可做 |
| 6 | 跨应用归位 | LiveTaskHandoff.java:13,377-386 | 不能移动他人 task；startAbility(Want) 可拉起 | 不可行（可退化为深链） |
| 7 | 应用组合 | WorkspaceCodec / WorkspaceDefinition | Preferences/RDB + startAbility | **可做** |
| 8 | 分身多开 | CloneApplications.java:133 | multiAppMode 仅对自己 App 生效 | 不可行 |
| 9 | 免 Root 激活 | Activation.java:47-60；ShizukuActivation.java:222 | 无 Shizuku 等价物、无 app 可用的 shell/uid 2000 | 不可行 |
| 10 | 输入注入 | LiveWindowEngine.java:1227-1269 | inputEventClient 需 CONTROL_DEVICE（且三联动仅 2in1）/ AccessibilityExtensionAbility 待验证 | 需系统权限 / 待验证 |
| 11 | 高刷虚拟屏 | LiveDisplay.java:117,187 | 仅可读 display 信息；无三方设刷新率 API | 不可行 |
| 12 | 应用内更新 | GitHubRelease.java:13；UpdateClient.java | 仅 AppGallery updateManager；GitHub 自升级不可行 | 部分可做 |
| 13 | 后台常驻 | AndroidManifest.xml:6-7,51 | backgroundTaskManager 特定 backgroundModes，有限 | 有限可做 |
| 14 | 已装 App 查询 | AppCatalog.java:284 | GET_BUNDLE_INFO_PRIVILEGED（受限）/ queryAbilityInfo 待验证 | 需系统权限 / 待验证 |
| 15 | 最近任务 | RecentTaskAccess.java:36 | 应用任务管理仅系统应用 | 不可行 |

**一句话**：正常三方可做 ≈ 5%（应用组合、一键拉起、自己的窗口）。其余 95% 不可行或需系统权限。

## 推荐架构（v0.1）

ArkTS + ArkUI，Stage 模型，单 HAP，零 native，无 ohpm 三方依赖：

```
entry/src/main/ets/
  entryability/EntryAbility.ets
  pages/Home.ets
  components/{ComboCard,AppPicker,Dock}.ets
  model/{Workspace,Combo,AppRef}.ets
  data/WorkspaceRepo.ets      // Preferences / relationalStore
  service/LaunchService.ets   // startAbility(want)
```

compatibleSdkVersion 26.0.x。

## 分期

- P0 真机探针（见下）
- v0.1 = 应用组合 + 一键拉起 + 启动页 + 快捷入口
- P1 screenshot POC（探针通过才做）
- P2 只有拿到华为系统权限 / 预装合作才谈 virtual-display 对等版

## Top 风险

1. 权限墙（最高）：无 shell uid、无 Shizuku/ADB 等价物 → 核心 ~70–95% 功能不可建。
2. screenshot.capture 的 CUSTOM_SCREEN_CAPTURE 是否给普通开发者、是否逐次弹同意、能否 1–2 fps、安全窗是否黑屏。
3. FLOAT_VIEW / CONTROL_DEVICE 都是受限开放（system_basic/ACL 审批）。
4. 机型：MatePad 11.5S 是否支持自由多窗 / 对应 SysCap 需真机 canIUse。
5. API 26 新（26.0.1 是 2026-11-30 快照）；多处只能引社区帖。

## 5 个真机探针

- P1 canIUse('SystemCapability.Window.SessionManager') + deviceInfo.sdkApiVersion + floatView.isFloatViewEnabled() + isInFreeWindowMode() + createSubWindowWithOptions
- P2 CUSTOM_SCREEN_CAPTURE → screenshot.capture ×10：201 / 时延 / fps / 安全窗
- P3 startBackgroundRunning（dataTransfer/audioPlayback）后台 5 分钟
- P4 AccessibilityExtensionAbility + injectGesture 点第三方 App
- P5 bundleManager.getBundleInfo(他包) → 201?；queryAbilityInfo / startAbility 5 个常用 App；display.createVirtualScreen 201/801

## 来源

- HarmonyOS 7 官网: https://consumer.huawei.com/cn/harmonyos-7/
- 全部版本清单: https://developer.huawei.com/consumer/cn/doc/doccenter-release-notes/overview-allversion
- window API: https://developer.huawei.com/consumer/cn/doc/doccenter-references/api/arkts-apis-window-window
- screenshot: https://developer.huawei.com/consumer/cn/doc/doccenter-references/api/js-apis-screenshot
- inputEventClient: https://developer.huawei.com/consumer/cn/doc/doccenter-references/api/js-apis-inputeventclient
- floatView: https://developer.huawei.com/consumer/cn/doc/doccenter-capabilities/float-view-guide
- app-clone: https://developer.huawei.com/consumer/cn/doc/doccenter-getting-started/app-clone
