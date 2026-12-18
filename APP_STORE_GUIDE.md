# GlobeLiveCN · App Store 上架指南

本文件是 GlobeLiveCN 的商店元数据、内购与提审备注底稿；后台标识一览见
`memory/topics/ios-app-matrix/docs/app-store-connect.md`。

## 1. 后台标识

| 项 | 值 |
| --- | --- |
| App 名称 | GlobeLiveCN（商店显示名：`GlobeLiveCN - 国内广播电台` / en `GlobeLiveCN: China Radio`） |
| Bundle ID | `com.qgg.globelivecn`（资源 ID `KM33US7FZD`） |
| SKU | `com-qgg-globelivecn` |
| ASC App ID | `6849241620` |
| 主语言 | 简体中文（zh-Hans），另有 `en-US` |
| 版本 | `1.0.0`（build 待上传；version id `239e1dd4-51fe-4f06-bd6f-33150de145e0`） |
| 内购 | `com.qgg.globelivecn.pro`（v2 ID `6849242124`），非消耗型，`$0.99` / 国区 `¥8.00`，家人共享，175 地区 |
| 描述文件 | `GlobeLiveCN AppStore`（`IOS_APP_STORE`，证书 `388TD3UDKT`，UUID `346beaf7-94e0-4f5d-907d-1ff2c099ef48`，`downloads/profiles/globelivecn.mobileprovision`） |
| 隐私政策 | https://qinjiasu.github.io/GlobeLiveCN/privacy-policy.html |
| 支持页 | https://qinjiasu.github.io/GlobeLiveCN/support.html |
| 营销页 | https://qinjiasu.github.io/GlobeLiveCN/ |
| 支持邮箱 | suiyuangege@139.com |

已通过 ASC API 配置：内容权利 `USES_THIRD_PARTY_CONTENT`；分类 娱乐（主）+ 音乐（次）；年龄分级 4+；免费（US $0.00）；App 可用地区 175 国/地区（`availableInNewTerritories = true`）；审核备注与联系人（相勤 曹 / +852 6454 2786 / suiyuangege@139.com，无需登录）。内购已配 zh-Hans + en-US 本地化、$0.99（base USA）价格表、175 地区可用与家人共享；状态 `MISSING_METADATA`，只缺内购审核截图（等 TestFlight 真机截图后补）。

## 2. 商店文案

**中文（zh-Hans）**

- 名称：`GlobeLiveCN - 国内广播电台`
- 副标题：`中国地图上的 127 家国内电台`
- 关键词：`电台,广播,收音机,国内电台,央广,蜻蜓FM,中国地图,香港电台,粤语,音乐,新闻,交通,戏曲,相声`
- 推广文本：`一张固定居中的中国地图，点亮 31 座城市，就能听见当地公开电台。127 家国内电台直连，锁屏也能接着听。免费下载，$0.99 终身买断解锁无限收藏、睡眠定时停播与高清无水印分享卡。`

描述：

> 一张地图，听遍全中国。
>
> · 固定居中的中国地图：34 个省级轮廓与 31 座城市圆点，不可缩放拖拽，每次打开都是同一张清楚的全图；地图整体略向左偏，给东部沿海留出安全边距；31 座城市名称全部显示、零重叠，密集区用短牵引线错位排布
> · 127 家国内电台直连：央广中国之声、经济之声、音乐之声等 11 个总台频率，北京、上海、广州、深圳、成都、重庆、杭州、南京、武汉、西安等 31 座城市电台，以及香港电台、澳门电台、台北中广等公开流；原生 AVPlayer 直连 HTTPS / HLS / MP3，锁屏与后台也能继续听
> · 探索与搜索：央广 / 城市 / 资讯 / 交通 / 音乐 / 相声评书 / 戏曲 / 怀旧金曲 / 港澳台 九大分类，31 座城市筛选，直接搜索电台名与城市名
> · 随机漫游：摇一摇骰子，随机换一家国内电台听听看
> · 收藏夹：免费版最多收 3 家电台，Pro 不限数量
> · 分享卡：一键生成竖版分享卡，地图上标着正在听的城市；分享纯属自愿
> · 白天 / 晚上与中英一键切换：跟随系统或顶栏一键切换，中 / EN 立即换语言
> · 睡眠定时（Pro）：15 / 30 / 60 分钟后自动停止播放
>
> 免费版永久开放中国地图、全部 127 家电台、探索搜索、随机漫游、日夜切换、中英切换，以及最多 3 家收藏电台与带水印的 720×900 分享卡。
> GlobeLiveCN Pro（$0.99 / ¥8.00 一次性买断，不是订阅，支持家人共享）解锁：无限收藏夹、15 / 30 / 60 分钟睡眠定时停播、1080×1350 无水印高清分享卡。
>
> 边界说清楚：GlobeLiveCN 没有账号、没有服务器、没有广告或分析 SDK；它只把你的 iPhone 直接连到各电台的公开直播流，不录制、不存储、不二次分发，也不提供任何电视直播。节目与流地址版权归各电台所有。

**English (en-US)**

- Name: `GlobeLiveCN: China Radio`
- Subtitle: `China map · 127 stations`
- Keywords: `radio,china radio,chinese radio,cnr,fm,stations,news,music,traffic,map of china,hong kong,macau`
- Promotional text: `Tap a city on a map of China and hear public radio: 127 stations straight from each stream on the lock screen. $0.99 unlocks favorites, a sleep timer and HD share cards.`

## 3. 内购配置

- 产品 ID：`com.qgg.globelivecn.pro`；类型：非消耗型；参考名称：`GlobeLiveCN Pro`；家人共享：开启
- 价格：`$0.99`（美区价点，国区自动 `¥8.00`）
- 显示名称：zh-Hans `GlobeLiveCN Pro 终身版` / en-US `GlobeLiveCN Pro Lifetime`
- 描述：zh-Hans `解锁无限收藏夹、睡眠定时停播与高清无水印分享卡。` / en-US `Unlimited favorites, sleep timer, HD card.`
- 可用地区：全部 175 个地区（`/v1/inAppPurchaseAvailabilities`，`availableInNewTerritories = true`）
- 待办：上传内购审核截图（付费墙页）

本地调试用 `Resources/GlobeLiveCN.storekit`（同一产品 ID，`$0.99`，家人共享）。

## 4. 截图清单

6.9 英寸（iPhone 17 Pro Max / 16 Pro Max）至少 3 张：

1. 主屏白天：固定居中的中国地图 + 31 城标签 + 当前电台卡（LIVE 标签）
2. 主屏夜晚：同一张地图的夜景配色 + 高亮城市呼吸光晕
3. 探索面板：分类 / 城市筛选 + 127 家电台列表 / 搜索
4. 付费墙：`$0.99 · 终身买断` 与三项 Pro 功能
5. 分享卡：免费版带水印 720×900 或 Pro 1080×1350 无水印
6. 设置页：Pro 卡、收藏、睡眠定时、外观、语言、反馈邮件、去评分

真机录屏：点地图城市播放 → 探索面板切台 → 分类 / 搜索 → 日夜切换 → 中 / EN → 分享卡 → 付费墙，30–60 秒即可应付 `Guideline 2.1` 的例行核查。

## 5. 隐私问卷（App Privacy）

- **不收集任何数据**（Data Not Collected）。
- App 仅在你的 iPhone 上直连各公开电台直播流；不请求定位、通知、相机、麦克风、相册权限；偏好只存本机 `UserDefaults`。

## 6. 审核备注（App Review Information）

> GlobeLiveCN is a China radio app: a fixed, non-zoomable map of China (34 provincial outlines, 31 city dots, all 31 city names always shown with no overlap) where tapping a city plays a local public radio station, plus a searchable list of 127 Chinese public radio stations. All station audio is played directly with native AVPlayer from public stream URLs (Qingting FM HLS with MP3 mirrors as fallback; CNR, RTHK, TDM Macau, Macau FM995, Taipei BCC/UFO/News98/AsiaFM and Deyunshe public streams).
> 1) Free features: the full map of China, all 127 stations, explore and search, random roam, day/night, instant Chinese/English switching, up to 3 favorite stations, and a 720x900 share card with a small @Qgg1688 watermark.
> 2) GlobeLiveCN Pro is a one-time non-consumable purchase ($0.99, product ID `com.qgg.globelivecn.pro`, family shareable) that unlocks unlimited favorites, a 15/30/60-minute sleep timer, and a 1080x1350 share card with no watermark. Restore Purchase works. To see the paywall: save a 4th favorite station, tap the sleep timer, or tap the HD share card upgrade button in the share card sheet.
> 3) The app contains no television broadcasts and no video playback, only public radio audio streams. It does not record, store or redistribute any stream.
> 4) No account, no tracking, no ads, no analytics SDK. Background audio is used only so a radio station keeps playing on the lock screen. The app does not request location, notifications, camera, microphone or photo library permissions.
> 5) Interface language is Simplified Chinese with English available in Settings and via the 中/EN button in the header. No sign-in or demo account is required.

## 7. 常见驳回与应对

| 可能的问题 | 应对 |
| --- | --- |
| `2.1` Information Needed（例行） | 附真机录屏 + 上面那段审核备注，说明电台为公开流、无电视直播 |
| `5.2.5` / 版权（收音机内容） | 说明只直连公开电台直播流，不录制、不下载、不提供点播歌曲；如某台被投诉，可在远端表里移除该台 |
| `5.1.1` 隐私说明不清 | 隐私政策已写明「不收集任何数据」，问卷选 Data Not Collected |
| 内购审核截图缺失 | 先在付费墙截图，再在 `MISSING_METADATA` 的内购上补传 |
| `3.1.2` 订阅条款 | 非消耗型一次性买断，无订阅；付费墙已写明「无订阅，一次买断」 |

## 8. 构建与签名

1. 纯编译校验：云端 `macos-15` + XcodeGen + `xcodebuild build`（在 `Qinjiasu/ValuesCalc` 的统一流水线里加 `GlobeLiveCN`）。
2. 正式签名与上传：走 `Qinjiasu/ValuesCalc/scripts/release_all.sh` 的统一链路
   （`Apple Distribution` 证书 `388TD3UDKT` + 描述文件 `GlobeLiveCN AppStore`，UUID `346beaf7-94e0-4f5d-907d-1ff2c099ef48`）。
3. `xcrun altool` 上传即使失败也可能返回退出码 0，务必解析日志里的真实结果。
