# GlobeLiveCN

**中国国内广播聚合**：一张固定居中的中国地图（34 个省级轮廓 + 31 座城市），点亮城市就能听当地的公开电台（127 家国内电台，原生 `AVPlayer` 直连各家公开直播流）。免费版开放地图与全部电台、限 3 家收藏；`$0.99` 终身买断 Pro 解锁无限收藏夹、睡眠定时停播与 1080×1350 无水印分享卡。

| | |
|---|---|
| Bundle ID | `com.qgg.globelivecn` |
| SKU | `com-qgg-globelivecn` |
| 显示名称 | GlobeLiveCN |
| 最低系统 | iOS 17.0 |
| Swift | 5.0（Xcode 26 / `macos-15` runner，`SWIFT_STRICT_CONCURRENCY: minimal`） |
| 工程生成 | XcodeGen（`project.yml`） |
| Team ID | `A24PNS4YTS` |
| ASC App ID | `6849241620` |
| 价格 | 免费下载 + `$0.99` 终身买断 Pro（`com.qgg.globelivecn.pro`，非消耗型，家人共享） |
| 支持邮箱 | suiyuangege@139.com |
| 常驻入口 | `https://x.com/Qgg1688` |
| 官网 | <https://qinjiasu.github.io/GlobeLiveCN/> |

## 功能与边界

- **中国地图**：`ChinaMapView`（UIKit + CoreGraphics）按 Mini-App 同一套 Albers 等积圆锥投影（标准纬线 25°N / 47°N，中央经线 105°E）绘制 34 个省级轮廓；**固定居中、不可缩放 / 拖拽**，整体略向左偏（`fit × 0.034`）给东部沿海留出右侧安全边距；**不含南海诸岛附图框**。
- **31 城标签全部显示、零重叠**：`ChinaLabelLayout` 从 Mini-App 逐行移植——8 方向 × 10 个距离（3.5–42pt）+ 上下左右滑动候选，贪心初值 + min-conflicts 搜索；密集区（京津冀 · 长三角 · 珠三角 · 闽台）用细牵引线错位排布。点城市圆点（命中半径 42pt）切换并播放，连点同一城市循环它名下的电台。
- **127 家国内电台**：来自 Mini-App `app.py` 实测表（104 家蜻蜓 FM + 12 家 HLS + 11 家直连），覆盖 31 座城市与央广总台。原生端不再经过 `app.py` 代理：蜻蜓 FM 电台优先直连 `https://ls-hw.qtfm.cn/live/{id}/64k.m3u8?format=aac`，失败自动回退 `lhttp.qtfm.cn` / `lhttp-hw.qtfm.cn` 的 MP3 镜像；央广 `ngcdn001.cnr.cn`、香港电台（已实测 https）、澳门 TDM / FM995、台北中广等、德云社 `stream.zeno.fm` 直连各自公开流。`Info.plist` 已配 `UIBackgroundModes: audio` 与 `NSAllowsArbitraryLoadsForMedia`。
- **Pro**：`com.qgg.globelivecn.pro`，`$0.99`（国区 ¥8.00）非消耗型、支持家人共享。免费版：3 个收藏、720×900 带 `@Qgg1688` 水印分享卡；Pro：无限收藏、15/30/60 分钟睡眠定时、1080×1350 无水印分享卡。
- **六件套标配**：☀️/🌙 日夜切换（跟随系统 / 白天 / 晚上）、常驻 𝕏 `@Qgg1688` 入口、反馈邮件（suiyuangege@139.com）、中英一键切换（顶栏「中 / EN」+ 设置页）、自愿推荐分享（`ImageRenderer` 分享卡，分享不解锁功能）、设置页「去评分」。
- **零外链**：不引用任何第三方电台聚合页面外部链接；只直连各公开电台流。没有账号、没有服务器、没有统计 SDK。

## 构建

```bash
brew install xcodegen
cd GlobeLiveCN
xcodegen generate
open GlobeLiveCN.xcodeproj        # Signing & Capabilities 里选 Team A24PNS4YTS
```

静态自检（不需要 Xcode）：

```bash
python3 ../_checks/swiftcheck.py $(find Sources -name "*.swift")   # tree-sitter 语法：0 错误
python3 scripts/symbol_check.py                                    # 符号 / 本地化键交叉检查
```

纯编译校验（CI，不需要证书）：

```bash
xcodebuild build -project GlobeLiveCN.xcodeproj -scheme GlobeLiveCN \
  -destination generic/platform=iOS -configuration Release \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO
```

## 数据与资源

| 资源 | 内容 | 来源 |
|---|---|---|
| `Resources/china.json` | 34 个省级行政区轮廓（简化自公开标准边界数据，~53 KB，不含南海诸岛附图框） | 与 Mini-App 同一份，离线内置 |
| `Sources/Models/StationCatalog.swift` | 127 家国内电台（中英名称、城市、分类、坐标、流地址） | `mini-apps/globelivecn/app.py` |
| 运行时电台 | 直播流 | 各电台 / 蜻蜓 FM / 央广 / RTHK / TDM / Revma / Zeno 公开流 |

`scripts/make_icon.py` 可重新生成 `Resources/AppIcon-1024.png`（以及 `Assets.xcassets` 与 `docs/icon.png` 副本）。

## 目录

```
GlobeLiveCN/
├── project.yml                     XcodeGen 工程定义
├── Sources/
│   ├── GlobeLiveCNApp.swift
│   ├── Models/                     Station / CityPin / StationCatalog
│   ├── Services/                   RadioPlayer（AVPlayer + 候选流回退 + 睡眠定时 + 锁屏正在播放）、
│   │                               ChinaGeometry（Albers 投影）、ChinaPainter（地图绘制）、
│   │                               ChinaLabelLayout（31 城标签避让）、StoreManager、FavoritesStore
│   ├── Support/                    Theme、ColorHex、Appearance（含中英切换）、AppLinks、L10n、Haptics、Clock
│   └── Views/
│       ├── ContentView.swift       主屏（顶栏 / 当前电台卡 / 5 键底栏）
│       ├── ChinaMapView.swift      UIKit 中国地图（固定居中、城市圆点、标签）
│       ├── ChinaMapCanvas.swift    UIViewRepresentable 桥接
│       ├── Components.swift        卡片、标签、Toast、Safari / 分享面板
│       ├── ExploreSheet.swift      探索面板（搜索 / 分类 / 城市 / 电台列表）
│       ├── SettingsSheet.swift     设置面板（收藏 / Pro / 睡眠定时 / 外观 / 语言 / 联系 / 关于）
│       ├── ProPaywallView.swift    $0.99 终身买断付费墙
│       ├── PostcardCard.swift      分享卡视图与 ImageRenderer 导出
│       └── PostcardSheet.swift     分享卡面板
├── Resources/                      Info.plist、PrivacyInfo、china.json、GlobeLiveCN.storekit、本地化
├── scripts/                        make_icon.py、symbol_check.py
└── docs/                           GitHub Pages 三页（首页 / privacy-policy.html / support.html）
```
