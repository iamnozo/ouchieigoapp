import SwiftUI
import SwiftData

struct ChildProfileEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let profile: ChildProfile
    @State private var name: String = ""
    @State private var birthDate: Date = Date()
    @State private var goalHours: Int = AppConstants.goalHoursDefault
    @State private var startingHours: Int = 0
    @State private var errorMessage: String?

    var body: some View {
        Form {
            Section("お名前") {
                TextField("お名前", text: $name)
            }

            Section("生年月日") {
                DatePicker(
                    "生年月日",
                    selection: $birthDate,
                    in: ...Date(),
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)

                Text("現在: \(ChildProfile.ageDisplayText(for: birthDate))")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
            }

            Section {
                Stepper(
                    "\(startingHours) 時間",
                    value: $startingHours,
                    in: 0...AppConstants.goalHoursMax,
                    step: 100
                )
            } header: {
                Text("これまでの時間（過去の記録）")
            } footer: {
                Text("アプリを使い始める前に積み重ねた英語の時間を設定できます。合計時間に加算されます。")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
            }

            Section {
                Stepper(
                    "\(goalHours) 時間",
                    value: $goalHours,
                    in: AppConstants.goalHoursMin...AppConstants.goalHoursMax,
                    step: AppConstants.goalHoursStep
                )
            } header: {
                Text("目標時間（任意）")
            } footer: {
                Text("参考：おうち英語の目安は\(AppConstants.goalHoursDefault)時間と言われています")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("お子さまの情報")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("保存") {
                    save()
                }
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .onAppear {
            name = profile.name
            birthDate = profile.birthDate
            goalHours = profile.goalHours
            startingHours = profile.startingHours
        }
        .alert("保存できませんでした", isPresented: .init(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { errorMessage = nil }
        }
    }

    private func save() {
        profile.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.birthDate = birthDate
        profile.goalHours = goalHours
        profile.startingHours = startingHours
        if modelContext.saveOrReturnError() != nil {
            errorMessage = "保存できませんでした"
            return
        }
        dismiss()
    }
}
