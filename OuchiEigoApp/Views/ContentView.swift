import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [ChildProfile]
    @State private var selectedTab = 0
    @State private var logService = InputLogService()
    @State private var milestoneVM = MilestoneViewModel()

    var body: some View {
        Group {
            if profiles.isEmpty {
                OnboardingView()
            } else {
                mainTabView
            }
        }
        .environment(\.inputLogService, logService)
        .overlay {
            if milestoneVM.showMilestoneToast, let milestone = milestoneVM.newMilestone {
                MilestoneToast(milestone: milestone) {
                    milestoneVM.showMilestoneToast = false
                    milestoneVM.newMilestone = nil
                }
            }
        }
        .alert("保存できませんでした", isPresented: .init(
            get: { milestoneVM.awardError != nil },
            set: { if !$0 { milestoneVM.awardError = nil } }
        )) {
            Button("OK", role: .cancel) { milestoneVM.awardError = nil }
        }
        .onAppear {
            if !profiles.isEmpty {
                milestoneVM.checkMilestones(context: modelContext, logService: logService)
            }
        }
    }

    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("ホーム", systemImage: "house.fill")
                }
                .tag(0)

            LogListView()
                .tabItem {
                    Label("きろく", systemImage: "list.bullet.clipboard.fill")
                }
                .tag(1)

            ReportView()
                .tabItem {
                    Label("レポート", systemImage: "chart.bar.fill")
                }
                .tag(2)

            SettingsView()
                .tabItem {
                    Label("せってい", systemImage: "gearshape.fill")
                }
                .tag(3)
        }
        .tint(AppTheme.accent)
        .toolbarBackground(AppTheme.surface, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .onChange(of: selectedTab) { _, _ in
            milestoneVM.checkMilestones(context: modelContext, logService: logService)
        }
    }
}
