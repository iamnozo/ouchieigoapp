import SwiftUI

struct CategoryIcon: View {
    let category: InputCategory
    var size: CGFloat = 36

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            AppTheme.color(for: category).opacity(0.25),
                            AppTheme.color(for: category).opacity(0.08),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
            Image(systemName: category.iconName)
                .font(.system(size: size * 0.38, weight: .semibold))
                .foregroundStyle(AppTheme.color(for: category))
        }
    }
}

struct CategoryBadge: View {
    let category: InputCategory

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: category.iconName)
                .font(.system(size: 9, weight: .semibold))
            Text(category.displayName)
                .font(.system(size: 10, weight: .semibold))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(AppTheme.color(for: category).opacity(0.12))
        .foregroundStyle(AppTheme.color(for: category))
        .clipShape(Capsule())
    }
}
