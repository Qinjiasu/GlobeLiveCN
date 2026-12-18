import Foundation

/// 一家国内公开电台。
struct Station: Identifiable, Hashable {
    let id: String
    let name: String
    let nameEn: String
    let city: String
    let cityEn: String
    let cc: String
    let categories: [String]
    let genreZh: String
    let genreEn: String
    let lat: Double
    let lng: Double
    /// `qt` = 蜻蜓 FM 电台；`hls` = 原生 HLS；`direct` = 直连 MP3 / AAC。
    let kind: String
    let qingtingID: String
    let url: String
    let kbps: Int

    /// 当前界面语言下的电台名。
    var nameLocal: String {
        L10n.isChinese ? name : (nameEn.isEmpty ? name : nameEn)
    }

    /// 当前界面语言下的城市名。
    var cityName: String {
        L10n.isChinese ? city : (cityEn.isEmpty ? city : cityEn)
    }

    /// 当前界面语言下的类型名。
    var genreName: String {
        L10n.isChinese ? genreZh : (genreEn.isEmpty ? genreZh : genreEn)
    }

    /// 央广总台、曲艺、网络台不落在地图城市点上。
    var isOnMap: Bool {
        !StationCatalog.offMapCities.contains(city)
    }

    /// AVPlayer 可直接播放的流地址，按优先级排列。
    ///
    /// 蜻蜓 FM 的电台优先走官方 HLS（AAC 分片，实测 200 application/vnd.apple.mpegurl），
    /// 连不上时再依次回退到两台 MP3 镜像（实测 200 audio/mpeg）。
    /// 其余电台直连各自公开流；香港电台的 http 地址实测同样支持 https，统一成 https。
    var streamURLs: [URL] {
        if kind == "qt" {
            let candidates = [
                "https://ls-hw.qtfm.cn/live/\(qingtingID)/64k.m3u8?format=aac",
                "https://lhttp.qtfm.cn/live/\(qingtingID)/64k.mp3",
                "https://lhttp-hw.qtfm.cn/live/\(qingtingID)/64k.mp3"
            ]
            return candidates.compactMap { URL(string: $0) }
        }
        var raw = url
        if raw.hasPrefix("http://") {
            raw = raw.replacingOccurrences(of: "http://", with: "https://")
        }
        if let u = URL(string: raw) { return [u] }
        return []
    }

    /// 当前电台卡片上的分类小标签：取前两个非「city」分类，没有就显示「城市」。
    var tagKeys: [String] {
        let filtered = categories.filter { $0 != "city" }
        if filtered.isEmpty { return ["city"] }
        return Array(filtered.prefix(2))
    }
}

/// 地图上的一座城市：归一化投影坐标与它名下的电台。
struct CityPin: Identifiable, Hashable {
    let city: String
    let cityEn: String
    let lat: Double
    let lng: Double
    let nx: Double
    let ny: Double
    let pri: Int
    let ids: [String]

    var id: String { city }

    func name(_ chinese: Bool) -> String {
        chinese ? city : (cityEn.isEmpty ? city : cityEn)
    }
}
