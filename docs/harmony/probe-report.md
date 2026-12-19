# HarmonyOS 7 真机探针报告（task-5）

- 日期：2026-12-20 · Owner: engineering-lead
- 状态：**已构建，设备已连接，待签名 → 待真机执行（PENDING）** —— 尚无探针实测数据
- 探针工程：`harmony/probe/`（bundle `cn.paperfly.probe`）
- 关联：`docs/harmony/capability-audit.md`（待验证项）

## 0. 设备快照（hdc 读回，2026-12-20）

- `hdc list targets -v` → `<device-serial>  USB  Connected`
- `const.ohos.apiversion` = **26**；`const.ohos.fullname` = `OpenHarmony-7.0.0.111`
- `const.product.model` = `DMG-W00`；`const.product.software.version` = `TGR-W00G 7.0.0.111(SP18C00E111R2P2)`；`const.product.cpu.abilist` = `arm64-v8a`
- `hdc install -r entry-default-unsigned.hap` → `failed to install bundle. code:9568320 error: no signature file.`（未签名，符合预期）
- 尚无形材证书（`~/.ohos` 无，repo 无）→ **待用户在 DevEco Studio 里做自动签名（Signing Configs → Automatically generate signature）**

## 1. 环境与构建（已验证）

- DevEco Studio 26.0.1：`D:\Program Files\Huawei\DevEco Studio`（sdk-pkg.json: displayName HarmonyOS 26.0.1 / apiVersion 26 / 26.0.1.130）
- hdc 3.2.0f：`sdk\default\openharmony\toolchains\hdc.exe`；hvigor 6.26.22：`tools\hvigor\bin\hvigorw.bat`
- 构建命令（在 `harmony/probe`）：

```powershell
$env:DEVECO_SDK_HOME = "D:\Program Files\Huawei\DevEco Studio\sdk"
$env:NODE_HOME       = "D:\Program Files\Huawei\DevEco Studio\tools\node"
$env:JAVA_HOME       = "D:\Program Files\Huawei\DevEco Studio\jbr"
& "D:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.bat" assembleHap --mode module -p product=default -p module=entry@default
```

- 结果：**BUILD SUCCESSFUL**（exit 0，2026-12-20 01:43）
- 产物（**未签名**）：`harmony/probe/entry/build/default/outputs/default/entry-default-unsigned.hap`（154,900 B，sha256 `02F03EF0862155BE3E0E57AB7370C7D9AE13389F8F7B644ACE99F330D9DAD915`）
- 警告：`Will skip sign 'hos_hap'. No signingConfigs profile is configured in current project.`
- 编译期 ArkTS 警告（符合预期，故意调用受限 API 以测 201）：ProbeRunner.ets:172 `GET_BUNDLE_INFO_PRIVILEGED`；:203/:212 `ACCESS_VIRTUAL_SCREEN`

## 2. 真机执行步骤（等平板连接后）

1. DevEco Studio → Project Structure → Signing Configs → 勾 Automatically generate signature（用户华为账号）→ 签名 `entry-default-signed.hap`
2. `hdc install -r <signed.hap>` → `hdc shell aa start -b cn.paperfly.probe -a EntryAbility`
3. 页面上点「▶ 运行全部探针」→ 等结果列表出现
4. `hdc shell "hilog | grep PaperFlyProbe"` 存原始行
5. 把下表「结果」列填上（PASS / FAIL / 原始码），并回填本报告 §3

## 3. 结果表（PENDING — 待填）

| ID | 探针 | 期望 / 判定 | 结果（待填） |
|---|---|---|---|
| P1.1 | `canIUse('SystemCapability.Window.SessionManager')` | true=支持 SessionManager | PENDING |
| P1.2 | `deviceInfo.sdkApiVersion` / productModel / osFullName | 预期 sdkApiVersion=26 | PENDING |
| P1.3 | `floatView.isFloatViewEnabled()` | API 26 新增；true=闪控窗可用 | PENDING |
| P1.4 | `window.getLastWindow(context).isInFreeWindowMode()` | 当前是否自由窗状态 | PENDING |
| P1.5 | `window.createSubWindowWithOptions('probe-sub',{title,decorEnabled:true})` | 成功=可创子窗；失败记录 code | PENDING |
| P2.1 | `screenshot.capture({displayId:0})` ×10 | 重点看 201 权限 / 时延 / fps / bytes | PENDING |
| P2.2 | `screenshot.pick()` | Tablet 预期 801（仅 PC/2in1） | PENDING |
| P2.3 | `accessibility.isOpenAccessibilitySync()` | 当前无障碍开关 | PENDING |
| P3.1 | `backgroundTaskManager.startBackgroundRunning(DATA_TRANSFER)` | resolved=PASS；随后切后台 5 分钟看存活 | PENDING |
| P4.1 | AccessibilityExtensionAbility | 需另装扩展并开启无障碍；未实现 injectGesture 调用 | PENDING（说明项） |
| P5.1 | `bundleManager.getBundleInfo(别包)` | 预期 201（需 GET_BUNDLE_INFO_PRIVILEGED） | PENDING |
| P5.2 | `bundleManager.getBundleInfoForSelf()` | 自查询应 PASS | PENDING |
| P5.3 | `startAbility` 5 个候选 App（MainAbility） | 会真实切前台；记录 started n/5 + 各 code | PENDING |
| P5.4 | `display.createVirtualScreen(...)` | 预期 201（ACCESS_VIRTUAL_SCREEN）/801 | PENDING |

## 4. 结果如何影响审计结论（判读口径）

- **P2.1 PASS 且可持续**（能 `screenshot.capture`、时延可接受）→ 单卡低频「截图预览」POC 才值得做；仍需 CUSTOM_SCREEN_CAPTURE 可获授（201→PASS 即通过）。
- **P1.3 / P1.5 为 false/失败** → 闪控窗 / 子窗路线关闭，只剩 Lite 的「应用组合 · 一键拉起」。
- **P5.4 返回 201/801** → 证实 `ACCESS_VIRTUAL_SCREEN` 不对普通平板开放（虚拟屏实时卡片正式判死）。
- **P5.1 201** → 其他 App 的 bundleName 查询也不可用，演示数据只能用户手填。
- **P3**：长时任务若能获批 → 只能支持短时后台，不支持无界面常驻。

## 5. 备注

- 探针只做只读查询 + 一次性 API 调用，不改系统设置；P5.3 会实际拉起 5 个候选 App（正常）。
- 权限声明（探针 module.json5）：`KEEP_BACKGROUND_RUNNING`、`CUSTOM_SCREEN_CAPTURE`（+ `backgroundModes: ["dataTransfer"]`）。是否可获授本身就是探针要回答的问题。
- 探针尚未运行前，本文件所有「结果」均为 PENDING，不得当作实测结论引用。
