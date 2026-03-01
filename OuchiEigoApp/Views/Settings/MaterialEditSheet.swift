import SwiftUI
import SwiftData

struct MaterialEditSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let material: Material?
    @State private var viewModel = MaterialViewModel()

    var body: some View {
        NavigationStack {
            Form {
                Section("教材名") {
                    TextField("例: Peppa Pig", text: $viewModel.name)
                }

                Section("カテゴリ") {
                    Picker("カテゴリ", selection: $viewModel.category) {
                        ForEach(InputCategory.allCases) { cat in
                            Label(cat.displayName, systemImage: cat.iconName)
                                .tag(cat)
                        }
                    }
                }

                Section("アイコン") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))], spacing: 12) {
                        ForEach(MaterialViewModel.availableIcons, id: \.self) { icon in
                            Button {
                                viewModel.iconName = icon
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(
                                            viewModel.iconName == icon
                                                ? AppTheme.accent.opacity(0.2)
                                                : AppTheme.textSecondary.opacity(0.08)
                                        )
                                        .frame(width: 44, height: 44)
                                    Image(systemName: icon)
                                        .foregroundStyle(
                                            viewModel.iconName == icon
                                                ? AppTheme.accent
                                                : AppTheme.textSecondary
                                        )
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Section {
                    Toggle("お気に入りに追加", isOn: $viewModel.isFavorite)
                } footer: {
                    Text("お気に入りの教材はホーム画面のクイック記録に表示されます")
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle(material == nil ? "教材を追加" : "教材を編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        if let material {
                            viewModel.updateMaterial(material, context: modelContext)
                        } else {
                            viewModel.saveMaterial(context: modelContext)
                        }
                        if viewModel.errorMessage == nil {
                            dismiss()
                        }
                    }
                    .disabled(!viewModel.isValid)
                }
            }
            .alert("保存できませんでした", isPresented: .init(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { viewModel.errorMessage = nil }
            }
            .onAppear {
                if let material {
                    viewModel.loadMaterial(material)
                }
            }
        }
    }
}
