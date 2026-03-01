import Foundation
import SwiftData

@Observable
final class MaterialListViewModel {
    var errorMessage: String?

    /// 教材のお気に入りをトグルして保存。失敗時は元に戻し errorMessage をセットする。
    func toggleFavorite(_ material: Material, context: ModelContext) {
        material.isFavorite.toggle()
        if context.saveOrReturnError() != nil {
            material.isFavorite.toggle()
            errorMessage = "保存できませんでした"
        }
    }
}
