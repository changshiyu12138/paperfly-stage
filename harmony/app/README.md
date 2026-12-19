# PaperFly Lite for HarmonyOS 7 (v0.1)

纸飞工作台 Lite —— HarmonyOS 7 / API 26 的 ArkTS · ArkUI **Stage 模型** 最小原生原型。

> 审计结论（docs/harmony/capability-audit.md）：1:1 移植 No-Go；普通三方 App 只做「应用组合 · 一键拉起 · 快捷入口」。本工程即该 Lite 范围。

## 功能（v0.1）

- **启动页**：欢迎语 + 「继续上次」主卡 + 应用组合 / 快捷入口入口
- **应用组合**：卡片列表；**新建 / 编辑 / 删除**组合（可改名称、描述、图标、每项应用的 displayName / bundleName / abilityName）
- **一键拉起**：`UIAbilityContext.startAbility(Want)` 逐个拉起组合内应用；成功的应用记为「上次主卡」
- **快捷入口**：所有组合里出现过的应用去重后的快捷 pill；点击直接拉起
- **本地持久化**：ArkData Preferences（store `paperfly_lite_store`）保存组合、上次主卡
- **内置 5 套演示组合**：学习 / 办公 / 阅读 / 影音 / 会议，各 2–3 个应用
- 平板横屏：左侧栏（272vp）+ 主区；卡片 Grid/List 双列

**不包含**（审计判不可行或需系统权限）：实时预览（虚拟屏）、点按切主、分屏编排 / 12 布局、自由窗口编排、跨应用归位、分身多开、免 Root 激活、应用内更新。
**权限**：不申请任何受限权限，`module.json5` 无 `requestPermissions` 块。

## 目录

```
harmony/app/
├─ build-profile.json5          # compatibleSdkVersion 26.0.0 / targetSdkVersion 26.0.0
├─ hvigorfile.ts  oh-package.json5  hvigor/hvigor-config.json5
├─ AppScope/app.json5           # bundleName: cn.paperfly.stage.lite, versionName 0.1.0
├─ AppScope/resources/base/...  # app_icon + app_name 纸飞工作台 Lite
└─ entry/
   ├─ build-profile.json5  hvigorfile.ts  oh-package.json5
   └─ src/main/
      ├─ module.json5           # EntryAbility (exported, home skill), pages=$profile:main_pages
      ├─ resources/base/...     # string/color/media(startIcon, layered_image)/profile/main_pages.json
      └─ ets/
         ├─ entryability/EntryAbility.ets
         ├─ pages/Index.ets     # 启动页 / 应用组合 / 快捷入口 / 编辑器 overlay
         ├─ components/ComboCard.ets
         ├─ model/Models.ets    # AppEntry / Combo / LastCard
         ├─ model/DemoData.ets  # 5 套内置演示组合
         ├─ data/WorkspaceRepo.ets  # Preferences 持久化
         └─ service/LaunchService.ets # startAbility(Want)
```

## 构建（已验证，2026-12-20）

环境：DevEco Studio 26.0.1 (`D:\Program Files\Huawei\DevEco Studio`)，SDK 26.0.1 / apiVersion 26，hvigor 6.26.22。

```powershell
$env:DEVECO_SDK_HOME = "D:\Program Files\Huawei\DevEco Studio\sdk"
$env:NODE_HOME       = "D:\Program Files\Huawei\DevEco Studio\tools\node"
$env:JAVA_HOME       = "D:\Program Files\Huawei\DevEco Studio\jbr"
cd D:\github\paperfly-stage\harmony\app
& "D:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.bat" assembleHap --mode module -p product=default -p module=entry@default
```

结果：`BUILD SUCCESSFUL`（exit 0）。
产物（未签名）：

`harmony\app\entry\build\default\outputs\default\entry-default-unsigned.hap`
（256,438 bytes，sha256 `ECB1FD744862A96146284ED0784036B6973858AB0E626DE8450CF77454DFBF4E`）

警告：`Will skip sign 'hos_hap'. No signingConfigs profile is configured in current project.`

## 签名 / 安装（待设备连接后由用户完成）

未签名 .hap 不能直接 `hdc install`（9568320/9568322）。用 DevEco Studio 自动签名：

1. USB 连接 MatePad 11.5S → 设备允许 USB 调试 → `hdc list targets` 应出现设备。
2. DevEco Studio → File → Project Structure… → Project → Signing Configs → 勾 **Automatically generate signature** → Sign In（用户华为账号）→ OK。
3. 或 CLI：`hdc install -r <签名后的 entry-default-signed.hap>`；启动：
   `hdc shell aa start -b cn.paperfly.stage.lite -a EntryAbility`
4. 抓日志：`hdc shell "hilog | grep PaperFlyLite"`

## 数据说明

- 演示组合里的 `bundleName` / `abilityName` 是 HarmonyOS 7 常见系统应用的**候选取值**，不保证本机一致；
  真机上若某项拉起失败（如错误码 16000001），点该组合「编辑」改成实际值即可。
- 可用 `hdc shell bm dump -a` / `aa dump -a` 查本机真实包名 / ability 名。
- Preferences 键：`combos_v1`（JSON Combo[]）、`last_card_v1`（LastCard JSON）；`恢复演示数据` 可一键重置组合。

## 已知问题 / 未验证

- 设备已连接（2026-12-20：`hdc list targets -v` → `<device-serial>`，API 26，DMG-W00）。未签名 `hdc install -r` 报 `9568320 no signature file`（符合预期；证书尚无，待用户在 DevEco 自动签名）。
- 未在真机走查：3 次冷启 ≤3s / 5 分钟 0 crash / 截图等验收项 pending。
- `Date.now()` 生成的 combo id 仅本地用；跨设备无冲突。
- 演示 bundleName 未按本机校验。
