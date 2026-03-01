import Foundation
import SwiftData

@Model
final class InputLog {
    var id: UUID
    var date: Date
    var category: InputCategory
    var durationMinutes: Int
    var materialName: String?
    var material: Material?
    var note: String?

    init(
        date: Date = Date(),
        category: InputCategory,
        durationMinutes: Int,
        materialName: String? = nil,
        material: Material? = nil,
        note: String? = nil
    ) {
        self.id = UUID()
        self.date = date
        self.category = category
        self.durationMinutes = durationMinutes
        self.materialName = materialName
        self.material = material
        self.note = note
    }

    var resolvedName: String {
        materialName ?? material?.name ?? category.displayName
    }
}
