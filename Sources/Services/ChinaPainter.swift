import UIKit

/// 中国地图在屏幕与分享卡上的两套配色（与 Mini-App 的 `mapPal()` 一致）。
struct ChinaPalette {
    let night: Bool
    let sea0: UIColor
    let sea1: UIColor
    let sea2: UIColor
    let lands: [UIColor]
    let border: UIColor
    let coast: UIColor
    let grat: UIColor
    let frame: UIColor
    let dot: UIColor
    let dotGlow: UIColor
    let cur: UIColor
    let curRing: UIColor
    let label: UIColor
    let labelShadow: UIColor
    let curLabel: UIColor
    let leader: UIColor
    let glow: UIColor
    let ringLight: UIColor

    static func palette(night: Bool) -> ChinaPalette {
        if night {
            return ChinaPalette(
                night: true,
                sea0: UIColor(hex: "12395E"), sea1: UIColor(hex: "0B243D"), sea2: UIColor(hex: "061426"),
                lands: [UIColor(hex: "143229"), UIColor(hex: "183B31"), UIColor(hex: "112A23"),
                        UIColor(hex: "1A4035"), UIColor(hex: "16362C")],
                border: UIColor(hex: "5C9E8B", alpha: 0.60), coast: UIColor(hex: "78BEA8", alpha: 0.70),
                grat: UIColor(hex: "8CBEE6", alpha: 0.09), frame: UIColor(hex: "8CC8E6", alpha: 0.22),
                dot: UIColor(hex: "FFD68E", alpha: 0.95), dotGlow: UIColor(hex: "FFB450", alpha: 0.85),
                cur: UIColor(hex: "FFE2A8"), curRing: UIColor(hex: "FFD68E", alpha: 0.90),
                label: UIColor(hex: "F2EAD8"), labelShadow: UIColor(hex: "000000", alpha: 0.95),
                curLabel: UIColor(hex: "FFF4DC"), leader: UIColor(hex: "F4ECDA", alpha: 0.42),
                glow: UIColor(hex: "FFC86E", alpha: 0.40), ringLight: UIColor(hex: "FFF6DC", alpha: 0.95))
        }
        return ChinaPalette(
            night: false,
            sea0: UIColor(hex: "D9EFF8"), sea1: UIColor(hex: "C2E2F0"), sea2: UIColor(hex: "ABCFDF"),
            lands: [UIColor(hex: "EEF4E0"), UIColor(hex: "E7F1D7"), UIColor(hex: "F5F2E6"),
                    UIColor(hex: "E3EFD0"), UIColor(hex: "EDF4E6")],
            border: UIColor(hex: "608470", alpha: 0.62), coast: UIColor(hex: "507866", alpha: 0.72),
            grat: UIColor(hex: "467896", alpha: 0.09), frame: UIColor(hex: "466E87", alpha: 0.25),
            dot: UIColor(hex: "1A4854", alpha: 0.88), dotGlow: UIColor(hex: "FFFFFF", alpha: 0.90),
            cur: UIColor(hex: "B0463B"), curRing: UIColor(hex: "B0463B", alpha: 0.80),
            label: UIColor(hex: "16242F"), labelShadow: UIColor(hex: "FFFFFF", alpha: 0.95),
            curLabel: UIColor(hex: "0E1A24"), leader: UIColor(hex: "17212E", alpha: 0.36),
            glow: UIColor(hex: "B0463B", alpha: 0.20), ringLight: UIColor(hex: "FFFFFF", alpha: 0.95))
    }
}

/// 屏幕主循环与分享卡共用的一套中国地图绘制。
enum ChinaPainter {
    /// 归一化坐标 → 屏幕坐标。
    static func screenPoint(_ p: CGPoint, cx: CGFloat, cy: CGFloat, fit: CGFloat) -> CGPoint {
        let aspect = ChinaGeometry.aspect
        return CGPoint(x: cx + (p.x - 0.5) * fit, y: cy + (p.y - aspect / 2) * fit)
    }

    /// 把 34 个省级轮廓换算成屏幕坐标下的路径（一个省 = 一条组合路径）。
    static func provincePaths(cx: CGFloat, cy: CGFloat, fit: CGFloat) -> [CGPath] {
        var out: [CGPath] = []
        out.reserveCapacity(ChinaGeometry.provinces.count)
        for province in ChinaGeometry.provinces {
            let path = CGMutablePath()
            for ring in province.rings {
                guard let first = ring.first else { continue }
                path.move(to: screenPoint(first, cx: cx, cy: cy, fit: fit))
                for pt in ring.dropFirst() {
                    path.addLine(to: screenPoint(pt, cx: cx, cy: cy, fit: fit))
                }
                path.closeSubpath()
            }
            out.append(path)
        }
        return out
    }

    /// 淡经纬网路径。
    static func graticulePath(cx: CGFloat, cy: CGFloat, fit: CGFloat) -> CGPath {
        let path = CGMutablePath()
        for line in ChinaGeometry.graticule {
            guard let first = line.first else { continue }
            path.move(to: screenPoint(first, cx: cx, cy: cy, fit: fit))
            for pt in line.dropFirst() {
                path.addLine(to: screenPoint(pt, cx: cx, cy: cy, fit: fit))
            }
        }
        return path
    }

    /// 画海面、经纬网、各省填色与省界（调用方已决定裁剪范围）。
    static func paintBase(ctx: CGContext, rect: CGRect, palette: ChinaPalette, lw: CGFloat,
                          paths: [CGPath], gratPath: CGPath) {
        // 海面：自上而下的三段渐变
        let space = CGColorSpaceCreateDeviceRGB()
        let seaColors = [palette.sea0.cgColor, palette.sea1.cgColor, palette.sea2.cgColor] as CFArray
        if let sea = CGGradient(colorsSpace: space, colors: seaColors, locations: [0, 0.55, 1]) {
            ctx.saveGState()
            ctx.clip(to: rect)
            ctx.drawLinearGradient(sea, start: CGPoint(x: rect.midX, y: rect.minY),
                                   end: CGPoint(x: rect.midX, y: rect.maxY), options: [])
            ctx.restoreGState()
        }

        // 经纬网
        ctx.saveGState()
        ctx.addPath(gratPath)
        ctx.setStrokeColor(palette.grat.cgColor)
        ctx.setLineWidth(0.7 * lw)
        ctx.strokePath()
        ctx.restoreGState()

        // 各省陆地填色（五色轮换）
        for (index, path) in paths.enumerated() {
            ctx.addPath(path)
            ctx.setFillColor(palette.lands[index % palette.lands.count].cgColor)
            ctx.fillPath()
        }

        // 省界
        ctx.saveGState()
        ctx.setLineJoin(.round)
        ctx.setLineCap(.round)
        ctx.setStrokeColor(palette.border.cgColor)
        ctx.setLineWidth(1.05 * lw)
        for path in paths {
            ctx.addPath(path)
            ctx.strokePath()
        }
        ctx.restoreGState()
    }

    /// 圆角地图面板：海面 + 陆地 + 省界 + 外框。
    static func paintPanel(ctx: CGContext, rect: CGRect, cx: CGFloat, cy: CGFloat, fit: CGFloat,
                           palette: ChinaPalette, lw: CGFloat, radius: CGFloat) {
        let paths = provincePaths(cx: cx, cy: cy, fit: fit)
        let grat = graticulePath(cx: cx, cy: cy, fit: fit)
        ctx.saveGState()
        ctx.addPath(UIBezierPath(roundedRect: rect, cornerRadius: radius).cgPath)
        ctx.clip()
        paintBase(ctx: ctx, rect: rect, palette: palette, lw: lw, paths: paths, gratPath: grat)
        ctx.restoreGState()

        ctx.saveGState()
        let frameRect = rect.insetBy(dx: 0.5, dy: 0.5)
        ctx.addPath(UIBezierPath(roundedRect: frameRect, cornerRadius: max(0, radius - 0.5)).cgPath)
        ctx.setStrokeColor(palette.frame.cgColor)
        ctx.setLineWidth(lw)
        ctx.strokePath()
        ctx.restoreGState()
    }

    /// 分享卡上的地图图片：整张中国地图 + 所选电台城市的一枚针脚与地名。
    ///
    /// `size` 是逻辑尺寸（360pt 宽的卡片坐标系），`scale` 为 2（免费 720×900）或 3（Pro 1080×1350）。
    static func postcardMap(lat: Double, lng: Double, cityLabel: String, night: Bool,
                            size: CGSize, scale: CGFloat) -> UIImage? {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { context in
            let ctx = context.cgContext
            let palette = ChinaPalette.palette(night: night)
            let lw = size.width / 360
            let fit = min(size.width * 0.94, size.height * 0.94 / ChinaGeometry.aspect)
            let cx = size.width / 2 - fit * 0.02
            let cy = size.height / 2
            let rect = CGRect(origin: .zero, size: size)
            let radius = size.width * 0.035

            ctx.saveGState()
            ctx.addPath(UIBezierPath(roundedRect: rect, cornerRadius: radius).cgPath)
            ctx.clip()
            let paths = provincePaths(cx: cx, cy: cy, fit: fit)
            let grat = graticulePath(cx: cx, cy: cy, fit: fit)
            paintBase(ctx: ctx, rect: rect, palette: palette, lw: lw, paths: paths, gratPath: grat)

            // 所选城市的位置
            let q = ChinaGeometry.normalized(lng: lng, lat: lat)
            let hx = cx + (q.x - 0.5) * fit
            let hy = cy + (q.y - ChinaGeometry.aspect / 2) * fit

            let space = CGColorSpaceCreateDeviceRGB()
            let glowColor = night ? UIColor(hex: "FFC86E", alpha: 0.55) : UIColor(hex: "B0463B", alpha: 0.34)
            let glowRadius = 34 * lw
            if let gr = CGGradient(colorsSpace: space,
                                   colors: [glowColor.cgColor, UIColor.clear.cgColor] as CFArray,
                                   locations: [0, 1]) {
                ctx.drawRadialGradient(gr, startCenter: CGPoint(x: hx, y: hy), startRadius: 1,
                                       endCenter: CGPoint(x: hx, y: hy), endRadius: glowRadius,
                                       options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            }

            let accent = night ? UIColor(hex: "F2A65A") : UIColor(hex: "B0463B")
            ctx.setStrokeColor(accent.withAlphaComponent(0.40).cgColor)
            ctx.setLineWidth(2.2 * lw)
            let ringR = 12 * lw
            ctx.strokeEllipse(in: CGRect(x: hx - ringR, y: hy - ringR, width: ringR * 2, height: ringR * 2))

            let dotR = 5.2 * lw
            ctx.setFillColor(accent.cgColor)
            ctx.fillEllipse(in: CGRect(x: hx - dotR, y: hy - dotR, width: dotR * 2, height: dotR * 2))
            ctx.setLineWidth(1.8 * lw)
            ctx.setStrokeColor(palette.ringLight.cgColor)
            ctx.strokeEllipse(in: CGRect(x: hx - dotR, y: hy - dotR, width: dotR * 2, height: dotR * 2))

            // 城市名：贴着针脚，靠右/靠上越界时自动挪回面板内
            let fontSize = 14 * lw
            let font = UIFont.systemFont(ofSize: fontSize, weight: .bold)
            let shadow = NSShadow()
            shadow.shadowColor = palette.labelShadow
            shadow.shadowBlurRadius = 7 * lw
            shadow.shadowOffset = .zero
            let attrs: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: palette.curLabel,
                .shadow: shadow
            ]
            let text = cityLabel as NSString
            let tw = text.size(withAttributes: [.font: font]).width
            var lx = hx
            var ly = hy - 11 * lw
            if lx + tw / 2 > rect.maxX - 10 * lw {
                lx = max(rect.minX + 10 * lw + tw / 2 + 8 * lw, hx - 14 * lw - tw / 2)
            }
            if ly - 14 * lw < rect.minY + 6 * lw {
                ly = hy + 24 * lw
            }
            let drawY = ly - font.ascender
            text.draw(at: CGPoint(x: lx - tw / 2, y: drawY), withAttributes: attrs)
            ctx.restoreGState()

            // 外框
            ctx.saveGState()
            ctx.addPath(UIBezierPath(roundedRect: rect.insetBy(dx: 0.5 * lw, dy: 0.5 * lw),
                                     cornerRadius: radius).cgPath)
            ctx.setStrokeColor(palette.frame.cgColor)
            ctx.setLineWidth(lw)
            ctx.strokePath()
            ctx.restoreGState()
        }
    }
}
