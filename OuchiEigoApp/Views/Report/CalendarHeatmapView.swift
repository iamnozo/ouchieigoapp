import SwiftUI

struct CalendarHeatmapView: View {
    let heatmap: [Date: Int]
    let currentMonth: Date
    let onPreviousMonth: () -> Void
    let onNextMonth: (() -> Void)?

    private let calendar = Calendar.current
    private let weekdays = ["月", "火", "水", "木", "金", "土", "日"]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(AppTheme.accent.opacity(0.12))
                        .frame(width: 32, height: 32)
                    Image(systemName: "calendar")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppTheme.accent)
                }
                Text("きろくカレンダー")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)
            }

            monthNavigator
            weekdayHeader
            daysGrid
            legend
        }
        .cardStyle(elevated: true)
    }

    private var monthNavigator: some View {
        HStack {
            Button(action: onPreviousMonth) {
                Image(systemName: "chevron.left.circle.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(AppTheme.textSecondary.opacity(0.3))
            }
            Spacer()
            Text(AppDateFormatter.monthYear.string(from: currentMonth))
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.textPrimary)
            Spacer()
            if let onNextMonth {
                Button(action: onNextMonth) {
                    Image(systemName: "chevron.right.circle.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(AppTheme.textSecondary.opacity(0.3))
                }
            } else {
                Image(systemName: "chevron.right.circle.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(Color.clear)
            }
        }
    }

    private var weekdayHeader: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 4) {
            ForEach(weekdays, id: \.self) { day in
                Text(day)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(AppTheme.textSecondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var daysGrid: some View {
        let days = daysInMonth()
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
            ForEach(days, id: \.self) { day in
                if let day {
                    dayCell(for: day)
                } else {
                    Color.clear
                        .frame(height: 38)
                }
            }
        }
    }

    private func dayCell(for date: Date) -> some View {
        let dayOfMonth = calendar.component(.day, from: date)
        let minutes = heatmap[date] ?? 0
        let intensity = heatmapIntensity(minutes: minutes)
        let isToday = calendar.isDateInToday(date)
        let isFuture = date > Date()

        return ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(
                    minutes > 0
                        ? AppTheme.accent.opacity(intensity)
                        : (isFuture ? Color.clear : AppTheme.textSecondary.opacity(0.04))
                )
                .frame(height: 38)

            VStack(spacing: 1) {
                Text("\(dayOfMonth)")
                    .font(.system(size: 11, weight: isToday ? .heavy : .medium, design: .rounded))
                    .foregroundStyle(
                        minutes > 0
                            ? (intensity > 0.5 ? .white : AppTheme.textPrimary)
                            : (isFuture ? AppTheme.textSecondary.opacity(0.3) : AppTheme.textSecondary)
                    )
                if minutes > 0 {
                    Text("\(minutes)分")
                        .font(.system(size: 7, weight: .semibold))
                        .foregroundStyle(intensity > 0.5 ? .white.opacity(0.85) : AppTheme.textSecondary)
                }
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(isToday ? AppTheme.primary : Color.clear, lineWidth: 2.5)
        )
    }

    private func heatmapIntensity(minutes: Int) -> Double {
        if minutes == 0 { return 0 }
        if minutes < 15 { return 0.2 }
        if minutes < 30 { return 0.35 }
        if minutes < 60 { return 0.5 }
        if minutes < 120 { return 0.7 }
        return 0.9
    }

    private var legend: some View {
        HStack(spacing: 4) {
            Spacer()
            Text("少")
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(AppTheme.textSecondary)
            ForEach([0.0, 0.2, 0.35, 0.5, 0.7, 0.9], id: \.self) { intensity in
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(intensity > 0 ? AppTheme.accent.opacity(intensity) : AppTheme.textSecondary.opacity(0.05))
                    .frame(width: 14, height: 14)
            }
            Text("多")
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(AppTheme.textSecondary)
        }
    }

    private func daysInMonth() -> [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: currentMonth) else { return [] }
        let firstDay = monthInterval.start

        var weekday = calendar.component(.weekday, from: firstDay)
        weekday = (weekday + 5) % 7

        var days: [Date?] = Array(repeating: nil, count: weekday)

        let daysCount = calendar.range(of: .day, in: .month, for: currentMonth)?.count ?? 30
        for day in 0..<daysCount {
            if let date = calendar.date(byAdding: .day, value: day, to: firstDay) {
                days.append(calendar.startOfDay(for: date))
            }
        }

        return days
    }
}
