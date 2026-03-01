import SwiftUI

struct MilestoneToast: View {
    let milestone: Milestone
    let onDismiss: () -> Void

    @State private var appear = false

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            VStack(spacing: 24) {
                ZStack {
                    Circle()
                        .fill(AppTheme.heroGradient)
                        .frame(width: 88, height: 88)
                        .shadow(color: AppTheme.primary.opacity(0.3), radius: 12, x: 0, y: 6)
                        .scaleEffect(appear ? 1.0 : 0.3)

                    Image(systemName: milestone.iconName)
                        .font(.system(size: 38, weight: .semibold))
                        .foregroundStyle(.white)
                        .scaleEffect(appear ? 1.0 : 0)
                        .rotationEffect(.degrees(appear ? 0 : -30))
                }

                VStack(spacing: 8) {
                    Text(milestone.title)
                        .font(.system(size: 22, weight: .heavy, design: .rounded))
                        .foregroundStyle(AppTheme.textPrimary)

                    Text(milestone.detail)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(AppTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                }

                Button {
                    withAnimation(.spring(duration: 0.3)) {
                        appear = false
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        onDismiss()
                    }
                } label: {
                    Text("やったー！")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(AppTheme.primaryGradient)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius, style: .continuous))
                        .shadow(color: AppTheme.primary.opacity(0.3), radius: 6, x: 0, y: 3)
                }
            }
            .padding(32)
            .background(AppTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .shadow(color: .black.opacity(0.12), radius: 24, x: 0, y: 12)
            .padding(.horizontal, 28)
            .scaleEffect(appear ? 1.0 : 0.85)
            .opacity(appear ? 1.0 : 0)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black.opacity(appear ? 0.35 : 0))
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.spring(duration: 0.7, bounce: 0.35)) {
                appear = true
            }
        }
    }
}
