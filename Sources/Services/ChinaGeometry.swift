import CoreGraphics
import Foundation

/// 一条省级轮廓（已经换算成地图归一化坐标）。
struct ProvinceShape {
    let name: String
    let rings: [[CGPoint]]
}

/// 中国地图的离线几何：34 个省级行政区的轮廓（`china.json`，与 Mini-App 同一份数据）。
///
/// 投影为 Albers 等积圆锥（标准纬线 25°N / 47°N，中央经线 105°E），
/// 归一化后 X 轴按全国东西宽度铺满 0...1，Y 轴以同一比例缩放，aspect 即地图高宽比。
/// 只用主图轮廓，不含南海诸岛附图框。
enum ChinaGeometry {
    struct Loaded {
        let aspect: CGFloat
        let provinces: [ProvinceShape]
        let graticule: [[CGPoint]]
        let x0: CGFloat
        let y1: CGFloat
        let w0: CGFloat
    }

    private static let d2r = Double.pi / 180
    private static let l0 = 105.0 * Double.pi / 180
    private static let p1 = 25.0 * Double.pi / 180
    private static let p2 = 47.0 * Double.pi / 180
    private static let n = (sin(p1) + sin(p2)) / 2
    private static let c = cos(p1) * cos(p1) + 2 * n * sin(p1)
    private static let r0 = sqrt(c) / n

    static let data: Loaded = load()

    static var aspect: CGFloat { data.aspect }
    static var provinces: [ProvinceShape] { data.provinces }
    static var graticule: [[CGPoint]] { data.graticule }

    /// Albers 等积圆锥投影（与 Mini-App 的 `albers()` 逐行一致）。
    static func albers(lng: Double, lat: Double) -> CGPoint {
        let rho = sqrt(max(0, c - 2 * n * sin(lat * d2r))) / n
        let th = n * (lng * d2r - l0)
        return CGPoint(x: CGFloat(rho * sin(th)), y: CGFloat(r0 - rho * cos(th)))
    }

    /// 经纬度 → 归一化地图坐标（x 0...1，y 0...aspect）。
    static func normalized(lng: Double, lat: Double) -> CGPoint {
        let q = albers(lng: lng, lat: lat)
        let d = data
        return CGPoint(x: (q.x - d.x0) / d.w0, y: (d.y1 - q.y) / d.w0)
    }

    private static func load() -> Loaded {
        guard let url = Bundle.main.url(forResource: "china", withExtension: "json"),
              let raw = try? Data(contentsOf: url),
              let object = try? JSONSerialization.jsonObject(with: raw) as? [String: Any],
              let list = object["p"] as? [[Any]] else {
            return Loaded(aspect: 0.84, provinces: [], graticule: [], x0: 0, y1: 1, w0: 1)
        }

        // 第一遍：把每条省界的经纬度投到 Albers 平面，求全国外接框。
        var rawProvinces: [(String, [[CGPoint]])] = []
        var xMin = CGFloat.greatestFiniteMagnitude
        var xMax = -CGFloat.greatestFiniteMagnitude
        var yMin = CGFloat.greatestFiniteMagnitude
        var yMax = -CGFloat.greatestFiniteMagnitude
        for entry in list {
            guard entry.count >= 2, let name = entry[0] as? String,
                  let ringGroups = entry[1] as? [[Double]] else { continue }
            var rings: [[CGPoint]] = []
            for flat in ringGroups {
                var pts: [CGPoint] = []
                pts.reserveCapacity(flat.count / 2)
                var i = 0
                while i + 1 < flat.count {
                    let q = albers(lng: flat[i], lat: flat[i + 1])
                    pts.append(q)
                    if q.x < xMin { xMin = q.x }
                    if q.x > xMax { xMax = q.x }
                    if q.y < yMin { yMin = q.y }
                    if q.y > yMax { yMax = q.y }
                    i += 2
                }
                rings.append(pts)
            }
            rawProvinces.append((name, rings))
        }
        let w0 = max(1e-6, xMax - xMin)
        let h0 = max(1e-6, yMax - yMin)
        let aspect = h0 / w0

        func norm(_ p: CGPoint) -> CGPoint {
            CGPoint(x: (p.x - xMin) / w0, y: (yMax - p.y) / w0)
        }

        let provinces = rawProvinces.map { name, rings -> ProvinceShape in
            ProvinceShape(name: name, rings: rings.map { $0.map(norm) })
        }

        // 每 10° 一条淡经纬网（与 Mini-App 相同范围）。
        //
        // 注意：这里只能用局部的 norm(albers(...)) 换算，绝不能调用 normalized(lng:lat:)。
        // normalized 会读取 `ChinaGeometry.data`，而 data 此刻正是由 load() 初始化的
        // static let；重入 swift_once / dispatch_once 会在启动首帧直接崩溃（EXC_BAD_INSTRUCTION）。
        var graticule: [[CGPoint]] = []
        var lng: Double = 80
        while lng <= 140 {
            var line: [CGPoint] = []
            var lat: Double = 14
            while lat <= 56 {
                line.append(norm(albers(lng: lng, lat: lat)))
                lat += 1
            }
            graticule.append(line)
            lng += 10
        }
        var lat: Double = 20
        while lat <= 50 {
            var line: [CGPoint] = []
            var lng2: Double = 70
            while lng2 <= 145 {
                line.append(norm(albers(lng: lng2, lat: lat)))
                lng2 += 1
            }
            graticule.append(line)
            lat += 10
        }

        return Loaded(aspect: aspect, provinces: provinces, graticule: graticule,
                      x0: xMin, y1: yMax, w0: w0)
    }
}
