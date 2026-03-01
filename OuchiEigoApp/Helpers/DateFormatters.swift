import Foundation

enum AppDateFormatter {
    private static let jaLocale = Locale(identifier: "ja_JP")

    static let dateOnly: DateFormatter = {
        let f = DateFormatter()
        f.locale = jaLocale
        f.dateFormat = "M月d日(E)"
        return f
    }()

    static let dateTime: DateFormatter = {
        let f = DateFormatter()
        f.locale = jaLocale
        f.dateFormat = "M月d日 HH:mm"
        return f
    }()

    static let monthYear: DateFormatter = {
        let f = DateFormatter()
        f.locale = jaLocale
        f.dateFormat = "yyyy年M月"
        return f
    }()

    static let yearMonthDay: DateFormatter = {
        let f = DateFormatter()
        f.locale = jaLocale
        f.dateFormat = "yyyy/MM/dd"
        return f
    }()

    static func minutesToDisplayText(_ minutes: Int) -> String {
        let h = minutes / 60
        let m = minutes % 60
        if h > 0 && m > 0 {
            return "\(h)時間\(m)分"
        } else if h > 0 {
            return "\(h)時間"
        }
        return "\(m)分"
    }

    static func hoursDisplayText(_ totalMinutes: Int) -> String {
        let hours = Double(totalMinutes) / 60.0
        if hours >= 1 {
            return String(format: "%.1f時間", hours)
        }
        return "\(totalMinutes)分"
    }
}
