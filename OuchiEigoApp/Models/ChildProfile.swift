import Foundation
import SwiftData

@Model
final class ChildProfile {
    var id: UUID
    var name: String
    var birthDate: Date
    var goalHours: Int
    var startingHours: Int

    init(name: String, birthDate: Date, goalHours: Int = AppConstants.goalHoursDefault, startingHours: Int = 0) {
        self.id = UUID()
        self.name = name
        self.birthDate = birthDate
        self.goalHours = goalHours
        self.startingHours = startingHours
    }

    var ageInMonths: Int {
        Calendar.current.dateComponents([.month], from: birthDate, to: Date()).month ?? 0
    }

    var ageDisplayText: String {
        Self.ageDisplayText(for: birthDate)
    }

    static func ageDisplayText(for birthDate: Date) -> String {
        let months = Calendar.current.dateComponents([.month], from: birthDate, to: Date()).month ?? 0
        let years = months / 12
        let remaining = months % 12
        if years > 0 {
            return "\(years)歳\(remaining)ヶ月"
        }
        return "\(remaining)ヶ月"
    }

    /// 初期プロファイルとデフォルト教材を作成。失敗時はエラーを返す。
    static func createWithDefaults(
        name: String,
        birthDate: Date,
        goalHours: Int,
        startingHours: Int = 0,
        context: ModelContext
    ) -> Error? {
        let profile = ChildProfile(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            birthDate: birthDate,
            goalHours: goalHours,
            startingHours: startingHours
        )
        context.insert(profile)

        for def in AppConstants.defaultMaterialDefs {
            context.insert(Material(name: def.name, category: def.category, iconName: def.iconName, isFavorite: true))
        }

        return context.saveOrReturnError()
    }
}
