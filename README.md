# 上音训练样本库（shangyin-train-samples）

本仓库用于存放**上音 App（`com.shangyin.auto`）**的 UI 自动化训练 / 调试样本，当前包含一组**网易云音乐「看广告领免费听时长」真机流程样本**，对应主工程 `niezhenhao/shangyin-auto` 的 **v4.1.2 测试版**（`CloudFlowRunner` 状态机）。

- 主工程：https://github.com/niezhenhao/shangyin-auto （Gitee 镜像：https://gitee.com/hejncdjd/shangyin-auto）
- 本仓库：https://github.com/niezhenhao/shangyin-train-samples
- 样本采集日期：2026-11-30
- 采集方式：真机 adb 手工驱动（不启动上音 App，逐屏截图 + 记录前台包名/Activity），设备分辨率 1200x2652

---

## 1. 目录结构

```
shangyin-train-samples/
├── README.md                       # 本文件：仓库说明 / 数据格式 / 脱敏声明
├── data/
│   └── netease_ads/                # 网易云音乐广告流程样本（一次完整会话）
│       ├── manifest.md             # 人读采集说明：环境、关键坐标、阶段时间线、五次实测对比、结论
│       ├── _mapping.json           # 截图序号 → 文件名 / 时刻 / 阶段标签 的映射
│       ├── _raw_log_1.json         # 采集时的原始事件日志（seq / 时间 / 截图名 / 前台包名 / Activity）
│       └── shots/                  # 86 张真机截图，命名 序号_时分秒_阶段.png
├── collector/
│   ├── SampleCollector.kt          # App 内置采集器实现（v4.1.2，默认关闭、脱敏、仅本机留存）
│   └── pull_samples.ps1            # 采集包导出脚本：从手机 adb pull 到本地
└── schema/
    └── events.schema.json          # events.jsonl 字段定义（JSON Schema 风格说明）
```

截图命名规则：`序号_时分秒_阶段.png`，例如 `001_142913_ad_entry_list.png` 表示第 1 张、14:29:13、阶段为「广告入口列表」。阶段标签取值见 `_mapping.json` 的 `stage` 字段（`ad` / `ad_entry_list` / `honor_confirm` / `h5_ad` / `taobao` / `pps_ad` / `free_listen` 等）。

---

## 2. 数据格式

### 2.1 `_mapping.json`（采集侧手工映射）

```json
[
  {"seq": 1, "file": "001_142913_ad_entry_list.png", "clock": "14:29:13", "stage": "ad_entry_list"}
]
```

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `seq` | int | 序号，与截图文件名前缀一致 |
| `file` | string | 截图文件名（位于 `data/netease_ads/shots/`） |
| `clock` | string | 采集时刻 `HH:mm:ss` |
| `stage` | string | 阶段标签 |

### 2.2 `_raw_log_1.json`（采集侧原始事件）

```json
[
  {"seq": 1, "t": 2.4, "name": "1796020153_ad01.png", "pkg": "com.netease.cloudmusic", "activity": "com.netease.cloudmusic.music.biz.rn.activity.CloudMusicRNActivity"}
]
```

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `seq` | int | 事件序号 |
| `t` | float | 相对起始时间（秒） |
| `name` | string | 当次截图文件名 |
| `pkg` | string | 前台应用包名 |
| `activity` | string | 前台 Activity |

### 2.3 App 内置采集产物：`events.jsonl`

开启 App 内「样本采集」后，每次会话落盘到手机 `Android/data/com.shangyin.auto/files/samples/session_<yyyyMMdd_HHmmss>/`，一行一条事件：

```json
{"seq":12,"ts":"20261130_144312_483","stage":"pps_ad","action":"wait_ad_close","channel":"Shizuku","pkg":"com.huawei.hwid","activity":"com.huawei.openalliance.ad.ppskit.activity.PPSActivity","tap":[600,1766],"note":"等待广告自动关闭","texts":["点击后停留8秒","剩余 8 秒"]}
```

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `seq` | int | 事件序号，从 1 递增 |
| `ts` | string | 事件时间 `yyyyMMdd_HHmmss_SSS` |
| `stage` | string | 业务阶段标签（启动 / 开屏 / 免费听 / 拼图 / 广告 / 到账核对等） |
| `action` | string | 本步动作（点击、等待、返回、核对等） |
| `channel` | string | 执行通道：`A11Y`（无障碍）/ `SHIZUKU` / `-` |
| `pkg` | string | 前台包名（空串表示未取到） |
| `activity` | string | 前台 Activity |
| `tap` | int[2] | 点击绝对坐标 `[x, y]`，未点击时字段缺省 |
| `note` | string | 人工可读备注，可为空 |
| `texts` | string[] | 该时刻页面关键文案（已脱敏，最多 24 条） |

截图字段：`shots/<seq>_<stage>.jpg`，JPEG 质量 82，与事件 `seq` 对齐；`manifest.md` 为同一会话的人读汇总（事件条数、截图张数、最近 400 条事件）。

字段定义见 `schema/events.schema.json`。

---

## 3. 采集与导出

### 3.1 App 内采集（v4.1.2 测试版）

1. 主界面 → 网易云音乐卡片下方「样本采集」开关（**默认关闭**）
2. 运行流程，采集器自动记录广告页截图、点击坐标与命中文字、前台包名/Activity、页面关键文案、阶段标签
3. 运行结束或随时点击「导出样本包」，生成 `shangyin_samples_<时间戳>.zip`；Shizuku 可用时同时复制到 `/sdcard/Download/`

### 3.2 命令行导出

```powershell
# 设备已连接时，直接把会话目录拉到本地
powershell -File collector/pull_samples.ps1
# 指定设备与目标目录
powershell -File collector/pull_samples.ps1 -Serial <设备序列号> -Dest D:\samples_out
```

依赖：Android SDK platform-tools（`adb` 在 PATH 中，或位于 `%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe`）。

---

## 4. 脱敏与隐私声明

- **采集器内建脱敏**：手机号、邮箱、身份证号、长数字串（≥11 位）统一打码；文案含「余额、支付、账号、密码、订单号、银行卡、身份证」直接丢弃。
- **仅本机留存**：采集数据只写在 App 外部私有目录，**不做任何自动上传**，是否上传由使用者自行决定。
- **本仓库内容**：仅包含广告页、任务列表页、免费听时长页截图与页面结构信息，**不含任何账号、手机号、密码、支付信息**。
- **已脱敏项**：设备序列号（`adb-<DEVICE_SERIAL_REDACTED>`）、设备内网 IP（`<DEVICE_IP_REDACTED>`）。
- 截图中出现的商品广告、第三方 App 界面版权归各自权利人所有，本仓库仅作技术调试样本使用。

---

## 5. 本组样本的用途与结论摘要

用于驱动 `CloudFlowRunner` 的状态判定与 ROI 校准，样本对应的核心结论（详见 `data/netease_ads/manifest.md`）：

1. 点卡后**立即返回不可行**（停留约 2 秒返回，时长未到账，任务卡保留可重试）；
2. 荣耀安全提示点「拒绝」可阻断第三方跳转，广告在内嵌 H5 正常展示，停留达标即到账；
3. 淘宝 / 京东被拉起时连发返回键可快速回栈；
4. 华为广告 SDK 的 `PPSActivity` 全屏广告约 5 秒自动关闭，之后停留 ≥8–10 秒即可到账；
5. 到账判定应读「免费听时长剩余」前后对比，不能以弹窗变化为准。

---

## 6. 许可

样本数据用于上音 App 的自动化流程调试与训练，随主工程一同公开。第三方页面内容版权归原权利人所有，请勿用于商业再分发。
