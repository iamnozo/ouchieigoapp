import Foundation

enum InputCategory: String, Codable, CaseIterable, Identifiable {
    case screen
    case audio
    case book
    case app
    case talk
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .screen: "動画"
        case .audio: "かけ流し"
        case .book: "絵本"
        case .app: "アプリ"
        case .talk: "会話"
        case .other: "その他"
        }
    }

    var iconName: String {
        switch self {
        case .screen: "play.rectangle.fill"
        case .audio: "headphones"
        case .book: "book.fill"
        case .app: "ipad.and.iphone"
        case .talk: "bubble.left.and.bubble.right.fill"
        case .other: "star.fill"
        }
    }

    var isScreenTime: Bool {
        switch self {
        case .screen, .app: true
        case .audio, .book, .talk, .other: false
        }
    }
}
