import Foundation
import SwiftData

@Model
final class OutputLog {
    var id: UUID
    var date: Date
    var content: String
    var isFirstWord: Bool

    init(
        date: Date = Date(),
        content: String,
        isFirstWord: Bool = false
    ) {
        self.id = UUID()
        self.date = date
        self.content = content
        self.isFirstWord = isFirstWord
    }
}
