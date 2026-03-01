import Foundation
import SwiftData

@Observable
final class HomeViewModel {
    var todayMinutes: Int = 0
    var weeklyMinutes: Int = 0
    var monthlyMinutes: Int = 0
    var appRecordedMinutes: Int = 0
    var startingHours: Int = 0
    var goalHours: Int = AppConstants.goalHoursDefault
    var todayByCategory: [InputCategory: Int] = [:]
    var favoriteMaterials: [Material] = []
    var errorMessage: String?

    var totalMinutes: Int {
        appRecordedMinutes + (startingHours * 60)
    }

    var totalHours: Double {
        Double(totalMinutes) / 60.0
    }

    var progressFraction: Double {
        guard goalHours > 0 else { return 0 }
        return min(totalHours / Double(goalHours), 1.0)
    }

    func refresh(context: ModelContext, logService: InputLogService) {
        let calendar = Calendar.current
        let now = Date()
        let startOfToday = calendar.startOfDay(for: now)

        logService.reload(context: context)

        appRecordedMinutes = logService.totalMinutes
        todayMinutes = logService.minutes(from: startOfToday)
        todayByCategory = logService.minutesByCategory(from: startOfToday)

        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? startOfToday
        weeklyMinutes = logService.minutes(from: startOfWeek)

        let startOfMonth = calendar.dateInterval(of: .month, for: now)?.start ?? startOfToday
        monthlyMinutes = logService.minutes(from: startOfMonth)

        goalHours = logService.goalHours(context: context)
        startingHours = logService.startingHours(context: context)
        favoriteMaterials = logService.favoriteMaterials(context: context)
    }

    func addQuickLog(material: Material, minutes: Int, context: ModelContext, logService: InputLogService) {
        let log = InputLog(
            category: material.category,
            durationMinutes: minutes,
            materialName: material.name,
            material: material
        )
        context.insert(log)
        if context.saveOrReturnError() != nil {
            errorMessage = "保存できませんでした"
            return
        }
        refresh(context: context, logService: logService)
    }
}
