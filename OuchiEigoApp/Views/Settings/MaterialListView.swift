import SwiftUI
import SwiftData

struct MaterialListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Material.name) private var materials: [Material]
    @State private var viewModel = MaterialListViewModel()
    @State private var showAddSheet = false
    @State private var editingMaterial: Material?

    var body: some View {
        List {
            if materials.isEmpty {
                emptyState
            } else {
                ForEach(InputCategory.allCases) { category in
                    let catMaterials = materials.filter { $0.category == category }
                    if !catMaterials.isEmpty {
                        Section {
                            ForEach(catMaterials) { material in
                                materialRow(material)
                            }
                            .onDelete { offsets in
                                if !modelContext.deleteAndSave(catMaterials, at: offsets) {
                                    viewModel.errorMessage = "保存できませんでした"
                                }
                            }
                        } header: {
                            HStack(spacing: 6) {
                                Image(systemName: category.iconName)
                                Text(category.displayName)
                            }
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("マイ教材")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showAddSheet = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(AppTheme.accent)
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            MaterialEditSheet(material: nil)
        }
        .sheet(item: $editingMaterial) { material in
            MaterialEditSheet(material: material)
        }
        .alert("保存できませんでした", isPresented: .init(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { viewModel.errorMessage = nil }
        }
    }

    private var emptyState: some View {
        Section {
            VStack(spacing: 12) {
                Image(systemName: "books.vertical")
                    .font(.title)
                    .foregroundStyle(AppTheme.textSecondary.opacity(0.4))
                Text("教材を追加して\nクイック記録をもっと便利に")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
        }
    }

    private func materialRow(_ material: Material) -> some View {
        Button {
            editingMaterial = material
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(AppTheme.color(for: material.category).opacity(0.15))
                        .frame(width: 36, height: 36)
                    Image(systemName: material.iconName)
                        .foregroundStyle(AppTheme.color(for: material.category))
                }

                Text(material.name)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textPrimary)

                Spacer()

                if material.isFavorite {
                    Image(systemName: "star.fill")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondary)
                }
            }
        }
        .swipeActions(edge: .leading) {
            Button {
                viewModel.toggleFavorite(material, context: modelContext)
            } label: {
                Label(
                    material.isFavorite ? "お気に入り解除" : "お気に入り",
                    systemImage: material.isFavorite ? "star.slash" : "star.fill"
                )
            }
            .tint(AppTheme.secondary)
        }
    }

}
