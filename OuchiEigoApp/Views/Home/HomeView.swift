import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.inputLogService) private var logService
    @Query private var profiles: [ChildProfile]
    @State private var viewModel = HomeViewModel()
    @State private var showAddLog = false
    @State private var showTimer = false

    private var profile: ChildProfile? { profiles.first }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    greetingSection
                    progressGaugeSection
                        .infoSectionStyle()
                    periodSummaryCards
                    todaySummarySection
                    recordSection
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("ホーム")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(AppTheme.background, for: .navigationBar)
            .onAppear { viewModel.refresh(context: modelContext, logService: logService) }
            .sheet(isPresented: $showAddLog) {
                AddLogSheet()
                    .onDisappear { viewModel.refresh(context: modelContext, logService: logService) }
            }
            .sheet(isPresented: $showTimer) {
                TimerView()
                    .onDisappear { viewModel.refresh(context: modelContext, logService: logService) }
            }
            .alert("保存できませんでした", isPresented: .init(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { viewModel.errorMessage = nil }
            }
        }
    }

    private var greetingSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(greetingText)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.textSecondary)
                if let profile {
                    Text("\(profile.name)の英語きろく")
                        .font(.title2.bold())
                        .foregroundStyle(AppTheme.textPrimary)
                }
            }
            Spacer()
            ZStack {
                Circle()
                    .fill(AppTheme.accent.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: "leaf.fill")
                    .font(.title2)
                    .foregroundStyle(AppTheme.accent)
            }
        }
        .padding(.top, 4)
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "おはようございます"
        case 12..<17: return "こんにちは"
        default: return "おつかれさまです"
        }
    }

    private var progressGaugeSection: some View {
        ProgressGaugeView(
            totalHours: viewModel.totalHours,
            goalHours: viewModel.goalHours,
            progress: viewModel.progressFraction,
            appRecordedHours: Double(viewModel.appRecordedMinutes) / 60.0,
            hasStartingHours: viewModel.startingHours > 0
        )
    }

    private var periodSummaryCards: some View {
        HStack(spacing: 12) {
            periodCard(
                icon: "sun.max.fill",
                minutes: viewModel.todayMinutes,
                label: "今日"
            )
            periodCard(
                icon: "calendar",
                minutes: viewModel.weeklyMinutes,
                label: "今週"
            )
            periodCard(
                icon: "moon.fill",
                minutes: viewModel.monthlyMinutes,
                label: "今月"
            )
        }
    }

    private func periodCard(icon: String, minutes: Int, label: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.accent)
            Text(AppDateFormatter.minutesToDisplayText(minutes))
                .font(.body.weight(.heavy))
                .foregroundStyle(AppTheme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .padding(.horizontal, 12)
        .background(AppTheme.surface.opacity(0.9))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius, style: .continuous)
                .stroke(AppTheme.textSecondary.opacity(0.12), lineWidth: 1)
        )
    }

    private var todaySummarySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "calendar")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.accent)
                    Text("今日のインプット")
                        .font(.subheadline.bold())
                        .foregroundStyle(AppTheme.textPrimary)
                }
                Spacer()
                Text(AppDateFormatter.minutesToDisplayText(viewModel.todayMinutes))
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(AppTheme.primary)
            }

            if !viewModel.todayByCategory.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(InputCategory.allCases) { cat in
                            if let mins = viewModel.todayByCategory[cat], mins > 0 {
                                HStack(spacing: 6) {
                                    CategoryIcon(category: cat, size: 28)
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(cat.displayName)
                                            .font(.caption2.weight(.medium))
                                            .foregroundStyle(AppTheme.textSecondary)
                                        Text(AppDateFormatter.minutesToDisplayText(mins))
                                            .font(.caption.weight(.bold))
                                            .foregroundStyle(AppTheme.color(for: cat))
                                    }
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .background(AppTheme.color(for: cat).opacity(0.06))
                                .clipShape(RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius, style: .continuous))
                            }
                        }
                    }
                }
            } else {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles")
                        .foregroundStyle(AppTheme.secondary)
                    Text("さっそく記録を始めましょう！")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppTheme.textSecondary)
                }
                .padding(.vertical, 4)
            }
        }
        .infoSectionStyle()
    }

    private var recordSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("記録する")
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.accent)

            timerButton

            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 6) {
                    Image(systemName: "bolt.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.accent)
                    Text("クイック記録")
                        .font(.subheadline.bold())
                        .foregroundStyle(AppTheme.textPrimary)
                }

                QuickLogView(
                    materials: viewModel.favoriteMaterials,
                    onQuickLog: { material, minutes in
                        viewModel.addQuickLog(material: material, minutes: minutes, context: modelContext, logService: logService)
                    },
                    onAddLog: { showAddLog = true }
                )
            }
        }
        .padding(AppTheme.cardPadding)
        .frame(maxWidth: .infinity)
        .background(AppTheme.accent.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous)
                .stroke(AppTheme.accent.opacity(0.2), lineWidth: 1)
        )
    }

    private var timerButton: some View {
        Button {
            showTimer = true
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.2))
                        .frame(width: 44, height: 44)
                    Image(systemName: "timer")
                        .font(.title3.weight(.semibold))
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text("かけ流しタイマー")
                        .font(.headline)
                    Text("タップして計測スタート")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.75))
                }
                Spacer()
                Image(systemName: "chevron.right.circle.fill")
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.6))
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .foregroundStyle(.white)
            .background(AppTheme.accentGradient)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius, style: .continuous))
            .shadow(color: AppTheme.accent.opacity(0.3), radius: 8, x: 0, y: 4)
        }
    }

}
