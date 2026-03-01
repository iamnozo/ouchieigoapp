import SwiftUI
import UIKit

enum AppTheme {
    // Main palette - warm, pop, but easy on the eyes（ライト/ダーク共通）
    static let primary = Color(hex: 0xFF7E5F)
    static let primaryLight = Color(hex: 0xFFB088)
    static let secondary = Color(hex: 0xFFBE76)
    static let accent = Color(hex: 0x38B2AC)
    static let accentLight = Color(hex: 0x81E6D9)

    // アダプティブ：ライト/ダークでシステムに追従
    static let background = Color(uiColor: .systemBackground)
    static let surface = Color(uiColor: .secondarySystemBackground)
    static let surfaceElevated = Color(uiColor: .tertiarySystemBackground)

    static let textPrimary = Color(uiColor: .label)
    static let textSecondary = Color(uiColor: .secondaryLabel)
    static let textOnPrimary = Color.white

    // Category colors - distinct & vibrant
    static let categoryScreen = Color(hex: 0xFF6B6B)
    static let categoryAudio = Color(hex: 0x38B2AC)
    static let categoryBook = Color(hex: 0xFFBE76)
    static let categoryApp = Color(hex: 0x667EEA)
    static let categoryTalk = Color(hex: 0x4ECDC4)
    static let categoryOther = Color(hex: 0xA78BFA)

    static func color(for category: InputCategory) -> Color {
        switch category {
        case .screen: categoryScreen
        case .audio: categoryAudio
        case .book: categoryBook
        case .app: categoryApp
        case .talk: categoryTalk
        case .other: categoryOther
        }
    }

    // Gradients
    static let primaryGradient = LinearGradient(
        colors: [primary, Color(hex: 0xFEB47B)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let accentGradient = LinearGradient(
        colors: [accent, Color(hex: 0x4FD1C5)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// 情報ブロック用。背景と同系統でアダプティブ。
    static let warmGradient = LinearGradient(
        colors: [Color(uiColor: .tertiarySystemBackground), Color(uiColor: .systemBackground)],
        startPoint: .top,
        endPoint: .bottom
    )

    static let heroGradient = LinearGradient(
        colors: [primary, Color(hex: 0xFEB47B), secondary],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // Dimensions
    static let cardCornerRadius: CGFloat = 20
    static let smallCornerRadius: CGFloat = 12
    static let buttonCornerRadius: CGFloat = 16
    static let cardPadding: CGFloat = 18
    static let cardShadowRadius: CGFloat = 8
}

extension Color {
    init(hex: UInt, opacity: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: opacity
        )
    }
}

struct CardStyle: ViewModifier {
    var elevated: Bool = false

    func body(content: Content) -> some View {
        content
            .padding(AppTheme.cardPadding)
            .background(elevated ? AppTheme.surfaceElevated : AppTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
            .shadow(
                color: .black.opacity(elevated ? 0.08 : 0.04),
                radius: elevated ? 12 : AppTheme.cardShadowRadius,
                x: 0,
                y: elevated ? 6 : 3
            )
    }
}

struct GlassCardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(AppTheme.cardPadding)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
    }
}

/// 情報表示用：影を抑え、枠線で区切る。記録ブロックと見た目を分ける。
struct InfoSectionStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(AppTheme.cardPadding)
            .background(AppTheme.surface.opacity(0.9))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius, style: .continuous)
                    .stroke(AppTheme.textSecondary.opacity(0.12), lineWidth: 1)
            )
    }
}

extension View {
    func cardStyle(elevated: Bool = false) -> some View {
        modifier(CardStyle(elevated: elevated))
    }

    func glassCard() -> some View {
        modifier(GlassCardStyle())
    }

    func infoSectionStyle() -> some View {
        modifier(InfoSectionStyle())
    }
}
