# 采集器与导出脚本

本目录是上音 App v4.1.2 测试版「内置样本采集」的实现与导出工具。

## 文件

| 文件 | 说明 |
| --- | --- |
| `SampleCollector.kt` | App 内采集器（Kotlin），挂在 `CloudFlowRunner` 流程上自动采集 |
| `pull_samples.ps1` | 采集包导出脚本：从手机 `adb pull` 会话目录到本地 |

## 采集器行为（SampleCollector.kt）

- **默认关闭**：开关存于 `shangyin_prefs` 的 `sample_collect_enabled`，主界面网易云卡片下方可切换。
- **落盘位置**：`/sdcard/Android/data/com.shangyin.auto/files/samples/session_<yyyyMMdd_HHmmss>/`
  - `events.jsonl`：一行一条事件（字段见 `../schema/events.schema.json`）
  - `shots/`：截图 JPEG（质量 82），命名 `<seq>_<stage>.jpg`
  - `manifest.md`：人读汇总，每 20 条事件刷新一次
- **脱敏**：手机号（`1[3-9]\d{9}`）、邮箱、身份证（17 位 + X）、长数字串（≥11 位）打码；文案含「余额 / 支付 / 账号 / 密码 / 订单号 / 银行卡 / 身份证」直接丢弃；每事件最多保留 24 条关键文案。
- **通道标记**：记录 `channel` 字段（`A11Y` / `SHIZUKU`），便于按通道比对执行差异。
- **仅本机**：不做任何网络上传；一键导出生成 `shangyin_samples_<时间戳>.zip`，Shizuku 可用时同时复制到 `/sdcard/Download/`。

## 导出脚本用法（pull_samples.ps1）

```powershell
# 默认：自动取唯一在线设备，拉到 ./pulled/<时间戳>/
powershell -ExecutionPolicy Bypass -File pull_samples.ps1

# 指定设备与目标目录
powershell -ExecutionPolicy Bypass -File pull_samples.ps1 -Serial <设备序列号> -Dest D:\samples_out

# 拉取指定会话目录
powershell -ExecutionPolicy Bypass -File pull_samples.ps1 -Session session_20261130_142913
```

脚本做的事：

1. 定位 `adb`（PATH 或默认 SDK 路径）
2. `adb ls /sdcard/Android/data/com.shangyin.auto/files/samples/` 列出会话目录
3. 对目标会话执行 `adb pull`，保持 `shots/` 子目录结构
4. 打印事件行数与截图张数，便于核对完整性
