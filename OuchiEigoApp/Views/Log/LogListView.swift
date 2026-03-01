import SwiftUI
import SwiftData

struct LogListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \InputLog.date, order: .reverse) private var inputLogs: [InputLog]
    @Query(sort: \OutputLog.date, order: .reverse) private var outputLogs: [OutputLog]
    @State private var viewModel = LogViewModel()
    @State private var showAddLog = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                tabSelector
                filterBar
                logContent
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("きろく")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showAddLog = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(AppTheme.accent)
                    }
                }
            }
            .sheet(isPresented: $showAddLog) {
                AddLogSheet()
            }
            .alert("保存できませんでした", isPresented: .init(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { errorMessage = nil }
            }
        }
    }

    private var tabSelector: some View {
        Picker("記録タイプ", selection: $viewModel.selectedTab) {
            ForEach(LogViewModel.Tab.allCases, id: \.self) { tab in
                Text(tab.rawValue).tag(tab)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    private var filterBar: some View {
        Group {
            if viewModel.selectedTab == .input {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        filterChip(title: "すべて", isSelected: viewModel.selectedCategory == nil) {
                            viewModel.selectedCategory = nil
                        }
                        ForEach(InputCategory.allCases) { cat in
                            filterChip(
                                title: cat.displayName,
                                icon: cat.iconName,
                                isSelected: viewModel.selectedCategory == cat
                            ) {
                                viewModel.selectedCategory = cat
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 8)
            }
        }
    }

    private func filterChip(title: String, icon: String? = nil, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if let icon {
                    Image(systemName: icon)
                        .font(.caption2)
                }
                Text(title)
                    .font(.subheadline)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isSelected ? AppTheme.accent : AppTheme.surface)
            .foregroundStyle(isSelected ? .white : AppTheme.textSecondary)
            .clipShape(Capsule())
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        }
    }

    private var logContent: some View {
        Group {
            if viewModel.selectedTab == .input {
                inputLogList
            } else {
                outputLogList
            }
        }
    }

    private var inputLogList: some View {
        Group {
            let grouped = viewModel.groupedByDate(inputLogs)
            if grouped.isEmpty {
                emptyState(message: "まだインプットの記録がありません", icon: "book.closed")
            } else {
                List {
                    ForEach(grouped, id: \.date) { group in
                        Section(group.date) {
                            ForEach(group.logs) { log in
                                InputLogRowView(log: log)
                            }
                            .onDelete { offsets in
                                if !modelContext.deleteAndSave(group.logs, at: offsets) {
                                    errorMessage = "保存できませんでした"
                                }
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
        }
    }

    private var outputLogList: some View {
        Group {
            let grouped = viewModel.groupedOutputsByDate(outputLogs)
            if grouped.isEmpty {
                emptyState(message: "まだアウトプットの記録がありません", icon: "text.bubble")
            } else {
                List {
                    ForEach(grouped, id: \.date) { group in
                        Section(group.date) {
                            ForEach(group.logs) { log in
                                OutputLogRowView(log: log)
                            }
                            .onDelete { offsets in
                                if !modelContext.deleteAndSave(group.logs, at: offsets) {
                                    errorMessage = "保存できませんでした"
                                }
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
        }
    }

    private func emptyState(message: String, icon: String) -> some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: icon)
                .font(.largeTitle)
                .foregroundStyle(AppTheme.textSecondary.opacity(0.4))
            Text(message)
                .font(.subheadline)
                .foregroundStyle(AppTheme.textSecondary)
            Button("記録を追加する") {
                showAddLog = true
            }
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundStyle(AppTheme.accent)
            Spacer()
        }
    }

}
