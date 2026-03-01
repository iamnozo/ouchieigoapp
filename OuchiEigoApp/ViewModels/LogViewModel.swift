import Foundation
import SwiftData

@Observable
final class LogViewModel {
    enum Tab: String, CaseIterable {
        case input = "インプット"
        case output = "アウトプット"
    }

    var selectedTab: Tab = .input
    var selectedCategory: InputCategory?
    var errorMessage: String?

    func filteredInputLogs(_ logs: [InputLog]) -> [InputLog] {
        var result = logs
        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }
        return result.sorted { $0.date > $1.date }
    }

    func groupedByDate(_ logs: [InputLog]) -> [(date: String, logs: [InputLog])] {
        let filtered = filteredInputLogs(logs)
        let grouped = Dictionary(grouping: filtered) { log in
            AppDateFormatter.dateOnly.string(from: log.date)
        }
        return grouped.map { (date: $0.key, logs: $0.value) }
            .sorted { ($0.logs.first?.date ?? .distantPast) > ($1.logs.first?.date ?? .distantPast) }
    }

    func groupedOutputsByDate(_ logs: [OutputLog]) -> [(date: String, logs: [OutputLog])] {
        let sorted = logs.sorted { $0.date > $1.date }
        let grouped = Dictionary(grouping: sorted) { log in
            AppDateFormatter.dateOnly.string(from: log.date)
        }
        return grouped.map { (date: $0.key, logs: $0.value) }
            .sorted { ($0.logs.first?.date ?? .distantPast) > ($1.logs.first?.date ?? .distantPast) }
    }

    // MARK: - Save

    func saveInputLog(
        date: Date,
        category: InputCategory,
        durationMinutes: Int,
        materialName: String?,
        material: Material?,
        note: String?,
        context: ModelContext
    ) {
        let log = InputLog(
            date: date,
            category: category,
            durationMinutes: durationMinutes,
            materialName: materialName,
            material: material,
            note: note
        )
        context.insert(log)
        if context.saveOrReturnError() != nil {
            errorMessage = "保存できませんでした"
        }
    }

    func saveOutputLog(
        date: Date,
        content: String,
        isFirstWord: Bool,
        context: ModelContext
    ) {
        let log = OutputLog(
            date: date,
            content: content,
            isFirstWord: isFirstWord
        )
        context.insert(log)
        if context.saveOrReturnError() != nil {
            errorMessage = "保存できませんでした"
        }
    }
}
