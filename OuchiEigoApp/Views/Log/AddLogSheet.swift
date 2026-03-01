import SwiftUI
import SwiftData

struct AddLogSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Material.name) private var allMaterials: [Material]

    @State private var viewModel = LogViewModel()
    @State private var logType: LogType = .input
    @State private var selectedCategory: InputCategory = .screen
    @State private var durationMinutes: Int = 15
    @State private var materialName: String = ""
    @State private var selectedMaterial: Material?
    @State private var note: String = ""
    @State private var outputContent: String = ""
    @State private var isFirstWord: Bool = false
    @State private var logDate: Date = Date()

    enum LogType: String, CaseIterable {
        case input = "インプット"
        case output = "アウトプット"
    }

    private let durationOptions = [5, 10, 15, 20, 30, 45, 60, 90, 120]

    var body: some View {
        NavigationStack {
            Form {
                logTypePicker
                if logType == .input {
                    inputSection
                } else {
                    outputSection
                }
                dateSection
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("きろくを追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .fontWeight(.semibold)
                        .disabled(!canSave)
                }
            }
            .alert("保存できませんでした", isPresented: .init(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { viewModel.errorMessage = nil }
            }
        }
    }

    private var logTypePicker: some View {
        Section {
            Picker("記録の種類", selection: $logType) {
                ForEach(LogType.allCases, id: \.self) { type in
                    Text(type.rawValue).tag(type)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var inputSection: some View {
        Group {
            Section("カテゴリ") {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 8) {
                    ForEach(InputCategory.allCases) { cat in
                        Button {
                            selectedCategory = cat
                        } label: {
                            VStack(spacing: 6) {
                                CategoryIcon(category: cat, size: 32)
                                Text(cat.displayName)
                                    .font(.caption)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(
                                selectedCategory == cat
                                    ? AppTheme.color(for: cat).opacity(0.15)
                                    : Color.clear
                            )
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius))
                            .overlay(
                                RoundedRectangle(cornerRadius: AppTheme.smallCornerRadius)
                                    .stroke(
                                        selectedCategory == cat
                                            ? AppTheme.color(for: cat)
                                            : Color.clear,
                                        lineWidth: 2
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 4)
            }

            Section("時間") {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(durationOptions, id: \.self) { mins in
                            Button {
                                durationMinutes = mins
                            } label: {
                                Text(AppDateFormatter.minutesToDisplayText(mins))
                                    .font(.subheadline)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(
                                        durationMinutes == mins
                                            ? AppTheme.accent
                                            : AppTheme.accent.opacity(0.1)
                                    )
                                    .foregroundStyle(
                                        durationMinutes == mins
                                            ? .white
                                            : AppTheme.accent
                                    )
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Stepper(
                    "カスタム: \(AppDateFormatter.minutesToDisplayText(durationMinutes))",
                    value: $durationMinutes,
                    in: 1...480,
                    step: 5
                )
            }

            Section("教材") {
                if !allMaterials.isEmpty {
                    Picker("登録済み教材", selection: $selectedMaterial) {
                        Text("選択なし").tag(nil as Material?)
                        ForEach(allMaterials) { material in
                            Text(material.name).tag(material as Material?)
                        }
                    }
                }
                TextField("教材名を入力（任意）", text: $materialName)
            }

            Section("メモ（任意）") {
                TextField("メモを入力", text: $note, axis: .vertical)
                    .lineLimit(3...6)
            }
        }
    }

    private var outputSection: some View {
        Group {
            Section("発語・成長メモ") {
                TextField("例: 初めて「Apple」と言った！", text: $outputContent, axis: .vertical)
                    .lineLimit(3...8)
            }

            Section {
                Toggle("初発語（はじめてのことば）", isOn: $isFirstWord)
            }
        }
    }

    private var dateSection: some View {
        Section("日時") {
            DatePicker("記録日時", selection: $logDate, in: ...Date())
        }
    }

    private var canSave: Bool {
        if logType == .input {
            return durationMinutes > 0
        } else {
            return !outputContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    private func save() {
        if logType == .input {
            viewModel.saveInputLog(
                date: logDate,
                category: selectedCategory,
                durationMinutes: durationMinutes,
                materialName: materialName.isEmpty ? selectedMaterial?.name : materialName,
                material: selectedMaterial,
                note: note.isEmpty ? nil : note,
                context: modelContext
            )
        } else {
            viewModel.saveOutputLog(
                date: logDate,
                content: outputContent,
                isFirstWord: isFirstWord,
                context: modelContext
            )
        }
        if viewModel.errorMessage == nil {
            dismiss()
        }
    }
}
