import Foundation

/// 通帳 1 行分のモデル
struct PassbookEntry: Identifiable, Equatable {
    let id = UUID()

    /// 元の registeredBooks 配列でのインデックス
    let sourceIndex: Int

    let title: String
    let author: String
    let price: Int
    let imageUrl: String?
}
