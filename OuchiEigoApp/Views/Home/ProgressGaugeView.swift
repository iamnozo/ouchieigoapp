import SwiftUI

struct ProgressGaugeView: View {
    let totalHours: Double
    let goalHours: Int
    let progress: Double
    var appRecordedHours: Double = 0
    var hasStartingHours: Bool = false

    @State private var animatedProgress: Double = 0

    private var milestone: String {
        let h = Int(totalHours)
        if h < 10 { return "はじめの一歩" }
        if h < 50 { return "コツコツ積み上げ中" }
        if h < 100 { return "いい調子！" }
        if h < 300 { return "ぐんぐん積み重ね中" }
        if h < 500 { return "すごい記録！" }
        if h < 1000 { return "英語が日常に" }
        if h < 2000 { return "大きな積み重ね！" }
        if h < 3000 { return "英語の達人への道" }
        if h < 5000 { return "圧巻の記録！" }
        return "レジェンド！"
    }

    private var remainingText: String? {
        let remaining = Double(goalHours) - totalHours
        guard remaining > 0 else { return nil }
        return "目標まであと \(Int(remaining)) 時間"
    }

    private var gaugeProgress: Double {
        if goalHours > 0 && totalHours <= Double(goalHours) {
            return progress
        }
        let tiers = AppConstants.progressGaugeTiers
        let currentTier = tiers.last(where: { totalHours >= $0 }) ?? 0
        let nextTier = tiers.first(where: { $0 > totalHours }) ?? (currentTier + 1000)
        guard nextTier > currentTier else { return 1.0 }
        return (totalHours - currentTier) / (nextTier - currentTier)
    }

    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .stroke(
                        AppTheme.primary.opacity(0.06),
                        lineWidth: 32
                    )

                Circle()
                    .stroke(
                        AppTheme.primary.opacity(0.1),
                        style: StrokeStyle(lineWidth: 14, lineCap: .round)
                    )

                Circle()
                    .trim(from: 0, to: animatedProgress)
                    .stroke(
                        AngularGradient(
                            colors: [
                                AppTheme.accent,
                                AppTheme.primary,
                                AppTheme.secondary,
                                AppTheme.primary,
                            ],
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 14, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .shadow(color: AppTheme.primary.opacity(0.3), radius: 6, x: 0, y: 2)

                VStack(spacing: 4) {
                    Text(String(format: "%.0f", totalHours))
                        .font(.system(size: 48, weight: .heavy, design: .rounded))
                        .foregroundStyle(AppTheme.textPrimary)

                    Text("時間")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.textSecondary)

                    if let remaining = remainingText {
                        Text(remaining)
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 3)
                            .background(AppTheme.primaryGradient)
                            .clipShape(Capsule())
                    }
                }
            }
            .frame(width: 210, height: 210)
            .frame(maxWidth: .infinity)

            HStack {
                Spacer(minLength: 0)
                Text(milestone)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(AppTheme.primary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(AppTheme.primary.opacity(0.08))
                    .clipShape(Capsule())
                Spacer(minLength: 0)
            }

            if hasStartingHours {
                HStack {
                    Spacer(minLength: 0)
                    HStack(spacing: 4) {
                        Image(systemName: "iphone.gen3")
                            .font(.system(size: 11, weight: .medium))
                        Text("アプリで \(Int(appRecordedHours)) 時間記録")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                    }
                    .foregroundStyle(AppTheme.textSecondary)
                    Spacer(minLength: 0)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .onAppear {
            withAnimation(.spring(duration: 1.2, bounce: 0.15)) {
                animatedProgress = gaugeProgress
            }
        }
        .onChange(of: progress) { _, _ in
            withAnimation(.spring(duration: 0.6)) {
                animatedProgress = gaugeProgress
            }
        }
    }
}
