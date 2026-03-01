import SwiftUI
import SwiftData

struct ReportView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.inputLogService) private var logService
    @State private var viewModel = ReportViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    weeklySummary
                    balanceChart
                    calendarHeatmap
                    streakCard
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("レポート")
            .toolbarBackground(AppTheme.background, for: .navigationBar)
            .onAppear {
                viewModel.refresh(context: modelContext, logService: logService)
            }
        }
    }

    private var weeklySummary: some View {
        VStack(spacing: 16) {
            HStack {
                HStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(AppTheme.accent.opacity(0.12))
                            .frame(width: 32, height: 32)
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppTheme.accent)
                    }
                    Text("今週のまとめ")
                        .font(.subheadline.bold())
                        .foregroundStyle(AppTheme.textPrimary)
                }
                Spacer()
            }

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(AppDateFormatter.hoursDisplayText(viewModel.weeklyMinutes))
                    .font(.largeTitle.weight(.heavy))
                    .foregroundStyle(AppTheme.primary)
                Text("のインプット")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.textSecondary)
            }

            if viewModel.streakDays > 0 {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .font(.body)
                        .foregroundStyle(.orange)
                    Text("\(viewModel.streakDays)日連続記録中！")
                        .font(.subheadline.bold())
                        .foregroundStyle(AppTheme.textPrimary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    LinearGradient(
                        colors: [Color.orange.opacity(0.1), Color.red.opacity(0.05)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(Capsule())
            }
        }
        .cardStyle(elevated: true)
    }

    private var balanceChart: some View {
        BalanceChartView(categoryMinutes: viewModel.weeklyByCategory)
    }

    private var calendarHeatmap: some View {
        CalendarHeatmapView(
            heatmap: viewModel.monthlyHeatmap,
            currentMonth: viewModel.currentMonth,
            onPreviousMonth: {
                viewModel.previousMonth()
                viewModel.refresh(context: modelContext, logService: logService)
            },
            onNextMonth: viewModel.canGoNext ? {
                viewModel.nextMonth()
                viewModel.refresh(context: modelContext, logService: logService)
            } : nil
        )
    }

    private var streakCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(AppTheme.secondary.opacity(0.12))
                        .frame(width: 32, height: 32)
                    Image(systemName: "heart.text.clipboard.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.secondary)
                }
                Text("ひとことメッセージ")
                    .font(.subheadline.bold())
                    .foregroundStyle(AppTheme.textPrimary)
            }

            Text(encouragementMessage)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.textPrimary)
                .lineSpacing(5)
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.warmGradient)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius, style: .continuous))
        }
        .cardStyle()
    }

    private var encouragementMessage: String {
        let totalHours = Double(viewModel.totalMinutes) / 60.0
        if totalHours == 0 {
            return "さあ、記録を始めましょう！毎日の積み重ねが大きな力になります。"
        } else if totalHours < 50 {
            return "素晴らしいスタートです！毎日少しずつの積み重ねが大切。お子さんの耳は確実に英語を吸収しています。"
        } else if totalHours < 200 {
            return "着実に積み重ねていますね！この調子で続ければ、ある日突然お子さんから英語が飛び出すかもしれません。"
        } else if totalHours < 500 {
            return "すごい！\(Int(totalHours))時間の積み重ね。お子さんの中で英語の土台がしっかりと育っています。"
        } else if totalHours < 1000 {
            return "\(Int(totalHours))時間も積み重ねました！お子さんにとって英語が「当たり前」になりつつある頃ですね。"
        } else if totalHours < 3000 {
            return "圧巻の\(Int(totalHours))時間！お子さんの英語力は確実に花開いています。ここまで続けたあなたも本当にすごい！"
        } else {
            return "\(Int(totalHours))時間という素晴らしい記録！英語がお子さんの一部になっていますね。これからも一緒に歩みを刻みましょう。"
        }
    }
}
