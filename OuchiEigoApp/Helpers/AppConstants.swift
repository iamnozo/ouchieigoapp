import Foundation

/// アプリ全体で共有する定数（目標時間・ゲージ・デフォルト教材など）
enum AppConstants {

    // MARK: - 目標時間

    /// 目標時間のデフォルト値（おうち英語の目安）
    static let goalHoursDefault = 2000

    /// 目標時間の最小値（Stepper 等）
    static let goalHoursMin = 500

    /// 目標時間の最大値（Stepper 等）
    static let goalHoursMax = 10000

    /// 目標時間のステップ（増減幅）
    static let goalHoursStep = 500

    /// オンボーディング等の目標時間プリセット
    static let goalHoursPresets = [0, 100, 300, 500, 1000, 1500, 2000, 3000, 5000]

    // MARK: - ProgressGaugeView

    /// ゲージ進捗計算用のティア（時間）
    static let progressGaugeTiers: [Double] = [100, 500, 1000, 2000, 3000, 5000, 10000]

    // MARK: - デフォルト教材

    /// 初回作成時のデフォルト教材定義（名前・カテゴリ・アイコン）
    struct DefaultMaterialDef {
        let name: String
        let category: InputCategory
        let iconName: String
    }

    static let defaultMaterialDefs: [DefaultMaterialDef] = [
        DefaultMaterialDef(name: "Peppa Pig", category: .screen, iconName: "play.rectangle.fill"),
        DefaultMaterialDef(name: "Super Simple Songs", category: .audio, iconName: "music.note"),
        DefaultMaterialDef(name: "英語絵本", category: .book, iconName: "book.fill"),
        DefaultMaterialDef(name: "トド英語", category: .app, iconName: "ipad.and.iphone"),
    ]
}
