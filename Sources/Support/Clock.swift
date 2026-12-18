import Foundation

/// 把时间换算成北京时间，并做一点格式化。
enum Clock {
    static let beijingTimeZone = "Asia/Shanghai"

    /// `HH:mm`（24 小时制），按 IANA 时区标识。
    static func localTime(timeZoneID: String = beijingTimeZone, date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "HH:mm"
        formatter.timeZone = TimeZone(identifier: timeZoneID) ?? .current
        return formatter.string(from: date)
    }

    /// 倒计时 `m:ss`。
    static func countdown(_ seconds: Int) -> String {
        let left = max(0, seconds)
        return String(format: "%d:%02d", left / 60, left % 60)
    }
}
