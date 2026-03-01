import SwiftUI

struct OnboardingWelcomePage: View {
    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            ZStack {
                Circle()
                    .fill(AppTheme.accent.opacity(0.08))
                    .frame(width: 140, height: 140)
                Circle()
                    .fill(AppTheme.accent.opacity(0.15))
                    .frame(width: 100, height: 100)
                Image(systemName: "leaf.fill")
                    .font(.system(size: 52))
                    .foregroundStyle(AppTheme.accent)
            }

            VStack(spacing: 8) {
                Text("Ouchi Eigo Log")
                    .font(.system(size: 32, weight: .heavy, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)
                Text("おうちえいご ログ")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(AppTheme.textSecondary)
            }

            VStack(spacing: 6) {
                Text("誰かと比べない、")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                Text("我が子だけの真っ直ぐな成長記録")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
            }
            .foregroundStyle(AppTheme.textPrimary)
            .multilineTextAlignment(.center)

            Spacer()
        }
        .padding()
    }
}
