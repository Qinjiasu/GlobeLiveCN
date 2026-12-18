import Foundation

/// 应用里所有对外的地址，集中一处，方便核对。
enum AppLinks {
    static let xProfile = "https://x.com/Qgg1688"
    static let site = "https://qinjiasu.github.io/GlobeLiveCN/"
    static let privacy = "https://qinjiasu.github.io/GlobeLiveCN/privacy-policy.html"
    static let support = "https://qinjiasu.github.io/GlobeLiveCN/support.html"
    static let mail = "suiyuangege@139.com"

    static var mailto: URL? {
        URL(string: "mailto:\(mail)?subject=GlobeLiveCN%20Feedback")
    }

    static var xURL: URL? { URL(string: xProfile) }
    static var siteURL: URL? { URL(string: site) }
    static var privacyURL: URL? { URL(string: privacy) }
    static var supportURL: URL? { URL(string: support) }
}

/// 推荐给朋友的固定文案：讲清 App 能做什么，附官网与作者的 𝕏。
/// 分享永远是自愿的：不分享也照旧能用全部功能，收藏额度与定时都不会因此变化。
enum Invite {
    static let message = """
    我用 GlobeLiveCN 听国内广播：点一下中国地图上的城市，就能听当地的公开电台，央广与 31 座城市的 127 家电台随时切换，锁屏也能接着听。

    iPhone 下载：\(AppLinks.site)
    作者 𝕏：@Qgg1688
    """

    static let postcardShareText = """
    我在 GlobeLiveCN 听国内广播：点亮地图上的一座城市，就能听见当地的公开电台。
    """
}
