# HarmonyOS 适配工作区

本目录是 `harmony-os` 分支的鸿蒙化适配文档与后续代码的入口。

## 状态（2026-12-20）

| 步骤 | 状态 | 备注 |
|---|---|---|
| Fork | ✅ 完成 | https://github.com/changshiyu12138/paperfly-stage（parent: businiaoyo/paperfly-stage） |
| 本地副本 | ✅ 完成 | 分支 `harmony-os` @ 118e42c（基于 upstream `fb513ae`） |
| 能力审计 | ✅ 完成 | [capability-audit.md](capability-audit.md) — **1:1 移植 No-Go；PaperFly Lite 可行** |
| 安全/许可 | ✅ 完成 | [security-review.md](security-review.md) — 私有研究 OK，对外发布 NO-GO |
| 环境 | ✅ 完成 | DevEco Studio 26.0.1 已装；hdc（无线）已连 MatePad 11.5S（DMG-W00 / API 26 / 7.0.0.111）；自动签名 OK，已 `hdc install` 成功 → [env-runbook.md](env-runbook.md) |
| 探针 App | ✅ 已写 · 已构建（未上机运行） | `harmony/probe` → `entry-default-unsigned.hap`；结果表 PENDING → [probe-report.md](probe-report.md) |
| v0.1 | ✅ 已上机（功能不达标） | 可安装可启动；启动页/应用组合可用；但「一键拉起」只是逐个全屏打开，**没有多应用同屏并列** → [app/README.md](../harmony/app/README.md) · [product-brief.md](product-brief.md) |
| v0.2 分屏实验 | ❌ 失败（代码已回退） | [v0.2-split-experiment.md](v0.2-split-experiment.md) — `StartOptions.windowMode` 跨应用被忽略/201，无分屏 |

## 结论一句话

HarmonyOS 5.0+ 不跑 Android APK；上游核心（虚拟屏实时预览/切主/分屏）依赖 Shizuku/无线 ADB 等
系统特权，普通三方鸿蒙应用做不了。**可选路线：PaperFly Lite v0.1 = 应用组合 + 一键拉起 + 启动页 +
快捷入口**，并用真机探针验证 screenshot / floatView / Accessibility 等「待验证」项。

## 许可提示

上游仓库没有 LICENSE（license=null）。本 fork 仅用于私人学习（见仓库根 `NOTICE`），
不得对外分发衍生作品；如需公开，先取得作者书面许可。详见 security-review.md。
