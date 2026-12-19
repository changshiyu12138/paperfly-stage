# 上游许可证与安全合规预审（fork 前）

- 日期：2026-12-20 · Author: security-lead（Chief of Staff 只读分析）
- 上游：businiaoyo/paperfly-stage @ fb513ae (V1.4.9)

## 1. 许可证

- `gh api repos/businiaoyo/paperfly-stage` → **license: null**；根目录无 LICENSE/COPYING；README 无许可声明。
- GitHub Docs (Licensing a repository)：没有 license = 默认版权，保留所有权利。
- GitHub ToS §D.5 "License Grant to Other Users"：公开仓库只授予「通过 GitHub fork」的使用/展示/复制权 —— 不是版权许可，不授予对外分发演绎作品的权利。
- **裁决：fork 步骤 GO（私人学习）；HarmonyOS port GO-WITH-CONDITIONS（私有研究）；对外发布 port = NO-GO（需作者书面许可）。**
- 做法：fork 保留 upstream URL + commit；加 NOTICE 写「no licence — private study only」；不要自加 license；不要对外分发源码 / 移植代码 / APK。
- 第三方：third_party/libadb-android-bc 是 GPL-3.0-or-later OR Apache-2.0（UPSTREAM.md 选 Apache-2.0，保留 COPYING/LICENSES/SPDX、声明改动）；Shizuku MIT；BouncyCastle 1.84 notices 保留。

## 2. 密钥 / 凭据 / CI 扫描

- 全历史扫描（56 commits，92,145 diff 行）→ 0 泄漏（测试 fixture 除外）。
- 无 .env / local.properties / *.jks / *.p12 / *.pem；.gitignore 已覆盖。
- 无 GitHub Actions（.github 只有 issue templates）。

## 3. 不要带过来的 Android 特权面

AndroidManifest 权限：INTERNET, ACCESS_NETWORK_STATE, CHANGE_WIFI_MULTICAST_STATE, FOREGROUND_SERVICE, FOREGROUND_SERVICE_CONNECTED_DEVICE, POST_NOTIFICATIONS, REQUEST_INSTALL_PACKAGES。
导出组件：BridgeProvider (exported=true, 仅代码校验 uid)、WorkbenchShizukuProvider (INTERACT_ACROSS_USERS_FULL)。
代码级：Shizuku UserService、无线 ADB pairing、su root、hidden-API 反射、InputManagerGlobal.injectInputEvent、activity-task / virtual-display 控制 → 事实上的 device-control agent。

**HarmonyOS 最小权限白名单**：ohos.permission.INTERNET（仅在保留更新检查时）、GET_NETWORK_INFO、KEEP_BACKGROUND_RUNNING、GET_BUNDLE_INFO。
**禁止**：CAPTURE_SCREEN / SYSTEM_FLOAT_WINDOW / INSTALL_BUNDLE / MANAGE_ABILITIES / 任何 system_basic / system_core / ACL 权限；不做 Shizuku / ADB / root 等价物；不做输入注入 / 屏幕捕捉。

## 4. Guardrails / 实现后门禁

- 绝不提交：华为签名证书 (.p12/.cer/.p7b)、provisioning profile、签名密码、设备 serial / HDC ID、adbkey、local.properties、.env*、token。
- 门禁：gitleaks 扫描；module.json5 权限 diff（拒绝 system_basic/system_core）；依赖许可证清单（ohpm lockfile / libadb / Shizuku / BouncyCastle notices）；device-control API 复核；exported-Ability 审计。

## 5. 裁决

- Fork step: **GO** — 由 GitHub ToS §D.5 允许；保持私有研究。
- HarmonyOS port: **GO-WITH-CONDITIONS** — 私有研究；clean-room 最小权限；对外发布 **NO-GO**。
