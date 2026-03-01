import SwiftUI

struct OutputLogRowView: View {
    let log: OutputLog

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(log.isFirstWord ? AppTheme.secondary.opacity(0.2) : AppTheme.accent.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: log.isFirstWord ? "star.fill" : "text.bubble.fill")
                    .foregroundStyle(log.isFirstWord ? AppTheme.secondary : AppTheme.accent)
            }

            VStack(alignment: .leading, spacing: 4) {
                if log.isFirstWord {
                    Text("🎉 はじめてのことば")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(AppTheme.secondary)
                }
                Text(log.content)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textPrimary)
            }

            Spacer()

            Text(timeString)
                .font(.caption2)
                .foregroundStyle(AppTheme.textSecondary)
        }
        .padding(.vertical, 4)
    }

    private var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: log.date)
    }
}
