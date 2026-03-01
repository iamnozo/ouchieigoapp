import SwiftUI
import Charts

struct BalanceChartView: View {
    let categoryMinutes: [InputCategory: Int]

    private var chartData: [(category: InputCategory, minutes: Int)] {
        InputCategory.allCases
            .map { (category: $0, minutes: categoryMinutes[$0] ?? 0) }
            .filter { $0.minutes > 0 }
    }

    private var totalMinutes: Int {
        categoryMinutes.values.reduce(0, +)
    }

    private var screenMinutes: Int {
        categoryMinutes.reduce(0) { $0 + ($1.key.isScreenTime ? $1.value : 0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(AppTheme.primary.opacity(0.12))
                        .frame(width: 32, height: 32)
                    Image(systemName: "chart.pie.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(AppTheme.primary)
                }
                Text("今週のバランス")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(AppTheme.textPrimary)
            }

            if chartData.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "chart.pie")
                        .font(.title)
                        .foregroundStyle(AppTheme.textSecondary.opacity(0.3))
                    Text("今週はまだ記録がありません")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
            } else {
                HStack(spacing: 20) {
                    ZStack {
                        pieChart
                        VStack(spacing: 2) {
                            Text("\(totalMinutes)")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundStyle(AppTheme.textPrimary)
                            Text("分")
                                .font(.caption2)
                                .foregroundStyle(AppTheme.textSecondary)
                        }
                    }
                    .frame(width: 130, height: 130)

                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(chartData, id: \.category) { item in
                            HStack(spacing: 8) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(AppTheme.color(for: item.category))
                                    .frame(width: 12, height: 12)
                                Text(item.category.displayName)
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.textPrimary)
                                Spacer()
                                Text(AppDateFormatter.minutesToDisplayText(item.minutes))
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(AppTheme.textSecondary)
                            }
                        }
                    }
                }

                screenBalanceBar
            }
        }
        .cardStyle(elevated: true)
    }

    private var pieChart: some View {
        Chart(chartData, id: \.category) { item in
            SectorMark(
                angle: .value("Minutes", item.minutes),
                innerRadius: .ratio(0.65),
                angularInset: 2
            )
            .foregroundStyle(AppTheme.color(for: item.category))
            .cornerRadius(6)
        }
    }

    private var screenBalanceBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("スクリーン", systemImage: "display")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
                Spacer()
                if totalMinutes > 0 {
                    Text("\(screenPercent)%")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(screenPercent > 70 ? AppTheme.categoryScreen : AppTheme.accent)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(
                            (screenPercent > 70 ? AppTheme.categoryScreen : AppTheme.accent).opacity(0.1)
                        )
                        .clipShape(Capsule())
                }
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(AppTheme.accent.opacity(0.15))
                    if totalMinutes > 0 {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(
                                LinearGradient(
                                    colors: [AppTheme.categoryScreen, AppTheme.categoryScreen.opacity(0.7)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * CGFloat(screenMinutes) / CGFloat(totalMinutes))
                    }
                }
            }
            .frame(height: 10)
        }
        .padding(.top, 4)
    }

    private var screenPercent: Int {
        guard totalMinutes > 0 else { return 0 }
        return Int(Double(screenMinutes) / Double(totalMinutes) * 100)
    }
}
