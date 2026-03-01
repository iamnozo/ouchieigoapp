import Foundation
import SwiftData

extension ModelContext {
    /// 保存を実行し、失敗時はエラーを返す。成功時は nil。
    func saveOrReturnError() -> Error? {
        do {
            try save()
            return nil
        } catch {
            return error
        }
    }

    /// 指定した要素を削除して保存。保存に失敗したら false を返す。
    @discardableResult
    func deleteAndSave<T: PersistentModel>(_ items: [T], at offsets: IndexSet) -> Bool {
        for index in offsets {
            delete(items[index])
        }
        return saveOrReturnError() == nil
    }
}
