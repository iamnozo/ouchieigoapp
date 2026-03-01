import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var currentPage = 0
    @State private var childName = ""
    @State private var birthDate = Calendar.current.date(byAdding: .year, value: -2, to: Date()) ?? Date()
    @State private var goalHours = AppConstants.goalHoursDefault
    @State private var startingHours = 0
    @State private var errorMessage: String?

    private let totalPages = 3

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                OnboardingWelcomePage().tag(0)
                OnboardingFeaturePage().tag(1)
                OnboardingProfilePage(
                    childName: $childName,
                    birthDate: $birthDate,
                    goalHours: $goalHours,
                    startingHours: $startingHours
                ).tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.spring(duration: 0.5), value: currentPage)

            bottomControls
        }
        .background(
            LinearGradient(
                colors: [AppTheme.background, AppTheme.surface],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .alert("保存できませんでした", isPresented: .init(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { errorMessage = nil }
        }
    }

    private var bottomControls: some View {
        VStack(spacing: 18) {
            HStack(spacing: 8) {
                ForEach(0..<totalPages, id: \.self) { page in
                    Capsule()
                        .fill(page == currentPage ? AppTheme.accent : AppTheme.textSecondary.opacity(0.15))
                        .frame(width: page == currentPage ? 24 : 8, height: 8)
                        .animation(.spring(duration: 0.3), value: currentPage)
                }
            }

            if currentPage < totalPages - 1 {
                Button {
                    withAnimation { currentPage += 1 }
                } label: {
                    Text("つぎへ")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(AppTheme.accentGradient)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius, style: .continuous))
                        .shadow(color: AppTheme.accent.opacity(0.3), radius: 6, x: 0, y: 3)
                }
            } else {
                Button {
                    createProfile()
                } label: {
                    Text("はじめる")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(canStart ? AppTheme.primaryGradient : LinearGradient(colors: [AppTheme.textSecondary.opacity(0.3)], startPoint: .leading, endPoint: .trailing))
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius, style: .continuous))
                        .shadow(color: canStart ? AppTheme.primary.opacity(0.3) : .clear, radius: 6, x: 0, y: 3)
                }
                .disabled(!canStart)
            }

            if currentPage > 0 && currentPage < totalPages - 1 {
                Button {
                    withAnimation { currentPage -= 1 }
                } label: {
                    Text("もどる")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 36)
    }

    private var canStart: Bool {
        !childName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func createProfile() {
        if ChildProfile.createWithDefaults(
            name: childName,
            birthDate: birthDate,
            goalHours: goalHours,
            startingHours: startingHours,
            context: modelContext
        ) != nil {
            errorMessage = "保存できませんでした"
        }
    }
}
