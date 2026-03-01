import SwiftUI

struct TimerView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = TimerViewModel()
    @State private var showDiscardConfirm = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Spacer()

                timerDisplay
                    .padding(.bottom, 28)

                categoryPicker
                    .padding(.bottom, 16)

                materialInput
                    .padding(.bottom, 28)

                Spacer()

                bottomButtons
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, 24)
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("かけ流しタイマー")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") {
                        if viewModel.elapsedSeconds > 0 {
                            showDiscardConfirm = true
                        } else {
                            dismiss()
                        }
                    }
                    .foregroundStyle(AppTheme.textSecondary)
                }
            }
            .alert("記録を保存せずに閉じますか？", isPresented: $showDiscardConfirm) {
                Button("保存せずに閉じる", role: .destructive) {
                    viewModel.reset()
                    dismiss()
                }
                Button("キャンセル", role: .cancel) { }
            } message: {
                Text("\(AppDateFormatter.minutesToDisplayText(viewModel.elapsedMinutes))の記録が破棄されます")
            }
            .alert("保存できませんでした", isPresented: .init(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { viewModel.errorMessage = nil }
            }
        }
    }

    private var timerDisplay: some View {
        ZStack {
            Circle()
                .stroke(AppTheme.accent.opacity(viewModel.isRunning ? 0.15 : 0.06), lineWidth: 6)
                .frame(width: 240, height: 240)
                .scaleEffect(viewModel.isRunning ? 1.05 : 1.0)
                .animation(
                    viewModel.isRunning
                        ? .easeInOut(duration: 1.2).repeatForever(autoreverses: true)
                        : .default,
                    value: viewModel.isRunning
                )

            Circle()
                .fill(AppTheme.surface)
                .frame(width: 220, height: 220)
                .shadow(color: .black.opacity(0.05), radius: 12, x: 0, y: 4)

            VStack(spacing: 8) {
                if viewModel.isRunning {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(AppTheme.categoryScreen)
                            .frame(width: 8, height: 8)
                        Text("計測中")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.categoryScreen)
                    }
                    .transition(.opacity)
                }

                Text(viewModel.displayTime)
                    .font(.system(size: 48, weight: .bold, design: .monospaced))
                    .foregroundStyle(AppTheme.textPrimary)
                    .contentTransition(.numericText())

                if viewModel.elapsedMinutes > 0 {
                    Text(AppDateFormatter.minutesToDisplayText(viewModel.elapsedMinutes))
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
            .animation(.easeInOut(duration: 0.3), value: viewModel.isRunning)
        }
    }

    private var categoryPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("カテゴリ")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(AppTheme.textSecondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(InputCategory.allCases) { cat in
                        let isSelected = viewModel.selectedCategory == cat
                        Button {
                            viewModel.selectedCategory = cat
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: cat.iconName)
                                    .font(.system(size: 12, weight: .semibold))
                                Text(cat.displayName)
                                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(
                                isSelected
                                    ? AppTheme.color(for: cat).opacity(0.15)
                                    : AppTheme.surface
                            )
                            .foregroundStyle(
                                isSelected
                                    ? AppTheme.color(for: cat)
                                    : AppTheme.textSecondary
                            )
                            .clipShape(Capsule())
                            .overlay(
                                Capsule()
                                    .stroke(
                                        isSelected ? AppTheme.color(for: cat).opacity(0.4) : AppTheme.textSecondary.opacity(0.1),
                                        lineWidth: 1.5
                                    )
                            )
                        }
                    }
                }
            }
        }
    }

    private var materialInput: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("教材名（任意）")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(AppTheme.textSecondary)
            TextField("例: Peppa Pig", text: $viewModel.materialName)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .padding(14)
                .background(AppTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius, style: .continuous)
                        .stroke(AppTheme.textSecondary.opacity(0.1), lineWidth: 1)
                )
        }
    }

    private var bottomButtons: some View {
        VStack(spacing: 12) {
            // Save button - always visible when there's elapsed time
            if viewModel.elapsedSeconds > 0 {
                Button {
                    viewModel.saveLog(context: modelContext)
                    if viewModel.errorMessage == nil {
                        dismiss()
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 18))
                        if viewModel.elapsedMinutes > 0 {
                            Text("記録を保存する")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                            Text("(\(AppDateFormatter.minutesToDisplayText(viewModel.elapsedMinutes)))")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(.white.opacity(0.8))
                        } else {
                            Text("記録を保存する")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                            Text("(1分未満)")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(.white.opacity(0.5))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(viewModel.elapsedMinutes > 0 ? AppTheme.primaryGradient : LinearGradient(colors: [AppTheme.textSecondary.opacity(0.3)], startPoint: .leading, endPoint: .trailing))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius, style: .continuous))
                    .shadow(color: viewModel.elapsedMinutes > 0 ? AppTheme.primary.opacity(0.3) : .clear, radius: 6, x: 0, y: 3)
                }
                .disabled(viewModel.elapsedMinutes < 1)
            }

            // Start / Pause + Reset
            HStack(spacing: 12) {
                if viewModel.isRunning {
                    Button {
                        viewModel.pause()
                    } label: {
                        Label("一時停止", systemImage: "pause.fill")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(AppTheme.secondary)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius, style: .continuous))
                    }
                } else {
                    Button {
                        viewModel.start()
                    } label: {
                        Label(
                            viewModel.elapsedSeconds > 0 ? "再開" : "スタート",
                            systemImage: "play.fill"
                        )
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(AppTheme.accentGradient)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius, style: .continuous))
                        .shadow(color: AppTheme.accent.opacity(0.3), radius: 6, x: 0, y: 3)
                    }
                }

                if viewModel.elapsedSeconds > 0 && !viewModel.isRunning {
                    Button {
                        viewModel.reset()
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 18, weight: .semibold))
                            .frame(width: 56, height: 56)
                            .background(AppTheme.textSecondary.opacity(0.1))
                            .foregroundStyle(AppTheme.textSecondary)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius, style: .continuous))
                    }
                }
            }
        }
    }
}
