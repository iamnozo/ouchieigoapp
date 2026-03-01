import SwiftUI

struct InputLogRowView: View {
    let log: InputLog

    var body: some View {
        HStack(spacing: 12) {
            CategoryIcon(category: log.category, size: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(log.resolvedName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(AppTheme.textPrimary)

                HStack(spacing: 8) {
                    CategoryBadge(category: log.category)

                    if let note = log.note, !note.isEmpty {
                        Text(note)
                            .font(.caption)
                            .foregroundStyle(AppTheme.textSecondary)
                            .lineLimit(1)
                    }
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(AppDateFormatter.minutesToDisplayText(log.durationMinutes))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(AppTheme.primary)

                Text(timeString)
                    .font(.caption2)
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
        .padding(.vertical, 4)
    }

    private var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: log.date)
    }
}
