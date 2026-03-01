import Foundation
import SwiftData

@Observable
final class MaterialViewModel {
    var name: String = ""
    var category: InputCategory = .screen
    var iconName: String = "book.fill"
    var isFavorite: Bool = false

    var errorMessage: String?

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static let availableIcons = [
        "play.rectangle.fill", "headphones", "book.fill",
        "bubble.left.and.bubble.right.fill", "star.fill",
        "music.note", "tv.fill", "gamecontroller.fill",
        "pencil.and.outline", "abc", "textformat.abc",
        "globe", "person.2.fill", "theatermasks.fill",
        "paintpalette.fill", "puzzlepiece.fill"
    ]

    func loadMaterial(_ material: Material) {
        name = material.name
        category = material.category
        iconName = material.iconName
        isFavorite = material.isFavorite
    }

    func saveMaterial(context: ModelContext) {
        let material = Material(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            category: category,
            iconName: iconName,
            isFavorite: isFavorite
        )
        context.insert(material)
        if context.saveOrReturnError() != nil {
            errorMessage = "保存できませんでした"
        }
    }

    func updateMaterial(_ material: Material, context: ModelContext) {
        material.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        material.category = category
        material.iconName = iconName
        material.isFavorite = isFavorite
        if context.saveOrReturnError() != nil {
            errorMessage = "保存できませんでした"
        }
    }
}
