import UIKit

/// 固定居中、不可缩放 / 拖拽的中国地图：
///
/// · 34 个省级轮廓 + 31 座城市圆点，不含南海诸岛附图框；
/// · 地图整体略向左偏（fit × 0.034），给东部沿海与港澳台的标签留出右侧安全边距；
/// · 31 座城市名称全部强制显示、零重叠，密集区用短牵引线错位排布；
/// · 点城市圆点即切换并播放该城市电台，连点同一座城市循环切换它名下的电台。
final class ChinaMapView: UIView {
    var onSelectStation: ((Station) -> Void)?

    var selectedCityKey: String? = "北京" {
        didSet {
            if oldValue != selectedCityKey {
                invalidateLabels()
                setNeedsDisplay()
            }
        }
    }

    var isNight: Bool = true {
        didSet {
            if oldValue != isNight {
                invalidateLabels()
                setNeedsDisplay()
            }
        }
    }

    var isChinese: Bool = true {
        didSet {
            if oldValue != isChinese {
                invalidateLabels()
                setNeedsDisplay()
            }
        }
    }

    var isPulsing: Bool = false {
        didSet {
            if oldValue != isPulsing { updateDisplayLink() }
        }
    }

    /// 地图面板上 / 下方被标题栏与电台卡片占据的高度（屏幕坐标，含安全区）。
    var topInset: CGFloat = 120 {
        didSet {
            if oldValue != topInset {
                invalidateLabels()
                setNeedsDisplay()
            }
        }
    }

    var bottomInset: CGFloat = 260 {
        didSet {
            if oldValue != bottomInset {
                invalidateLabels()
                setNeedsDisplay()
            }
        }
    }

    // 每次绘制后的屏幕几何
    private var viewW: CGFloat = 0
    private var viewH: CGFloat = 0
    private var cachedTop: CGFloat = -1
    private var cachedBottom: CGFloat = -1
    private var panel: CGRect = .zero
    private var fit: CGFloat = 0
    private var cx: CGFloat = 0
    private var cy: CGFloat = 0
    private var provincePaths: [CGPath] = []
    private var gratPath: CGPath?

    // 标签缓存
    private var layoutKey: String = ""
    private var placements: [LabelPlacement] = []

    // 点按
    private var touchStart: CGPoint = .zero
    private var touchMoved = false
    private var pinPoints: [String: CGPoint] = [:]
    private var pinCycle: [String: Int] = [:]

    // 播放中的呼吸光晕
    private var displayLink: CADisplayLink?
    private let pulseStart: CFTimeInterval = CACurrentMediaTime()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
        contentMode = .redraw
        isMultipleTouchEnabled = false
        isAccessibilityElement = true
        accessibilityLabel = "GlobeLiveCN China map"
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        setNeedsDisplay()
    }

    private func invalidateLabels() {
        layoutKey = ""
        placements = []
    }

    // MARK: - Frame loop (pulse only)

    private func updateDisplayLink() {
        if isPulsing {
            if displayLink == nil {
                let link = CADisplayLink(target: self, selector: #selector(step(_:)))
                link.preferredFrameRateRange = CAFrameRateRange(minimum: 10, maximum: 30, preferred: 15)
                link.add(to: .main, forMode: .common)
                displayLink = link
            }
        } else if let link = displayLink {
            link.invalidate()
            displayLink = nil
        }
    }

    @objc private func step(_ link: CADisplayLink) {
        setNeedsDisplay()
    }

    // MARK: - Layout

    private func layoutMapIfNeeded() -> Bool {
        let w = bounds.width
        let h = bounds.height
        guard w > 0, h > 0 else { return false }
        if w == viewW && h == viewH && panel.width > 0
            && cachedTop == topInset && cachedBottom == bottomInset { return false }
        viewW = w
        viewH = h
        cachedTop = topInset
        cachedBottom = bottomInset
        let padX: CGFloat = w < 430 ? 8 : 18
        let top = max(topInset, 8)
        let bottom = max(top + 170, h - bottomInset)
        panel = CGRect(x: padX, y: top, width: max(1, w - padX * 2), height: max(1, bottom - top))
        fit = min(panel.width * 0.90, panel.height * 0.96 / ChinaGeometry.aspect)
        cx = panel.midX - fit * 0.034
        cy = panel.midY
        provincePaths = ChinaPainter.provincePaths(cx: cx, cy: cy, fit: fit)
        gratPath = ChinaPainter.graticulePath(cx: cx, cy: cy, fit: fit)
        layoutKey = ""
        return true
    }

    // MARK: - Labels

    private func buildPlacements(pins: [CityPin], curKey: String) -> [LabelPlacement] {
        let key = "\(Int(viewW))|\(Int(viewH))|\(Int(panel.minX))|\(Int(panel.minY))|\(Int(panel.width))|\(Int(panel.height))|\(isChinese ? "zh" : "en")|\(curKey)|\(pins.count)"
        if key == layoutKey { return placements }

        var items: [LabelItem] = []
        items.reserveCapacity(pins.count)
        for pin in pins {
            let pt = ChinaPainter.screenPoint(
                CGPoint(x: CGFloat(pin.nx), y: CGFloat(pin.ny)), cx: cx, cy: cy, fit: fit)
            let isCur = pin.city == curKey
            let fs: CGFloat
            if isCur {
                fs = isChinese ? 12.5 : 10.0
            } else {
                fs = isChinese ? 10.4 : 8.2
            }
            let text: String
            if isChinese {
                text = pin.city
            } else {
                text = pin.cityEn.isEmpty ? pin.city : pin.cityEn
            }
            let font = UIFont.systemFont(ofSize: fs, weight: isCur ? .bold : .semibold)
            items.append(LabelItem(city: pin.city, text: text, x: pt.x, y: pt.y, isCurrent: isCur,
                                   fontSize: fs, font: font, priority: isCur ? -1 : pin.pri))
        }
        let result = ChinaLabelLayout.layout(items: items, panel: panel)
        placements = result
        layoutKey = key
        return placements
    }

    // MARK: - Drawing

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        _ = layoutMapIfNeeded()
        guard viewW > 0, viewH > 0, fit > 0 else { return }

        let palette = ChinaPalette.palette(night: isNight)
        let pins = StationCatalog.cityPins
        let curKey = selectedCityKey ?? "北京"

        pinPoints.removeAll(keepingCapacity: true)
        for pin in pins {
            let pt = ChinaPainter.screenPoint(
                CGPoint(x: CGFloat(pin.nx), y: CGFloat(pin.ny)), cx: cx, cy: cy, fit: fit)
            pinPoints[pin.city] = pt
        }

        let radius: CGFloat = 26
        ctx.saveGState()
        ctx.addPath(UIBezierPath(roundedRect: panel, cornerRadius: radius).cgPath)
        ctx.clip()

        if let gratPath = gratPath {
            ChinaPainter.paintBase(ctx: ctx, rect: panel, palette: palette, lw: 1,
                                   paths: provincePaths, gratPath: gratPath)
        }

        let t = CGFloat(CACurrentMediaTime() - pulseStart)

        // 非当前城市的小圆点
        for pin in pins where pin.city != curKey {
            guard let pt = pinPoints[pin.city] else { continue }
            let r: CGFloat = 3.6
            let dotRect = CGRect(x: pt.x - r, y: pt.y - r, width: r * 2, height: r * 2)
            ctx.setFillColor(palette.dot.cgColor)
            if isNight {
                ctx.saveGState()
                ctx.setShadow(offset: .zero, blur: 7, color: palette.dotGlow.cgColor)
                ctx.fillEllipse(in: dotRect)
                ctx.restoreGState()
            } else {
                ctx.fillEllipse(in: dotRect)
                ctx.setStrokeColor(UIColor(hex: "FFFFFF", alpha: 0.85).cgColor)
                ctx.setLineWidth(1)
                ctx.strokeEllipse(in: dotRect)
            }
        }

        // 当前城市：呼吸光晕 + 圆点
        if let curPin = pins.first(where: { $0.city == curKey }), let pt = pinPoints[curPin.city],
           panel.insetBy(dx: 2, dy: 2).contains(pt) {
            let k = (sin(t * 2.2) + 1) / 2
            let glowRadius = 26 + k * 8
            let space = CGColorSpaceCreateDeviceRGB()
            if let gr = CGGradient(colorsSpace: space,
                                   colors: [palette.glow.cgColor, UIColor.clear.cgColor] as CFArray,
                                   locations: [0, 1]) {
                ctx.saveGState()
                ctx.drawRadialGradient(gr, startCenter: pt, startRadius: 1,
                                       endCenter: pt, endRadius: glowRadius,
                                       options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
                ctx.restoreGState()
            }
            let ringR = 7.5 + k * 11
            ctx.setStrokeColor(palette.curRing.withAlphaComponent(0.55 * (1 - k)).cgColor)
            ctx.setLineWidth(1.6)
            ctx.strokeEllipse(in: CGRect(x: pt.x - ringR, y: pt.y - ringR, width: ringR * 2, height: ringR * 2))

            let dotR: CGFloat = 5.4
            let dotRect = CGRect(x: pt.x - dotR, y: pt.y - dotR, width: dotR * 2, height: dotR * 2)
            ctx.setFillColor(palette.cur.cgColor)
            ctx.fillEllipse(in: dotRect)
            ctx.setStrokeColor(palette.ringLight.cgColor)
            ctx.setLineWidth(1.4)
            ctx.strokeEllipse(in: dotRect)
        }

        // 所有城市的标签 + 牵引线
        let out = buildPlacements(pins: pins, curKey: curKey)
        ctx.saveGState()
        ctx.setStrokeColor(palette.leader.cgColor)
        ctx.setLineWidth(0.8)
        ctx.setLineCap(.round)
        for p in out {
            guard let leader = p.leader else { continue }
            ctx.move(to: leader.a)
            ctx.addLine(to: leader.b)
        }
        ctx.strokePath()

        for p in out {
            let item = p.item
            let lx = p.box.minX + 2.5 + p.textWidth / 2
            let baseline = p.box.midY + item.fontSize * 0.36
            let shadow = NSShadow()
            shadow.shadowColor = palette.labelShadow
            shadow.shadowBlurRadius = item.isCurrent ? 3.4 : 2.6
            shadow.shadowOffset = .zero
            let color = item.isCurrent ? palette.curLabel : palette.label.withAlphaComponent(0.96)
            let attrs: [NSAttributedString.Key: Any] = [
                .font: item.font,
                .foregroundColor: color,
                .shadow: shadow
            ]
            let text = item.text as NSString
            text.draw(at: CGPoint(x: lx - p.textWidth / 2, y: baseline - item.font.ascender),
                      withAttributes: attrs)
        }
        ctx.restoreGState()
        ctx.restoreGState()

        // 面板外框
        ctx.saveGState()
        let frameRect = panel.insetBy(dx: 0.5, dy: 0.5)
        ctx.addPath(UIBezierPath(roundedRect: frameRect, cornerRadius: max(0, radius - 0.5)).cgPath)
        ctx.setStrokeColor(palette.frame.cgColor)
        ctx.setLineWidth(1)
        ctx.strokePath()
        ctx.restoreGState()
    }

    // MARK: - Touches

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        touchStart = touch.location(in: self)
        touchMoved = false
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let p = touch.location(in: self)
        if hypot(p.x - touchStart.x, p.y - touchStart.y) > 14 {
            touchMoved = true
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !touchMoved, let touch = touches.first else { return }
        let p = touch.location(in: self)
        if hypot(p.x - touchStart.x, p.y - touchStart.y) <= 14 {
            tap(at: p)
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchMoved = true
    }

    private func tap(at point: CGPoint) {
        guard panel.contains(point) else { return }
        let pins = StationCatalog.cityPins
        var best: CityPin?
        var bestDistance: CGFloat = 42
        for pin in pins {
            guard let pt = pinPoints[pin.city] else { continue }
            let d = hypot(pt.x - point.x, pt.y - point.y)
            if d < bestDistance {
                bestDistance = d
                best = pin
            }
        }
        guard let pin = best, !pin.ids.isEmpty else { return }
        let k = pinCycle[pin.city] ?? 0
        let id = pin.ids[k % pin.ids.count]
        pinCycle[pin.city] = k + 1
        if let station = StationCatalog.station(id) {
            onSelectStation?(station)
        }
    }
}
