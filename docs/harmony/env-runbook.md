# HarmonyOS 7 开发环境 + MatePad 11.5S 真机调试 Runbook

- 日期：2026-12-20 · Author: operations-lead（Chief of Staff 只读分析）
- 目标：DevEco Studio 26.0.1 + hdc + MatePad 11.5S（HarmonyOS 7.0 / API 26）真机调试通路

## 0. 本机现状（2026-12-20 01:40 更新：DevEco 已装好）

- ✅ **DevEco Studio 26.0.1 已安装**：`D:\Program Files\Huawei\DevEco Studio`（build `DS-261.23567.138.36.2601450`）
  - SDK：`sdk\default\sdk-pkg.json` → HarmonyOS 26.0.1 / apiVersion 26 / 26.0.1.130
  - hdc：`sdk\default\openharmony\toolchains\hdc.exe` → `Ver: 3.2.0f`
  - hvigor：`tools\hvigor\bin\hvigorw.bat`；ohpm：`tools\ohpm`
  - 安装包下载目录：`C:\Users\csy\Downloads\devecostudio-windows-26.0.1.450`
- 还没加 PATH（用全路径调用即可）；旧残留：`C:\Users\csy\.hvigor\daemon\log\5.15.2\`、`.ohpm\.ohpmrc`、`.harmony\hdckey{,.pub}`。
- ⏳ 平板还没连接（等用户开开发者选项→USB 调试→允许）
- 签名：未做（等设备连接后 DevEco 自动签名 Sign In）

## 1. 下载并安装 DevEco Studio（你去点）

1. 打开 https://developer.huawei.com/consumer/cn/download/ → 用华为账号登录。
2. 选 **DevEco Studio** → Windows 版：**26.0.1 Release (26.0.1.450, 2026-11-30)**，内置 HarmonyOS SDK 26.0.1（API 26.0.1）。
   - 稳健回退：26.0.0.865（2026-10-31）+ SDK 26.0.0。
   - 同页还有「命令行工具」(Command Line Tools)：解压后把 `command-line-tools\bin` 加 PATH，hdc 在 `…\sdk\default\openharmony\toolchains\hdc.exe`。
3. 安装到 D:（如 `D:\DevEcoStudio`，避开空格/中文路径）。官方要求：Win10/11 64 位、16GB RAM、100GB 磁盘。C: 只有 58.5GB → 不要装 C:。
4. 首次启动 Diagnostics 看开发环境是否 OK。

## 2. hdc（设备连接工具）

- 路径：`<DevEco Studio>\sdk\default\openharmony\toolchains\hdc.exe`
- 把该目录加入 PATH（新开终端）→ `hdc -v` / `hdc checkserver`
- 常用命令：

```
hdc list targets -v
hdc shell param get const.ohos.apiversion
hdc shell param get const.product.model
hdc shell param get const.product.cpu.abilist
hdc shell param get const.product.software.version
hdc shell hidumper -s RenderService -a screen
hdc install -r D:\out\entry-default-signed.hap
hdc shell aa start -b <bundle> -a EntryAbility
hdc hilog
hdc file send D:\test.txt /data/local/tmp/
hdc tconn <ip>:<port>
```

## 3. 平板端：开发者选项（HarmonyOS 7）

1. 设置 → 关于本机 → 连点「软件版本」7 次 → 开启开发者选项 → 确认（可能要 PIN）→ 设备会自动重启。
2. 设置 → 系统 → 开发者选项 → 打开「USB 调试」（或同一 Wi-Fi 的「无线调试」）。
3. USB 线连电脑（数据线，直插 PC 口）→ 平板弹「允许 USB 调试」→ 允许（选「始终信任」）。
   - 弹窗丢了：PC 上 `hdc kill -r` 再试；「清除受信任设备」可撤销。
4. PC 上 `hdc list targets` 应出现设备；无线：`hdc tconn IP:port`。

## 4. 调试签名（必做）

- **未签名的 .hap 不能 `hdc install`**（报 9568320 no signature file / 9568322 signature verification failed）。
- 自动签名：连接设备 → File → Project Structure… → Project → Signing Configs → 勾「Automatically generate signature」→ OK → 若未登录点 **Sign In** → 用华为账号登录（用户本人操作）→ IDE 生成 .p12/.csr/.cer/.p7b（含设备 UDID）。26.0.1 起存 `.sign/sign-config.json5`。
- PC 时钟须为北京时间 UTC+8。

## 5. 首触检查清单（装好 hdc 后按序敲）

```
hdc -v ; hdc checkserver
hdc list targets -v
hdc shell param get const.ohos.apiversion      # 期望 26.0.x
hdc shell param get const.product.model         # 读真实型号（如 TGR-W00）
hdc shell param get const.product.cpu.abilist   # 期望 arm64-v8a
hdc shell param get const.product.software.version
hdc shell hidumper -s RenderService -a screen   # 期望 2800×1840
hdc shell bm dump -a
```

若 `hdc list targets` 是 `[Empty]`：查 USB 调试授权 → `hdc kill -r` → 重插。

## 6. MatePad 11.5S 参考

- 11.5″ IPS 2800×1840，291 ppi，30–144Hz 自适应，8/12GB RAM，8800mAh，515g。
- 2024 型号：TGR-W00（Wi-Fi）/ TGR-W10（柔光版）/ DMG-W00（灵动款）；真实型号以 `const.product.model` 为准。
- 官方 HarmonyOS 7 升级机型列表（consumer.huawei.com/cn/support/harmonyos/models-7/）包含 2025 全系与 2024 公测版。

## 7. 参考链接

- DevEco Studio: https://developer.huawei.com/consumer/cn/deveco-studio/
- 下载中心: https://developer.huawei.com/consumer/cn/download/
- 版本概览 26.0.1: https://developer.huawei.com/consumer/cn/doc/doccenter-release-notes/overview-2601
- 安装文档: https://developer.huawei.com/consumer/cn/doc/doccenter-deveco-studio/ide-software-install
- 命令行工具: https://developer.huawei.com/consumer/cn/doc/doccenter-deveco-studio/ide-commandline-get
- hdc: https://developer.huawei.com/consumer/cn/doc/doccenter-capabilities/hdc
- 开发者选项: https://developer.huawei.com/consumer/cn/doc/doccenter-deveco-studio/ide-developer-mode
- 自动签名: https://developer.huawei.com/consumer/cn/doc/doccenter-deveco-studio/ide-signing-auto
