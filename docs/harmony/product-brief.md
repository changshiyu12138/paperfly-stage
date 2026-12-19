# PaperFly Lite 鸿蒙版 v0.1 · 产品简报

- 日期：2026-12-20 · Author: product-lead（Chief of Staff 只读分析）

## 目标

在 MatePad 11.5S（HarmonyOS 7.0）上交付首个可安装、可启动的 ArkTS/ArkUI 原生「工作台」：
启动页 + 应用组合（保存/编辑）+ 一键拉起（startAbility）+ 快捷入口。

## 「在 MatePad 11.5S 上调试通过」验收

- `hdc list targets` 列出设备；`hdc shell param get const.ohos.apiversion` 记下 API 版本。
- 干净 checkout → `hvigorw assembleHap` 产出签名 debug .hap；`hdc install` 成功。
- 3 次冷启动 ≤3s 进主界面且无 crash；5 分钟走查 0 crash。
- 走查：主界面 → 应用组合 → 一键拉起 → 快捷入口；退后台再回前台状态在。
- 证据：≥3 张真机截图 + 按 PID 过滤 hilog 无 FATAL/JS_ERROR；runbook 记构建、签名、安装命令。

## 范围

- **P0**：单 .hap 的 ArkTS Stage 工程；启动页 + 应用组合卡片 + 一键拉起 + 快捷入口；横屏平板布局；持久化「上次主卡」；README/runbook。
- **P1**：bundleManager 枚举应用图标/名称；Want 启动应用；接入 probe 实测结论；侧栏紧凑/仅图标；本地保存组合；最小权限声明。
- **P2**：12 种布局、拖拽分屏、自由窗口、跨应用归位、应用分身、高刷对齐、应用内更新、桌面快捷方式。
- **Non-goals**：移植 402 个 Java 文件或引用 Android 代码；跑 APK；系统级虚拟屏、他应用实时画面/窗口控制/输入注入；Shizuku/无线 ADB/Root 激活；上架 AppGallery；上游 PR。

## 默认口径（已获批准）

- D1 v0.1 = 可安装可演示的原生最小原型（PaperFly Lite）。
- D2 若审计确认第三方做不了他应用实时预览 → 接受降级。
- D3 只 fork 自用。
- D4 只针对这台 MatePad 11.5S / HarmonyOS 7.0。
- D5 签名由你本人用华为账号完成。
