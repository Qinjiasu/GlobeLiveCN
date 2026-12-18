import CoreGraphics
import Foundation
import QuartzCore
import UIKit

/// 地图上一座城市的待排标签。
struct LabelItem {
    let city: String
    let text: String
    let x: CGFloat
    let y: CGFloat
    let isCurrent: Bool
    let fontSize: CGFloat
    let font: UIFont
    let priority: Int
    var textWidth: CGFloat = 0
    var width: CGFloat = 0
    var height: CGFloat = 0
}

/// 一段短牵引线（从城市圆点连到标签边缘）。
struct LabelLeader {
    let a: CGPoint
    let b: CGPoint
}

/// 一个候选标签位置。
struct LabelCandidate {
    let box: CGRect
    let leader: LabelLeader?
    let gap: CGFloat
    let dir: String
    let slide: CGFloat
    let score: CGFloat
}

/// 最终选定的标签位置。
struct LabelPlacement {
    let item: LabelItem
    let box: CGRect
    let leader: LabelLeader?
    let textWidth: CGFloat
}

/// 31 座城市名称全部强制显示、零重叠的标签避让算法（从 Mini-App 逐行移植）。
///
/// 每座城市有 8 个方向 × 10 个距离（3.5–42pt）以及在上下左右方向上的小幅滑动候选；
/// 先用贪心给出初值，再做 min-conflicts 搜索：盒子互不重叠、牵引线不穿过别的标签、
/// 标签不盖住城市圆点、不出地图面板。密集区（京津冀 · 长三角 · 珠三角 · 闽台）
/// 向外散开并保留一条细牵引线指回圆点。
enum ChinaLabelLayout {
    private struct Dir {
        let name: String
        let dx: CGFloat
        let dy: CGFloat
        let pen: CGFloat
    }

    private static let dirs: [Dir] = [
        Dir(name: "N", dx: 0, dy: -1, pen: 0),
        Dir(name: "NE", dx: 0.72, dy: -0.72, pen: -0.6),
        Dir(name: "E", dx: 1, dy: 0, pen: 0),
        Dir(name: "NW", dx: -0.72, dy: -0.72, pen: -0.6),
        Dir(name: "W", dx: -1, dy: 0, pen: 0),
        Dir(name: "SE", dx: 0.72, dy: 0.72, pen: 0.8),
        Dir(name: "S", dx: 0, dy: 1, pen: 0.6),
        Dir(name: "SW", dx: -0.72, dy: 0.72, pen: 0.8)
    ]
    private static let gaps: [CGFloat] = [3.5, 7, 11, 15, 20, 25, 30, 35, 40, 42]
    private static let slides: [CGFloat] = [-10, 0, 10]

    // MARK: - Geometry helpers

    /// Liang–Barsky：线段是否穿过（加边距的）矩形。
    private static func segRectHit(_ line: LabelLeader, _ box: CGRect, _ pad: CGFloat) -> Bool {
        let x0 = box.minX - pad
        let x3 = box.maxX + pad
        let y0 = box.minY - pad
        let y3 = box.maxY + pad
        let x1 = line.a.x
        let y1 = line.a.y
        let x2 = line.b.x
        let y2 = line.b.y
        let dx = x2 - x1
        let dy = y2 - y1
        var t0: CGFloat = 0
        var t1: CGFloat = 1
        let p: [CGFloat] = [-dx, dx, -dy, dy]
        let q: [CGFloat] = [x1 - x0, x3 - x1, y1 - y0, y3 - y1]
        for i in 0..<4 {
            if abs(p[i]) < 1e-9 {
                if q[i] < 0 { return false }
                continue
            }
            let t = q[i] / p[i]
            if p[i] < 0 {
                if t > t1 { return false }
                if t > t0 { t0 = t }
            } else {
                if t < t0 { return false }
                if t < t1 { t1 = t }
            }
        }
        return t0 <= t1
    }

    private static func segsCross(_ a: LabelLeader, _ b: LabelLeader) -> Bool {
        let ax = a.a.x
        let ay = a.a.y
        let bx = a.b.x
        let by = a.b.y
        let cx = b.a.x
        let cy = b.a.y
        let dx = b.b.x
        let dy = b.b.y
        let o1 = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
        let o2 = (bx - ax) * (dy - ay) - (by - ay) * (dx - ax)
        let o3 = (dx - cx) * (ay - cy) - (dy - cy) * (ax - cx)
        let o4 = (dx - cx) * (by - cy) - (dy - cy) * (bx - cx)
        return o1 * o2 < 0 && o3 * o4 < 0
    }

    private static func ptSegDist(px: CGFloat, py: CGFloat, _ line: LabelLeader) -> CGFloat {
        let x1 = line.a.x
        let y1 = line.a.y
        let dx = line.b.x - x1
        let dy = line.b.y - y1
        let len2 = dx * dx + dy * dy
        if len2 < 1e-9 { return hypot(px - x1, py - y1) }
        var t = ((px - x1) * dx + (py - y1) * dy) / len2
        t = t < 0 ? 0 : (t > 1 ? 1 : t)
        return hypot(px - (x1 + t * dx), py - (y1 + t * dy))
    }

    /// 可复现的伪随机数（与 Mini-App 的 rngFrom 同一套 32 位运算）。
    private static func rngFrom(_ seed: UInt32) -> () -> Double {
        var a = seed
        return {
            a = a &+ 0x6D2B79F5
            var x = a
            x = (x ^ (x >> 15)) &* (x | 1)
            x = x ^ (x &+ ((x ^ (x >> 7)) &* (x | 61)))
            return Double(x ^ (x >> 14)) / 4294967296.0
        }
    }

    // MARK: - Conflicts

    private static func labConflict(_ a: LabelCandidate, _ b: LabelCandidate) -> Double {
        var c: Double = 0
        let A = a.box
        let B = b.box
        if A.minX < B.maxX + 1.5 && A.maxX > B.minX - 1.5 && A.minY < B.maxY + 1.5 && A.maxY > B.minY - 1.5 {
            c += 10
        }
        if let la = a.leader, segRectHit(la, B, 1) { c += 6 }
        if let lb = b.leader, segRectHit(lb, A, 1) { c += 6 }
        if let la = a.leader, let lb = b.leader, segsCross(la, lb) { c += 2 }
        return c
    }

    // MARK: - Candidates

    private static func labelCands(index: Int, items: [LabelItem], panel: CGRect) -> [LabelCandidate] {
        let it = items[index]
        let x = it.x
        let y = it.y
        let w = it.width
        let h = it.height

        var mx: CGFloat = 0
        var my: CGFloat = 0
        var nb: CGFloat = 0
        for (j, q) in items.enumerated() where j != index {
            if hypot(q.x - x, q.y - y) < 36 {
                mx += q.x
                my += q.y
                nb += 1
            }
        }
        var ox: CGFloat = 0
        var oy: CGFloat = 0
        var hasOut = false
        if nb > 0 {
            let vx = x - mx / nb
            let vy = y - my / nb
            let len = hypot(vx, vy)
            if len > 1e-6 {
                ox = vx / len
                oy = vy / len
                hasOut = true
            }
        }

        var raw: [LabelCandidate] = []
        for g in gaps {
            for d in dirs {
                let diagonal = d.dx != 0 && d.dy != 0
                let slideList: [CGFloat] = diagonal ? [0] : slides
                for sl in slideList {
                    var bx0: CGFloat
                    var by0: CGFloat
                    if diagonal {
                        bx0 = d.dx == 1 ? x + g * 0.72 : x - g * 0.72 - w
                        by0 = d.dy == -1 ? y - g * 0.72 - h : y + g * 0.72
                    } else if d.dx == 1 {
                        bx0 = x + g
                        by0 = y - h / 2 + sl
                    } else if d.dx == -1 {
                        bx0 = x - g - w
                        by0 = y - h / 2 + sl
                    } else if d.dy == -1 {
                        bx0 = x - w / 2 + sl
                        by0 = y - g - h
                    } else {
                        bx0 = x - w / 2 + sl
                        by0 = y + g
                    }
                    if bx0 < panel.minX + 4 || bx0 + w > panel.maxX - 4
                        || by0 < panel.minY + 4 || by0 + h > panel.maxY - 4 {
                        continue
                    }
                    var bad = false
                    for (j, q) in items.enumerated() where j != index {
                        if q.x > bx0 - 2.5 && q.x < bx0 + w + 2.5 && q.y > by0 - 2.5 && q.y < by0 + h + 2.5 {
                            bad = true
                            break
                        }
                    }
                    if bad { continue }

                    var leader: LabelLeader? = nil
                    if g > 6 {
                        let nx = min(max(x, bx0), bx0 + w)
                        let ny = min(max(y, by0), by0 + h)
                        let ddx = nx - x
                        let ddy = ny - y
                        let len = hypot(ddx, ddy)
                        let r: CGFloat = it.isCurrent ? 5.6 : 4.2
                        if len <= r + 0.5 { continue }
                        let sx = x + ddx / len * r
                        let sy = y + ddy / len * r
                        let candidate = LabelLeader(a: CGPoint(x: sx, y: sy), b: CGPoint(x: nx, y: ny))
                        var blocked = false
                        for (j, q) in items.enumerated() where j != index {
                            if ptSegDist(px: q.x, py: q.y, candidate) < 3 {
                                blocked = true
                                break
                            }
                        }
                        if blocked { continue }
                        leader = candidate
                    }

                    var score = g * 1.1 + d.pen + abs(sl) * 0.12
                    if hasOut { score -= 3.2 * (d.dx * ox + d.dy * oy) }
                    if leader != nil && g > 34 { score += 2.5 }
                    raw.append(LabelCandidate(box: CGRect(x: bx0, y: by0, width: w, height: h),
                                              leader: leader, gap: g, dir: d.name, slide: sl, score: score))
                }
            }
        }
        raw.sort { $0.score < $1.score }

        var kept: [LabelCandidate] = []
        var seen = Set<String>()
        for c in raw {
            let tier: Int
            if c.gap <= 7 { tier = 0 } else if c.gap <= 20 { tier = 1 } else if c.gap <= 34 { tier = 2 } else { tier = 3 }
            let key = "\(c.dir)\(Int(c.slide))|\(tier)"
            if seen.contains(key) { continue }
            seen.insert(key)
            kept.append(c)
        }
        if kept.count < 72 {
            for c in raw where kept.count < 72 {
                if !kept.contains(where: { $0.box == c.box && $0.dir == c.dir && $0.slide == c.slide && $0.gap == c.gap }) {
                    kept.append(c)
                }
            }
        }
        return kept
    }

    // MARK: - Search

    private static func greedyInit(cands: [[LabelCandidate]], prio: [Int],
                                   rnd: (() -> Double)?) -> [Int] {
        let n = cands.count
        var cur = [Int](repeating: 0, count: n)
        var used: [Int] = []
        for i in prio {
            let cl = cands[i]
            var bestK = 0
            var bestC = Double.infinity
            var ties = 0
            for k in 0..<cl.count {
                var c: Double = 0
                for j in used {
                    c += labConflict(cl[k], cands[j][cur[j]])
                }
                if let rnd = rnd, c == bestC {
                    ties += 1
                    if rnd() * Double(ties) < 1 { bestK = k }
                } else if c < bestC {
                    bestC = c
                    bestK = k
                    ties = 1
                    if c == 0 { break }
                }
            }
            cur[i] = bestK
            used.append(i)
        }
        return cur
    }

    private static func minConflicts(cands: [[LabelCandidate]], seed: UInt32,
                                     init initial: [Int]?, randomInit: Bool) -> (cur: [Int], total: Double) {
        let n = cands.count
        let rnd = rngFrom(seed)
        var cur = [Int](repeating: 0, count: n)
        if let initial = initial {
            cur = initial
        } else if randomInit {
            for i in 0..<n {
                let c = cands[i].count
                cur[i] = c > 0 ? Int(rnd() * Double(c)) : 0
            }
        }

        var mx: [[Double]] = cands.map { [Double](repeating: 0, count: $0.count) }
        for i in 0..<n {
            for j in (i + 1)..<n {
                let ci = cands[i]
                let cj = cands[j]
                for ki in 0..<ci.count {
                    mx[i][ki] += labConflict(ci[ki], cj[cur[j]])
                }
                for kj in 0..<cj.count {
                    mx[j][kj] += labConflict(ci[cur[i]], cj[kj])
                }
            }
        }

        var lastTot: Double = -1
        var stall = 0
        for _ in 0..<3000 {
            var tot: Double = 0
            var conf: [Int] = []
            for i in 0..<n {
                let cc = mx[i][cur[i]]
                tot += cc
                if cc > 0 { conf.append(i) }
            }
            if conf.isEmpty { return (cur, 0) }
            if tot >= lastTot - 1e-9 { stall += 1 } else { stall = 0 }
            lastTot = tot
            if stall > 200 { break }

            let i = conf[min(conf.count - 1, Int(rnd() * Double(conf.count)))]
            let cl = cands[i]
            let mi = mx[i]
            let oldK = cur[i]
            var newK = oldK
            if rnd() < 0.3 {
                var top: [(Double, Int)] = []
                for k in 0..<cl.count {
                    let v = mi[k] * 1000 + cl[k].score
                    if top.count < 12 {
                        top.append((v, k))
                        top.sort { $0.0 < $1.0 }
                    } else if v < top[11].0 {
                        top[11] = (v, k)
                        top.sort { $0.0 < $1.0 }
                    }
                }
                newK = top[min(top.count - 1, Int(rnd() * Double(top.count)))].1
            } else {
                var mn = Double.infinity
                for k in 0..<cl.count {
                    let v = mi[k] * 1000 + cl[k].score
                    if v < mn { mn = v }
                }
                var ties: [Int] = []
                for k in 0..<cl.count where mi[k] * 1000 + cl[k].score <= mn + 1e-9 {
                    ties.append(k)
                }
                newK = ties[min(ties.count - 1, Int(rnd() * Double(ties.count)))]
                if newK == oldK && cl.count > 1 {
                    var mn2 = Double.infinity
                    var k2 = oldK
                    for k in 0..<cl.count where k != oldK {
                        let v = mi[k] * 1000 + cl[k].score
                        if v < mn2 { mn2 = v; k2 = k }
                    }
                    newK = k2
                }
            }
            if newK == oldK { continue }
            let ca = cl[newK]
            let cb = cl[oldK]
            for j in 0..<n where j != i {
                let cj = cands[j]
                var mj = mx[j]
                for k in 0..<cj.count {
                    mj[k] += labConflict(cj[k], ca) - labConflict(cj[k], cb)
                }
                mx[j] = mj
            }
            cur[i] = newK
        }
        var total: Double = 0
        for i in 0..<n { total += mx[i][cur[i]] }
        return (cur, total / 2)
    }

    // MARK: - Entry point

    /// 为 31 座城市排出零重叠的标签位置。
    static func layout(items input: [LabelItem], panel: CGRect) -> [LabelPlacement] {
        var items = input
        for i in items.indices {
            let size = (items[i].text as NSString).size(withAttributes: [.font: items[i].font])
            items[i].textWidth = size.width
            items[i].width = size.width + 5
            items[i].height = items[i].fontSize + 3
        }

        let cands: [[LabelCandidate]] = items.indices.map { labelCands(index: $0, items: items, panel: panel) }
        guard !items.isEmpty, cands.allSatisfy({ !$0.isEmpty }) else { return [] }

        var crowd = [Int](repeating: 0, count: items.count)
        for i in items.indices {
            if items[i].isCurrent {
                crowd[i] = -99
                continue
            }
            var c = 0
            for j in items.indices where j != i {
                if hypot(items[i].x - items[j].x, items[i].y - items[j].y) < 30 { c += 1 }
            }
            crowd[i] = c
        }
        var prio = Array(items.indices)
        prio.sort { crowd[$0] < crowd[$1] }
        let init0 = greedyInit(cands: cands, prio: prio, rnd: nil)

        let t0 = CACurrentMediaTime()
        var bestCur = init0
        var bestTotal = Double.infinity
        for attempt in 0..<16 {
            var initial: [Int]? = nil
            var randomInit = false
            if attempt == 0 {
                initial = init0
            } else if attempt < 4 {
                let rndA = rngFrom(UInt32(0x7f4a7c15) &+ UInt32(attempt * 104729))
                var shuffled = prio
                if shuffled.count > 1 {
                    for k in stride(from: shuffled.count - 1, through: 1, by: -1) {
                        let j = min(k, Int(rndA() * Double(k + 1)))
                        shuffled.swapAt(k, j)
                    }
                }
                initial = greedyInit(cands: cands, prio: shuffled, rnd: rndA)
            } else if attempt < 8 {
                initial = init0
            } else {
                initial = nil
                randomInit = true
            }
            let seed = UInt32(0x1a2b3c4d) &+ UInt32(attempt * 7919)
            let result = minConflicts(cands: cands, seed: seed, init: initial, randomInit: randomInit)
            if result.total < bestTotal {
                bestTotal = result.total
                bestCur = result.cur
            }
            if result.total == 0 { break }
            if attempt >= 1 && CACurrentMediaTime() - t0 > 0.6 { break }
        }

        var out: [LabelPlacement] = []
        out.reserveCapacity(items.count)
        for i in items.indices {
            let k = min(max(bestCur[i], 0), cands[i].count - 1)
            let c = cands[i][k]
            out.append(LabelPlacement(item: items[i], box: c.box, leader: c.leader, textWidth: items[i].textWidth))
        }
        if bestTotal > 0 {
            // 极端小屏上万一仍有冲突：按优先级保留互不冲突的子集，宁缺不叠。
            let order = out.indices.sorted { out[$0].item.priority < out[$1].item.priority }
            var keep: [Int] = []
            for i in order {
                var ok = true
                for j in keep {
                    let a = LabelCandidate(box: out[i].box, leader: out[i].leader, gap: 0, dir: "", slide: 0, score: 0)
                    let b = LabelCandidate(box: out[j].box, leader: out[j].leader, gap: 0, dir: "", slide: 0, score: 0)
                    if labConflict(a, b) > 0 { ok = false; break }
                }
                if ok { keep.append(i) }
            }
            return keep.map { out[$0] }
        }
        return out
    }
}
