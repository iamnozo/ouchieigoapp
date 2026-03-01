import Foundation
import SwiftUI
import SwiftData

/// Shared aggregation logic for InputLog queries, used by multiple ViewModels.
/// A single instance is created in ContentView and shared via Environment.
@Observable
final class InputLogService {
    private(set) var allLogs: [InputLog] = []

    #if DEBUG
    func setLogsForTesting(_ logs: [InputLog]) {
        allLogs = logs
    }
    #endif

    func reload(context: ModelContext) {
        let descriptor = FetchDescriptor<InputLog>()
        allLogs = (try? context.fetch(descriptor)) ?? []
    }

    // MARK: - Totals

    var totalMinutes: Int {
        allLogs.reduce(0) { $0 + $1.durationMinutes }
    }

    var totalHours: Double {
        Double(totalMinutes) / 60.0
    }

    // MARK: - Date-range filtering

    func minutes(from startDate: Date, to endDate: Date = .distantFuture) -> Int {
        allLogs
            .filter { $0.date >= startDate && $0.date < endDate }
            .reduce(0) { $0 + $1.durationMinutes }
    }

    func logs(from startDate: Date, to endDate: Date = .distantFuture) -> [InputLog] {
        allLogs.filter { $0.date >= startDate && $0.date < endDate }
    }

    // MARK: - Category breakdown

    func minutesByCategory(from startDate: Date, to endDate: Date = .distantFuture) -> [InputCategory: Int] {
        var result: [InputCategory: Int] = [:]
        for log in allLogs where log.date >= startDate && log.date < endDate {
            result[log.category, default: 0] += log.durationMinutes
        }
        return result
    }

    // MARK: - Heatmap

    func heatmap(for month: Date, calendar: Calendar = .current) -> [Date: Int] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: month) else { return [:] }
        let daysCount = calendar.range(of: .day, in: .month, for: month)?.count ?? 30

        var result: [Date: Int] = [:]
        for day in 0..<daysCount {
            guard let date = calendar.date(byAdding: .day, value: day, to: monthInterval.start) else { continue }
            let dayStart = calendar.startOfDay(for: date)
            let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
            let total = allLogs
                .filter { $0.date >= dayStart && $0.date < dayEnd }
                .reduce(0) { $0 + $1.durationMinutes }
            result[dayStart] = total
        }
        return result
    }

    // MARK: - Streak

    func currentStreak(calendar: Calendar = .current) -> Int {
        let today = calendar.startOfDay(for: Date())
        var streak = 0
        var checkDate = today

        while streak <= 365 {
            let hasLogs = allLogs.contains { calendar.startOfDay(for: $0.date) == checkDate }
            if !hasLogs && checkDate != today {
                break
            }
            if hasLogs {
                streak += 1
            }
            guard let prev = calendar.date(byAdding: .day, value: -1, to: checkDate) else { break }
            checkDate = prev
        }
        return streak
    }

    // MARK: - Profile data

    func profile(context: ModelContext) -> ChildProfile? {
        let descriptor = FetchDescriptor<ChildProfile>()
        return (try? context.fetch(descriptor))?.first
    }

    func goalHours(context: ModelContext) -> Int {
        profile(context: context)?.goalHours ?? AppConstants.goalHoursDefault
    }

    func startingHours(context: ModelContext) -> Int {
        profile(context: context)?.startingHours ?? 0
    }

    // MARK: - Favorite materials

    func favoriteMaterials(context: ModelContext) -> [Material] {
        var descriptor = FetchDescriptor<Material>(
            predicate: #Predicate { $0.isFavorite }
        )
        descriptor.sortBy = [SortDescriptor(\.name)]
        return (try? context.fetch(descriptor)) ?? []
    }
}

// MARK: - Environment support

private struct InputLogServiceKey: EnvironmentKey {
    nonisolated(unsafe) static let defaultValue = InputLogService()
}

extension EnvironmentValues {
    var inputLogService: InputLogService {
        get { self[InputLogServiceKey.self] }
        set { self[InputLogServiceKey.self] = newValue }
    }
}
