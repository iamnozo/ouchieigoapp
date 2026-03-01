import SwiftUI

struct QuickLogView: View {
    let materials: [Material]
    let onQuickLog: (Material, Int) -> Void
    let onAddLog: () -> Void

    @State private var selectedMaterial: Material?

    private let quickDurations = [5, 10, 15, 20, 30, 45, 60]

    var body: some View {
        if materials.isEmpty {
            emptyState
        } else {
            materialGrid
        }
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(AppTheme.secondary.opacity(0.1))
                    .frame(width: 56, height: 56)
                Image(systemName: "star.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(AppTheme.secondary)
            }
            Text("お気に入り教材を登録すると\nここからワンタップで記録できます")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
            Button {
                onAddLog()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "plus.circle.fill")
                    Text("教材を追加する")
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppTheme.accent)
            }
        }
        .padding(.vertical, 12)
    }

    private var materialGrid: some View {
        VStack(spacing: 14) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 10)], spacing: 10) {
                ForEach(materials) { material in
                    materialButton(material)
                }
                addButton
            }

            if let material = selectedMaterial {
                durationSelector(for: material)
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity),
                        removal: .opacity
                    ))
            }
        }
        .animation(.spring(duration: 0.35, bounce: 0.2), value: selectedMaterial?.id)
    }

    private func materialButton(_ material: Material) -> some View {
        let isSelected = selectedMaterial?.id == material.id
        return Button {
            withAnimation {
                selectedMaterial = isSelected ? nil : material
            }
        } label: {
            VStack(spacing: 8) {
                CategoryIcon(category: material.category, size: 44)
                    .scaleEffect(isSelected ? 1.1 : 1.0)
                Text(material.name)
                    .font(.system(size: 10, weight: .medium))
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(AppTheme.textPrimary)
            }
            .frame(width: 72)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius, style: .continuous)
                    .fill(isSelected ? AppTheme.color(for: material.category).opacity(0.1) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius, style: .continuous)
                    .stroke(isSelected ? AppTheme.color(for: material.category).opacity(0.4) : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }

    private var addButton: some View {
        Button(action: onAddLog) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .strokeBorder(
                            AppTheme.textSecondary.opacity(0.2),
                            style: StrokeStyle(lineWidth: 1.5, dash: [5])
                        )
                        .frame(width: 44, height: 44)
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(AppTheme.textSecondary.opacity(0.5))
                }
                Text("追加")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(AppTheme.textSecondary)
            }
            .frame(width: 72)
            .padding(.vertical, 10)
        }
    }

    private func durationSelector(for material: Material) -> some View {
        VStack(spacing: 10) {
            HStack(spacing: 4) {
                Image(systemName: "clock")
                    .font(.system(size: 11))
                Text("\(material.name)")
                    .fontWeight(.semibold)
                    + Text(" の時間")
            }
            .font(.system(size: 12, design: .rounded))
            .foregroundStyle(AppTheme.textSecondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(quickDurations, id: \.self) { mins in
                        Button {
                            onQuickLog(material, mins)
                            withAnimation { selectedMaterial = nil }
                        } label: {
                            Text(AppDateFormatter.minutesToDisplayText(mins))
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(AppTheme.accent.opacity(0.1))
                                .foregroundStyle(AppTheme.accent)
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule().stroke(AppTheme.accent.opacity(0.2), lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(12)
        .background(AppTheme.background)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius, style: .continuous))
    }
}
