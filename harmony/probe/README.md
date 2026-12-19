# 纸飞探针 · PaperFly Probe (task-5)

HarmonyOS 7 / API 26 的 ArkTS · ArkUI Stage 单页探针 App，用真机数据裁决能力审计里「待验证」的项（P1–P5）。

- bundleName：`cn.paperfly.probe`；EntryAbility：`EntryAbility`；单页 `pages/Index`
- 页面上有「▶ 运行全部探针」按钮 → 逐项列表（PASS / FAIL / INFO / ERROR + 原始码），同时 `hilog` 标签 `PaperFlyProbe`
- 结果汇总：`hdc shell "hilog | grep PaperFlyProbe"`

## 探针项

| ID | 项目 | 期望 / 判定 |
|---|---|---|
| P1.1 | `canIUse('SystemCapability.Window.SessionManager')` | true=支持 SessionManager 能力域 |
| P1.2 | `deviceInfo.sdkApiVersion` / productModel / osFullName | 预期 26（API 26 = HarmonyOS 7） |
| P1.3 | `floatView.isFloatViewEnabled()` | API 26 新增闪控窗是否可用 |
| P1.4 | `window.getLastWindow(context).isInFreeWindowMode()` | 当前是否自由窗口状态 |
| P1.5 | `window.createSubWindowWithOptions(...)` | 成功=可创子窗；失败看 code（1300002/801…） |
| P2.1 | `screenshot.capture({displayId:0})` ×10 | ok 计数 / avgMs / bytes / firstErr（重点看 201 权限） |
| P2.2 | `screenshot.pick()` | Tablet 预期 801（文档：仅 PC/2in1） |
| P2.3 | `accessibility.isOpenAccessibilitySync()` | 当前无障碍开关状态 |
| P3.1 | `backgroundTaskManager.startBackgroundRunning(DATA_TRANSFER)` | resolved=PASS；随后切后台 5 分钟观察是否存活 |
| P4.1 | AccessibilityExtensionAbility 说明 | 需另装并开启无障碍；injectGesture 未在本页直接调用 |
| P5.1 | `bundleManager.getBundleInfo(别包)` | 预期 201（需 GET_BUNDLE_INFO_PRIVILEGED） |
| P5.2 | `bundleManager.getBundleInfoForSelf()` | 自查询应 PASS |
| P5.3 | `startAbility` 5 个候选 App（MainAbility） | 会真实切到前台；记录 started n/5 与各 code |
| P5.4 | `display.createVirtualScreen(...)` | 预期 201（需 ACCESS_VIRTUAL_SCREEN）/ 801 |

## 权限声明

`probe/entry/src/main/module.json5` 里声明了两个测试用权限：

- `ohos.permission.KEEP_BACKGROUND_RUNNING`（P3 长时任务需要；+ ability `backgroundModes: ["dataTransfer"]`）
- `ohos.permission.CUSTOM_SCREEN_CAPTURE`（P2 screenshot.capture 需要）

两者在真机上是否可获授（尤其 CUSTOM_SCREEN_CAPTURE 受限）本身就是探针要回答的问题。

## 构建（已验证，2026-12-20）

```powershell
$env:DEVECO_SDK_HOME = "D:\Program Files\Huawei\DevEco Studio\sdk"
$env:NODE_HOME       = "D:\Program Files\Huawei\DevEco Studio\tools\node"
$env:JAVA_HOME       = "D:\Program Files\Huawei\DevEco Studio\jbr"
cd D:\github\paperfly-stage\harmony\probe
& "D:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.bat" assembleHap --mode module -p product=default -p module=entry@default
```

结果：`BUILD SUCCESSFUL`（exit 0）。
产物（未签名）：`harmony\probe\entry\build\default\outputs\default\entry-default-unsigned.hap`（154,900 bytes，sha256 `02F03EF0862155BE3E0E57AB7370C7D9AE13389F8F7B644ACE99F330D9DAD915`）。

编译期 ArkTS 警告（预期，因为故意调受限 API 来测 201）：`ProbeRunner.ets:172` GET_BUNDLE_INFO_PRIVILEGED、`:203/:212` ACCESS_VIRTUAL_SCREEN。

## 使用

1. DevEco 自动签名后 `hdc install -r <probe-signed.hap>`；`hdc shell aa start -b cn.paperfly.probe -a EntryAbility`
2. 点「运行全部探针」，等列表出现，再 `hdc shell "hilog | grep PaperFlyProbe"` 留存原始行。
3. 把结果抄进 `docs/harmony/probe-report.md`。
4. P3 运行后按 Home 键切后台 5 分钟再回来；P5.3 会依次拉起 5 个候选 App（属正常）。

## 未验证

- 设备已连接（`<device-serial>`，API 26，DMG-W00）；未签名 hap `hdc install` 报 9568320 no signature file → 待 DevEco 自动签名后运行；探针结果 PENDING。
