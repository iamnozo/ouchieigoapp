import Foundation
import SwiftData

@Model
final class Material {
    var id: UUID
    var name: String
    var category: InputCategory
    var iconName: String
    var isFavorite: Bool
    var createdAt: Date

    @Relationship(deleteRule: .nullify, inverse: \InputLog.material)
    var logs: [InputLog]

    init(
        name: String,
        category: InputCategory,
        iconName: String = "book.fill",
        isFavorite: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.category = category
        self.iconName = iconName
        self.isFavorite = isFavorite
        self.createdAt = Date()
        self.logs = []
    }
}
