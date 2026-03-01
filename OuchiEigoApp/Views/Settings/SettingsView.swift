import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [ChildProfile]
    @Query(sort: \Milestone.achievedAt, order: .reverse) private var milestones: [Milestone]

    private var profile: ChildProfile? { profiles.first }

    var body: some View {
        NavigationStack {
            List {
                profileSection
                materialSection
                milestoneSection
                aboutSection
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("せってい")
        }
    }

    private var profileSection: some View {
        Section("お子さまの情報") {
            if let profile {
                NavigationLink {
                    ChildProfileEditView(profile: profile)
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(AppTheme.primary.opacity(0.15))
                                .frame(width: 44, height: 44)
                            Text(String(profile.name.prefix(1)))
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundStyle(AppTheme.primary)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(profile.name)
                                .font(.headline)
                                .foregroundStyle(AppTheme.textPrimary)
                            Text(profile.ageDisplayText)
                                .font(.caption)
                                .foregroundStyle(AppTheme.textSecondary)
                        }
                    }
                }
            }
        }
    }

    private var materialSection: some View {
        Section("マイ教材") {
            NavigationLink {
                MaterialListView()
            } label: {
                Label("教材を管理する", systemImage: "books.vertical.fill")
            }
        }
    }

    private var milestoneSection: some View {
        Section("獲得バッジ") {
            if milestones.isEmpty {
                HStack {
                    Image(systemName: "trophy")
                        .foregroundStyle(AppTheme.textSecondary.opacity(0.4))
                    Text("まだバッジはありません")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                }
            } else {
                ForEach(milestones) { milestone in
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(AppTheme.secondary.opacity(0.2))
                                .frame(width: 36, height: 36)
                            Image(systemName: milestone.iconName)
                                .font(.callout)
                                .foregroundStyle(AppTheme.secondary)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(milestone.title)
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Text(AppDateFormatter.dateOnly.string(from: milestone.achievedAt))
                                .font(.caption2)
                                .foregroundStyle(AppTheme.textSecondary)
                        }
                    }
                }
            }
        }
    }

    private var aboutSection: some View {
        Section("このアプリについて") {
            HStack {
                Text("バージョン")
                Spacer()
                Text("1.0.0")
                    .foregroundStyle(AppTheme.textSecondary)
            }
            HStack {
                Text("アプリ名")
                Spacer()
                Text("Ouchi Eigo Log")
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
    }
}
