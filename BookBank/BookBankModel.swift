import SwiftUI
import Foundation
import Combine

@MainActor
final class BookBankModel: ObservableObject {

    // UserDefaults のキー
    private let storageKey = "BookBank.registeredBooks.v1"

    /// 登録した本の一覧
    @Published var registeredBooks: [RakutenBook] = [] {
        didSet {
            saveToLocal()
        }
    }

    /// 最後に追加された本の金額（トースト用）
    @Published var lastDepositAmount: Int? = nil

    /// 合計金額
    var totalAmount: Int {
        registeredBooks
            .map { $0.price }
            .reduce(0, +)
    }

    init() {
        loadFromLocal()
    }

    /// 本を登録する
    func register(_ book: RakutenBook) {
        // すでに同じ本が登録されていたら何もしない（多重登録ガード）
        if registeredBooks.contains(where: { $0.id == book.id }) {
            return
        }

        // 登録の瞬間を入金日時として記録
        var newBook = book
        if newBook.registeredAt == nil {
            newBook.registeredAt = Date()
        }

        registeredBooks.append(newBook)

        // ★ トースト用：一旦 nil を挟んで必ず onChange を動かす
        lastDepositAmount = nil
        DispatchQueue.main.async { [weak self] in
            self?.lastDepositAmount = newBook.price
        }
        // didSet で saveToLocal() が呼ばれるのでここでは不要
    }

    // MARK: - ローカル保存(UserDefaults)

    private func saveToLocal() {
        do {
            let data = try JSONEncoder().encode(registeredBooks)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            print("❌ save error:", error)
        }
    }

    private func loadFromLocal() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            return   // まだ保存がないとき
        }
        do {
            let decoded = try JSONDecoder().decode([RakutenBook].self, from: data)

            // Migration: registeredAt が nil の本には、とりあえず現在時刻を入れておく
            let migrated: [RakutenBook] = decoded.map { book in
                guard book.registeredAt == nil else { return book }
                var b = book
                b.registeredAt = Date()
                return b
            }

            registeredBooks = migrated   // didSet で saveToLocal() も走る

        } catch {
            print("❌ load error:", error)
            registeredBooks = []
        }
    }
}

// MARK: - ポートフォリオ用の小さなモデル

/// 月次インフロー（1ヶ月ごとの合計金額＆冊数）
struct MonthlyInflowPoint: Identifiable {
    let id = UUID()
    let date: Date
    let label: String   // "6月" など
    let amount: Int     // 金額
    let count: Int      // 冊数
}

/// 日単位の累積残高（全期間）
struct TotalBalancePoint: Identifiable {
    let id = UUID()
    let date: Date
    let amount: Int
}

/// 資産配分（ジャンルごとの合計額）
struct AllocationSlice: Identifiable {
    let id = UUID()
    let label: String   // 表示用ジャンル名（ほぼ楽天の genreName）
    let value: Int      // 金額合計
    let color: Color    // このラベル専用の固定カラー
}

/// 月別の残高推移（その年の累積）
struct MonthlyBalancePoint: Identifiable {
    let id = UUID()
    let date: Date
    let label: String   // "6月" など
    let amount: Int     // その月末時点の残高（金額）
    let count: Int      // その月末時点の冊数
}

// MARK: - BookBankModel の拡張（通帳＋ポートフォリオ用ヘルパー）

extension BookBankModel {

    // MARK: 通帳用

    /// 通帳用に整形した一覧（新しい順）
    var entries: [PassbookEntry] {
        registeredBooks.enumerated().reversed().map { index, book in
            PassbookEntry(
                sourceIndex: index,
                title: book.title,
                author: book.author ?? "",
                price: book.price,
                imageUrl: book.imageUrl
            )
        }
    }

    /// 通帳の 1 行を削除（1 冊分だけ消す）
    func delete(_ entry: PassbookEntry) {
        guard registeredBooks.indices.contains(entry.sourceIndex) else { return }
        registeredBooks.remove(at: entry.sourceIndex)
        // didSet で自動的に UserDefaults に保存される
    }

    // MARK: ポートフォリオ用 共通

    /// registeredAt が入っている本だけを取り出した配列
    var booksWithRegisteredDate: [(book: RakutenBook, date: Date)] {
        registeredBooks.compactMap { book in
            guard let date = book.registeredAt else { return nil }
            return (book, date)
        }
    }

    // MARK: 年別 12ヶ月インフロー

    /// 指定した年の 12 ヶ月分のインフロー（金額＆冊数）を返す
    /// 月ごとに必ず 12 本（データがなければ 0）を返す
    func monthlyInflow(forYear year: Int) -> [MonthlyInflowPoint] {
        let calendar = Calendar.current

        let entries = booksWithRegisteredDate.filter { pair in
            let comps = calendar.dateComponents([.year], from: pair.date)
            return comps.year == year
        }

        var result: [MonthlyInflowPoint] = []

        for month in 1...12 {
            let monthStart = calendar.date(
                from: DateComponents(year: year, month: month, day: 1)
            ) ?? Date()

            let monthEntries = entries.filter { pair in
                let comps = calendar.dateComponents([.year, .month], from: pair.date)
                return comps.year == year && comps.month == month
            }

            let sum   = monthEntries.reduce(0) { $0 + $1.book.price }
            let count = monthEntries.count

            let label = "\(month)月"

            result.append(
                MonthlyInflowPoint(
                    date: monthStart,
                    label: label,
                    amount: sum,
                    count: count
                )
            )
        }

        return result
    }

    /// 指定した年のサマリー（冊数 & 金額）
    func yearlySummary(for year: Int) -> (count: Int, amount: Int) {
        let calendar = Calendar.current
        let entries = booksWithRegisteredDate.filter { pair in
            let comps = calendar.dateComponents([.year], from: pair.date)
            return comps.year == year
        }

        let count = entries.count
        let amount = entries.reduce(0) { $0 + $1.book.price }
        return (count, amount)
    }

    // MARK: 年別 12ヶ月 残高推移（その年の累積）

    /// 指定した年の 12ヶ月分の「残高推移」
    /// ・その年に登録された本だけを対象にする
    /// ・月ごとの累積（金額＆冊数）を返す
    func yearlyBalance(forYear year: Int) -> [MonthlyBalancePoint] {
        let calendar = Calendar.current

        let yearEntries = booksWithRegisteredDate
            .filter { pair in
                let comps = calendar.dateComponents([.year], from: pair.date)
                return comps.year == year
            }
            .sorted { $0.date < $1.date }

        var result: [MonthlyBalancePoint] = []
        var runningAmount = 0
        var runningCount  = 0
        var index = 0

        for month in 1...12 {
            let monthStart = calendar.date(
                from: DateComponents(year: year, month: month, day: 1)
            ) ?? Date()
            let nextMonth = calendar.date(byAdding: .month, value: 1, to: monthStart) ?? monthStart

            while index < yearEntries.count && yearEntries[index].date < nextMonth {
                runningAmount += yearEntries[index].book.price
                runningCount  += 1
                index += 1
            }

            let label = "\(month)月"

            result.append(
                MonthlyBalancePoint(
                    date: monthStart,
                    label: label,
                    amount: runningAmount,
                    count: runningCount
                )
            )
        }

        return result
    }

    // MARK: 全期間・日単位の残高（必要なら使用）

    var totalBalanceSeries: [TotalBalancePoint] {
        let sorted = booksWithRegisteredDate.sorted { $0.date < $1.date }
        guard !sorted.isEmpty else { return [] }

        let calendar = Calendar.current

        var result: [TotalBalancePoint] = []
        var running = 0
        var lastDay: Date?

        for pair in sorted {
            running += pair.book.price
            let day = calendar.startOfDay(for: pair.date)

            if let last = lastDay, last == day {
                result[result.count - 1] = TotalBalancePoint(date: day, amount: running)
            } else {
                result.append(TotalBalancePoint(date: day, amount: running))
                lastDay = day
            }
        }

        return result
    }

    // MARK: ジャンル名の解決（BooksGenre API）

    /// 既に登録済みの本のうち、genreName が入っていないものについて
    /// BooksGenre/Search を叩いて日本語ジャンル名を埋める
    func refreshGenreNames(applicationId: String) async {
        // 1. ジャンル名がまだ入っていない booksGenreId をユニークに集める
        var idSet = Set<String>()

        for book in registeredBooks {
            guard book.genreName == nil,
                  let raw = book.booksGenreId,
                  !raw.isEmpty else { continue }

            let leaf = raw.split(separator: "/").last.map(String.init) ?? raw
            idSet.insert(leaf)
        }

        guard !idSet.isEmpty else { return }

        // 2. 各 ID について API で日本語名を取得
        var cache: [String: String] = [:]

        for id in idSet {
            do {
                let name = try await RakutenBooksGenreAPI.fetchGenreName(
                    booksGenreId: id,
                    applicationId: applicationId
                )
                cache[id] = name
            } catch {
                print("❌ genre fetch error for \(id):", error)
            }
        }

        // 3. 取得した名前を registeredBooks に反映
        var newBooks = registeredBooks
        for i in newBooks.indices {
            guard newBooks[i].genreName == nil,
                  let raw = newBooks[i].booksGenreId else { continue }

            let leaf = raw.split(separator: "/").last.map(String.init) ?? raw
            if let name = cache[leaf] {
                newBooks[i].genreName = name
            }
        }

        registeredBooks = newBooks
    }

    // MARK: ジャンル表示ラベル & 色

    /// グラフ用のジャンルラベル
    /// 基本は genreName をそのまま使うが、
    /// ・空は「ジャンル未取得」
    /// ・「著者名・◯行」は「著者名順」にまとめる
    private func displayGenreLabel(for book: RakutenBook) -> String {
        let raw = book.genreName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !raw.isEmpty else {
            return "ジャンル未取得"
        }

        if raw.hasPrefix("著者名・") {
            return "著者名順"
        }

        return raw
    }

    /// ラベル文字列から安定したカラーを生成するためのハッシュ
    /// （Swift の hashValue はランタイムごとに変わるので、自前で決め打ち）
    private func stableHash(_ text: String) -> Int {
        var result = 0
        for scalar in text.unicodeScalars {
            result = (result &* 31 &+ Int(scalar.value)) & 0x7fffffff
        }
        return result
    }

    /// ラベルごとに固定の色を割り当てる
    private func color(for label: String) -> Color {
        let palette: [Color] = [
            .indigo, .blue, .cyan, .green, .mint, .teal,
            .yellow, .orange, .pink, .red, .purple, .brown, .gray
        ]
        let h = stableHash(label)
        let index = h % palette.count
        return palette[index]
    }

    // MARK: 資産配分（ジャンル）

    /// 資産配分（ジャンル別）。金額ベースで集計。
    /// ・genreName ベースでグルーピング（＝実体をできるだけそのまま見る）
    /// ・「著者名・◯行」は「著者名順」にまとめる
    /// ・全ジャンルを返す（上位5制限なし）
    var allocationByGenre: [AllocationSlice] {
        let books = booksWithRegisteredDate.map { $0.book }
        guard !books.isEmpty else { return [] }

        // ラベルごとにグルーピング
        let grouped = Dictionary(grouping: books) { (book: RakutenBook) -> String in
            displayGenreLabel(for: book)
        }

        var slices: [AllocationSlice] = []

        for (label, booksInGenre) in grouped {
            guard !booksInGenre.isEmpty else { continue }
            let total = booksInGenre.reduce(0) { $0 + $1.price }
            slices.append(
                AllocationSlice(
                    label: label,
                    value: total,
                    color: color(for: label)
                )
            )
        }

        // 金額の大きい順にソート（見やすさのため）
        let sorted = slices.sorted { $0.value > $1.value }

        return sorted
    }

    // MARK: 今月のパフォーマンス

    /// 今月のパフォーマンス（冊数と合計金額）
    var thisMonthPerformance: (count: Int, amount: Int) {
        let calendar = Calendar.current
        let now = Date()
        let nowComps = calendar.dateComponents([.year, .month], from: now)

        let filtered = booksWithRegisteredDate.filter { pair in
            let comps = calendar.dateComponents([.year, .month], from: pair.date)
            return comps.year == nowComps.year && comps.month == nowComps.month
        }

        let count = filtered.count
        let amount = filtered.reduce(0) { $0 + $1.book.price }

        return (count, amount)
    }
}
