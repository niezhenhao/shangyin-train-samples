---
AIGC:
    Label: "1"
    ContentProducer: 001191440300708461136T1XGW3
    ProduceID: 86dc83f3a58f980d43f484e1b402936c_7de12bb8ec8a11f1961f525400f8a581
    ReservedCode1: A50pTnSUAhjyYsCNYQ/WOgahJYo7fFGXXMz4QjRWykroQVHAPcLi52vs2iUYW5znGjlquneumZ6Oes1vEHMF77nKZkd+aKlqcpSLxEq6B6anG6U72b4t5dTIZZacHne6OISTuiQoddY64d4de3wOXIndjGBGwxYN1O7b93tH1+UqXOQVKOzj1H3uNFg=
    ContentPropagator: 001191440300708461136T1XGW3
    PropagateID: 86dc83f3a58f980d43f484e1b402936c_7de12bb8ec8a11f1961f525400f8a581
    ReservedCode2: A50pTnSUAhjyYsCNYQ/WOgahJYo7fFGXXMz4QjRWykroQVHAPcLi52vs2iUYW5znGjlquneumZ6Oes1vEHMF77nKZkd+aKlqcpSLxEq6B6anG6U72b4t5dTIZZacHne6OISTuiQoddY64d4de3wOXIndjGBGwxYN1O7b93tH1+UqXOQVKOzj1H3uNFg=
---

# 网易云音乐「看广告领免费听时长」真机流程样本

采集日期：2026-11-30（14:29–14:45）
采集方式：不启动上音 App（com.shangyin.auto），纯 adb 手工驱动（screencap + input tap / input keyevent）

## 1. 采集环境

| 项目 | 值 |
|---|---|
| 设备 | adb-<DEVICE_SERIAL_REDACTED>（无线调试 <DEVICE_IP_REDACTED>:37377） |
| 系统 | Android / 荣耀 MagicOS（华为系） |
| 分辨率 | 1200 x 2652 |
| 目标 App | com.netease.cloudmusic（网易云音乐） |
| 主界面 Activity | com.netease.cloudmusic/.activity.IconChangeDefaultAlias |
| 免费听页 Activity | com.netease.cloudmusic/.activity.IconChangeDefaultAlias（内嵌活动页） |
| 广告列表 Activity | com.netease.cloudmusic/.music.biz.rn.activity.CloudMusicRNActivity |
| ADB 路径 | C:\Users\Administrator\AppData\Local\Android\Sdk\platform-tools\adb.exe |

## 2. 关键坐标（1200x2652 绝对坐标）

| 元素 | 坐标 | 说明 |
|---|---|---|
| 「领30分钟」按钮 | (982, 636) | 免费听页，bounds [911,609][1053,664] |
| 广告任务卡 1 | (600, 1410) | 大卡点击区 y≈780–2041 |
| 广告任务卡 2 | (600, 2372) | 大卡点击区 y≈2092–2652 |
| 荣耀安全提示「拒绝」 | (338, 2508) | 弹窗底部按钮 |
| 荣耀安全提示「允许」 | (861, 2508) | 弹窗底部按钮 |
| 离开挽留「狠心离开」 | (600, 1766) | 完成广告任务弹窗 |
| 离开挽留「继续观看」 | (600, 1613) | 完成广告任务弹窗 |

## 3. 阶段时间线与样本索引

| 序号 | 时间 | 阶段 | 前台包名/Activity | 关键文案 | 文件 |
|---|---|---|---|---|---|
| 1–8 | 14:29:13–14:30:22 | 看广告免费听入口/任务列表 | com.netease.cloudmusic / CloudMusicRNActivity | 「看广告 免费听」「看第1个广告 / 看第2个广告」「+30分钟 / +60分钟」「点击后停留8秒」「点击后停留10秒」 | 001–008 |
| 9–36 | 14:32:01 | 荣耀系统安全提示（跳转第三方前确认） | com.hihonor.systemmanager / AppSplashAdvertiseActivity | 「荣耀安全提示」「"网易云音乐"想要打开"京东"，是否允许？」「拒绝」「允许」「今日不再提醒」 | 009–036 |
| 37–58 | 14:33:34–14:33:42 | 点「拒绝」后：网易云内嵌 H5 广告落地页（京东商品列表） | com.netease.cloudmusic / MainProcessAdEmbedBrowserActivity | 「京东热卖-又好又便宜」「摄影灯」「×」关闭 | 037–058 |
| 59–61 | 14:37:23 | 跳转淘宝：广告落地页 | com.taobao.taobao / com.taobao.themis.container.app.TMSActivity | 「闪购品牌日 单单有福利 共3张红包可省16元」 | 059–061 |
| 62–64 | 14:39:09 | 跳转淘宝：开屏/欢迎页 | com.taobao.taobao / TriverMainActivity、Welcome | 「淘」「阿里云提供计算服务」「太好逛了吧」右上角「×」 | 062–064 |
| 65 | 14:40:48 | 误触免费听页（非广告，未产生任务） | com.netease.cloudmusic / IconChangeDefaultAlias | 免费听页拼图区 | 065 |
| 66 | 14:35 存 | 第一次领奖后免费听页（对照基线） | com.netease.cloudmusic / IconChangeDefaultAlias | 「免费听时长剩余 02天 07时 27分」 | 066 |
| 67 | 14:42:46 | 广告任务列表（短停留实验前） | CloudMusicRNActivity | 「点击一下」「+30分钟」「点击后停留8秒」 | 067 |
| 68–85 | 14:43:36–14:43:40 | 华为广告 SDK 全屏广告（自动播放后自动关闭） | com.huawei.hwid / com.huawei.openalliance.ad.ppskit.activity.PPSActivity | 游戏广告落地页「三国集体策略竞技场」「点击后停留8秒」「剩余 8 秒」倒计时、右上角「×」 | 068–085 |
| 86 | 14:44:47 | 领奖成功后免费听页 | com.netease.cloudmusic / IconChangeDefaultAlias | 「免费听时长剩余 02天 08时 47分」 | 086 |

补充：样本多帧为同页连续采样（用于训练检测稳定性），并非每帧语义不同。

## 4. 五次实测对比（核心结论数据）

| # | 触达路径 | 广告页停留 | 是否进第三方 App | 剩余时长变化 | 奖励 |
|---|---|---|---|---|---|
| 1 | 点卡 → 荣耀确认弹窗 → 点「拒绝」→ 网易云内嵌京东 H5 | ≈20 s | 否（仅内嵌 H5） | 02天07时03分 → 02天07时27分 | 到账 +30 分钟 |
| 2 | 点卡 → 直接跳淘宝 TMSActivity → 连续返回 3 次 | ≈15 s | 是（淘宝） | 02天07时26分 → 02天07时54分 | 到账 +30 分钟 |
| 3 | 点卡 → 跳淘宝 TriverMainActivity → 返回 3–5 次 | ≈10 s | 是（淘宝） | 02天07时53分 → 02天08时22分 | 到账 +30 分钟 |
| 4 | 点卡 → 淘宝 Welcome 阶段极速 3 次返回 | ≈2 s | 是（淘宝，瞬时） | 02天08时21分 → 02天08时20分 | **未到账**（仅自然消耗，任务卡保留可重试） |
| 5 | 点卡 → 华为广告 PPSActivity 播放约 5 s 自动关闭 → 停留至 >8 s | ≈10 s | 否（华为广告 SDK 内嵌） | 02天08时20分 → 02天08时48分 | 到账 +30 分钟 |

## 5. 结论：不跳转直接返回是否可行

- **「点击后立即返回」不可行**：实验 4 停留约 2 秒即返回，剩余时长未增加，且广告任务卡未被消耗（可再次领取），说明奖励判定以「广告页停留时长」为准，与是否进入第三方无关。
- **「拒绝跳转」方案可行**：荣耀系统确认弹窗点「拒绝」后不会打开京东/淘宝 App，仅停留在网易云自身的内嵌浏览器（MainProcessAdEmbedBrowserActivity）展示广告 H5；在该页停留满足要求后返回，奖励正常发放（实验 1）。
- **最优事件路径（无需任何第三方 App 导航）**：
  1. 广告由华为广告 SDK 直接拉起 PPSActivity（实验 5），播放约 5 秒后自动关闭回到网易云，全程零第三方跳转；
  2. 若弹出荣耀安全提示，点「拒绝」即可阻断第三方 App 启动，广告仍在内嵌 H5 中正常展示并计时。
- **最短可行路径**：进入广告后停留 ≥ 8–10 秒（以页面标注「点击后停留8秒 / 点击后停留10秒」为准，建议统一按 12 秒保守处理）→ 返回网易云 → 奖励到账（+30 / +60 分钟）。
- **不需要**：在京东/淘宝页面内做任何点击、滚动或停留到特定板块；淘宝返回栈较深（TMSActivity → TaoLiveVideoActivity → TBMainActivity → 网易云），连发返回时实际停留已达标。

## 6. 实现要点建议（可纳入下一版本）

1. 点击广告卡后进入「广告可见性轮询」：每 0.3–0.5 秒检测前台包名与关键文案，识别三类场景：
   - 荣耀/系统跳转确认框（com.hihonor.systemmanager 且含「想要打开」）→ 点「拒绝」（右下按钮，相对坐标 x≈28%、y≈94.5%）；
   - 第三方 App（com.taobao.taobao / com.jingdong.app.mall）→ 不导航，直接连发返回键（间隔 0.3 秒，最多 5 次）；
   - 华为广告 PPSActivity（com.huawei.hwid）→ 等待自动关闭（通常 5 秒内）。
2. 停留计时以页面文案为准：读取「点击后停留N秒」动态设定，缺省 12 秒；文案为「点击一下」时按 12 秒兜底。
3. 返回前若出现「完成广告任务，畅听VIP歌曲 / 继续观看 / 狠心离开」弹窗，点「狠心离开」——该弹窗仅为离开挽留，不代表任务完成。
4. 成功判定必须回免费听页读「免费听时长剩余」的天/时/分前后对比（考虑自然消耗，净增 ≈ 广告标注时长），不要以弹窗或列表变化作为判据。
5. 停留不足时任务卡保留、可重试，实现中应做「未到账 → 重试 1 次」的补偿逻辑，并限制总次数防死循环。
6. 危险区硬拦截：「去开通」「开通黑胶」「领云贝可免费兑换黑胶VIP」「赢全天畅听」等付费/营销区永不点击。

## 7. 敏感信息说明

本批样本仅含广告页、任务列表页与免费听时长页，未出现账号、手机号、密码、支付信息等敏感内容；未做任何登录或账号操作。

## 8. 实测副作用

- 网易云免费听剩余时长由 02天07时03分 增至 02天08时47分（4 次成功领取，合计约 +120 分钟，期间自然消耗约 16 分钟）。
- 淘宝 App 曾被拉起（被动跳转），未做登录与下单操作。
*（内容由AI生成，仅供参考）*
