import Foundation
import SwiftData

@Observable
final class ReportViewModel {
    var weeklyMinutes: Int = 0
    var weeklyByCategory: [InputCategory: Int] = [:]
    var monthlyHeatmap: [Date: Int] = [:]
    var currentMonth: Date = Date()
    var appRecordedMinutes: Int = 0
    var startingHours: Int = 0
    var streakDays: Int = 0

    var totalMinutes: Int {
        appRecordedMinutes + (startingHours * 60)
    }

    func refresh(context: ModelContext, logService: InputLogService) {
        let calendar = Calendar.current

        logService.reload(context: context)

        appRecordedMinutes = logService.totalMinutes
        startingHours = logService.startingHours(context: context)

        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        weeklyMinutes = logService.minutes(from: startOfWeek)
        weeklyByCategory = logService.minutesByCategory(from: startOfWeek)
        monthlyHeatmap = logService.heatmap(for: currentMonth, calendar: calendar)
        streakDays = logService.currentStreak(calendar: calendar)
    }

    func previousMonth() {
        currentMonth = Calendar.current.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
    }

    func nextMonth() {
        currentMonth = Calendar.current.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
    }

    var canGoNext: Bool {
        let calendar = Calendar.current
        let currentMonthStart = calendar.dateInterval(of: .month, for: currentMonth)?.start ?? Date()
        let todayMonthStart = calendar.dateInterval(of: .month, for: Date())?.start ?? Date()
        return currentMonthStart < todayMonthStart
    }
}
