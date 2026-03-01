import SwiftUI

struct OnboardingFeaturePage: View {
    var body: some View {
        VStack(spacing: 36) {
            Spacer()

            Text("できること")
                .font(.system(size: 24, weight: .heavy, design: .rounded))
                .foregroundStyle(AppTheme.textPrimary)

            VStack(alignment: .leading, spacing: 22) {
                featureRow(
                    icon: "gauge.open.with.lines.needle.33percent",
                    color: AppTheme.primary,
                    title: "積み重ねの可視化",
                    description: "英語に触れた時間を楽しく確認"
                )
                featureRow(
                    icon: "hand.tap.fill",
                    color: AppTheme.accent,
                    title: "かんたん記録",
                    description: "数タップで毎日の英語インプットを記録"
                )
                featureRow(
                    icon: "timer",
                    color: AppTheme.categoryAudio,
                    title: "かけ流しタイマー",
                    description: "バックグラウンドで自動計測"
                )
                featureRow(
                    icon: "chart.bar.fill",
                    color: AppTheme.secondary,
                    title: "バランス分析",
                    description: "スクリーン/非スクリーンの割合を自動集計"
                )
            }
            .padding(.horizontal, 28)

            Spacer()
        }
        .padding()
    }

    private func featureRow(icon: String, color: Color, title: String, description: String) -> some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(color.opacity(0.12))
                    .frame(width: 50, height: 50)
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(color)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)
                Text(description)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
    }
}
