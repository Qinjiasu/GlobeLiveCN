import SwiftUI
import UIKit

/// 720×900（免费、带水印）/ 1080×1350（Pro、无水印）分享卡。
/// 逻辑尺寸 360×450，用 `ImageRenderer.scale` 放大到目标像素；版式与 Mini-App 的 `renderShareCard()` 一致。
struct PostcardCard: View {
    let station: Station
    let isPro: Bool
    let isNight: Bool
    let mapImage: UIImage?
    let localTime: String

    private let width: CGFloat = 360
    private let height: CGFloat = 450

    private var bg0: Color { Color(hex: isNight ? "05070D" : "F2ECE0") }
    private var bg1: Color { Color(hex: isNight ? "0E1A2B" : "DFE8EA") }
    private var ink: Color { Color(hex: isNight ? "F4ECDA" : "17212E") }
    private var dim: Color { isNight ? Color(hex: "F4ECDA", alpha: 0.62) : Color(hex: "17212E", alpha: 0.60) }
    private var accent: Color { Color(hex: isNight ? "F2A65A" : "B0463B") }

    private let mapX: CGFloat = 360 * 0.07
    private let mapY: CGFloat = 450 * 0.05
    private let mapW: CGFloat = 360 - 360 * 0.07 * 2
    private let mapH: CGFloat = 450 * 0.61

    private var localLine: String {
        let prefix = localTime.isEmpty ? "" : "\(localTime) · "
        return prefix + L10n.t("Beijing time")
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient(colors: [bg1, bg0], startPoint: .topLeading, endPoint: .bottomTrailing)
                .frame(width: width, height: height)

            if let mapImage {
                Image(uiImage: mapImage)
                    .resizable()
                    .frame(width: mapW, height: mapH)
                    .position(x: mapX + mapW / 2, y: mapY + mapH / 2)
            }

            // 文字块（与 Mini-App 的基线位置一致：base = H × 0.775）
            Text(L10n.t("listening to"))
                .font(.system(size: width * 0.028, weight: .semibold))
                .foregroundStyle(accent)
                .offset(x: width * 0.085, y: height * 0.775 - width * 0.10 - width * 0.028 * 0.95)

            Text(station.nameLocal)
                .font(.system(size: width * 0.080, weight: .bold))
                .foregroundStyle(ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(width: width * 0.83, alignment: .leading)
                .offset(x: width * 0.085, y: height * 0.775 - width * 0.080 * 0.95)

            Text("\(station.cityName) · \(station.genreName)")
                .font(.system(size: width * 0.033))
                .foregroundStyle(dim)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(width: width * 0.83, alignment: .leading)
                .offset(x: width * 0.085, y: height * 0.775 + width * 0.065 - width * 0.033 * 0.95)

            Text(localLine)
                .font(.system(size: width * 0.030, weight: .medium, design: .monospaced))
                .foregroundStyle(accent)
                .offset(x: width * 0.085, y: height * 0.775 + width * 0.135 - width * 0.030 * 0.95)

            // 落款
            Text("GlobeLiveCN")
                .font(.system(size: width * 0.030, weight: .bold))
                .foregroundStyle(ink)
                .frame(width: width * 0.83, alignment: .trailing)
                .offset(x: width * 0.085, y: height - width * 0.055 - width * 0.030 * 0.95)

            if !isPro {
                Text("@Qgg1688")
                    .font(.system(size: width * 0.024, weight: .medium, design: .monospaced))
                    .foregroundStyle(dim)
                    .offset(x: width * 0.085, y: height - width * 0.055 - width * 0.024 * 0.95)
            }
        }
        .frame(width: width, height: height, alignment: .topLeading)
        .clipped()
    }
}

/// 用 SwiftUI `ImageRenderer` 把分享卡渲染成精确像素尺寸的 PNG。
@MainActor
enum PostcardRenderer {
    static func makeCard(station: Station, isPro: Bool, isNight: Bool) -> UIImage? {
        let scale: CGFloat = isPro ? 3 : 2
        let mapSize = CGSize(width: 360 - 360 * 0.07 * 2, height: 450 * 0.61)
        let map = ChinaPainter.postcardMap(lat: station.lat, lng: station.lng,
                                           cityLabel: station.cityName, night: isNight,
                                           size: mapSize, scale: scale)
        let card = PostcardCard(station: station,
                                isPro: isPro,
                                isNight: isNight,
                                mapImage: map,
                                localTime: Clock.localTime())
        let renderer = ImageRenderer(content: card)
        renderer.scale = scale
        renderer.isOpaque = true
        return renderer.uiImage
    }
}
