import Foundation
import SwiftData

enum MilestoneType: String, Codable {
    case hoursReached
    case firstOutput
    case streak
}

@Model
final class Milestone {
    var id: UUID
    var type: MilestoneType
    var achievedAt: Date
    var title: String
    var detail: String
    var iconName: String

    init(type: MilestoneType, title: String, detail: String, iconName: String) {
        self.id = UUID()
        self.type = type
        self.achievedAt = Date()
        self.title = title
        self.detail = detail
        self.iconName = iconName
    }

    static let hourMilestones: [(hours: Int, title: String, icon: String)] = [
        (10, "はじめの一歩", "shoeprints.fill"),
        (50, "がんばり屋さん", "hands.clap.fill"),
        (100, "100時間達成!", "star.fill"),
        (250, "英語マスターへの道", "road.lanes"),
        (500, "500時間の大台!", "flag.fill"),
        (1000, "1000時間の奇跡", "sparkles"),
        (1500, "1500時間突破!", "trophy"),
        (2000, "2000時間達成!", "crown.fill"),
        (2500, "まだまだ伸びる!", "flame.fill"),
        (3000, "3000時間の壁を越えた!", "mountain.2.fill"),
        (4000, "英語が当たり前に", "globe.americas.fill"),
        (5000, "5000時間のレジェンド!", "medal.fill"),
    ]

    static let streakMilestones: [(days: Int, title: String, icon: String)] = [
        (7, "1週間連続!", "flame.fill"),
        (30, "1ヶ月連続!", "flame.circle.fill"),
        (100, "100日連続!", "bolt.fill"),
    ]
}
