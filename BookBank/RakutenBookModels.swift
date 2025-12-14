import Foundation

// MARK: - 楽天 BooksTotal/Search 用レスポンス

struct RakutenBookResponse: Decodable {
    let Items: [RakutenBookItemWrapper]
}

struct RakutenBookItemWrapper: Decodable {
    let Item: RakutenAPIItem
}

/// API が返してくる生データ
struct RakutenAPIItem: Decodable {
    let title: String
    let author: String?
    let itemPrice: Int
    let largeImageUrl: String?
    let mediumImageUrl: String?
    let smallImageUrl: String?
    let booksGenreId: String?
}

// MARK: - アプリ内で使う Book モデル

struct RakutenBook: Identifiable, Codable, Hashable {

    // API 由来の生データ
    let title: String
    let author: String?
    let itemPrice: Int
    let largeImageUrl: String?
    let mediumImageUrl: String?
    let smallImageUrl: String?

    /// 楽天のジャンルID（例: "001004008"）
    var booksGenreId: String?

    /// 日本語のジャンル名（BooksGenreSearch API で後から埋める）
    var genreName: String?

    /// 登録（入金）日時
    var registeredAt: Date?

    /// メモ
    var memo: String?

    /// お気に入りフラグ
    var isFavorite: Bool?

    /// 複合ID（title + author）
    let id: String

    // MARK: - 便利プロパティ

    /// 金額（円）
    var price: Int {
        itemPrice
    }

    /// サムネイルURL（大→中→小の順で採用）
    var imageUrl: String? {
        largeImageUrl ?? mediumImageUrl ?? smallImageUrl
    }

    // MARK: - ID 生成

    static func makeId(title: String, author: String?) -> String {
        let normTitle  = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let normAuthor = (author ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return normAuthor.isEmpty ? normTitle : "\(normTitle)|\(normAuthor)"
    }

    // MARK: - API からの初期化

    init(from apiItem: RakutenAPIItem) {
        self.title          = apiItem.title
        self.author         = apiItem.author
        self.itemPrice      = apiItem.itemPrice
        self.largeImageUrl  = apiItem.largeImageUrl
        self.mediumImageUrl = apiItem.mediumImageUrl
        self.smallImageUrl  = apiItem.smallImageUrl
        self.booksGenreId   = apiItem.booksGenreId
        self.genreName      = nil
        self.registeredAt   = nil
        self.memo           = nil
        self.isFavorite     = nil
        self.id             = Self.makeId(title: apiItem.title, author: apiItem.author)
    }

    // MARK: - Codable

    enum CodingKeys: String, CodingKey {
        case title
        case author
        case itemPrice
        case largeImageUrl
        case mediumImageUrl
        case smallImageUrl
        case booksGenreId
        case genreName
        case registeredAt
        case memo
        case isFavorite
        case id
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)

        title          = try c.decode(String.self, forKey: .title)
        author         = try c.decodeIfPresent(String.self, forKey: .author)
        itemPrice      = try c.decodeIfPresent(Int.self, forKey: .itemPrice) ?? 0
        largeImageUrl  = try c.decodeIfPresent(String.self, forKey: .largeImageUrl)
        mediumImageUrl = try c.decodeIfPresent(String.self, forKey: .mediumImageUrl)
        smallImageUrl  = try c.decodeIfPresent(String.self, forKey: .smallImageUrl)
        booksGenreId   = try c.decodeIfPresent(String.self, forKey: .booksGenreId)
        genreName      = try c.decodeIfPresent(String.self, forKey: .genreName)
        registeredAt   = try c.decodeIfPresent(Date.self, forKey: .registeredAt)
        memo           = try c.decodeIfPresent(String.self, forKey: .memo)
        isFavorite     = try c.decodeIfPresent(Bool.self, forKey: .isFavorite)

        if let savedId = try c.decodeIfPresent(String.self, forKey: .id) {
            id = savedId
        } else {
            id = Self.makeId(title: title, author: author)
        }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)

        try c.encode(title, forKey: .title)
        try c.encodeIfPresent(author, forKey: .author)
        try c.encode(itemPrice, forKey: .itemPrice)
        try c.encodeIfPresent(largeImageUrl, forKey: .largeImageUrl)
        try c.encodeIfPresent(mediumImageUrl, forKey: .mediumImageUrl)
        try c.encodeIfPresent(smallImageUrl, forKey: .smallImageUrl)
        try c.encodeIfPresent(booksGenreId, forKey: .booksGenreId)
        try c.encodeIfPresent(genreName, forKey: .genreName)
        try c.encodeIfPresent(registeredAt, forKey: .registeredAt)
        try c.encodeIfPresent(memo, forKey: .memo)
        try c.encodeIfPresent(isFavorite, forKey: .isFavorite)
        try c.encode(id, forKey: .id)
    }
}

// MARK: - APIレスポンス → アプリモデル変換

extension Array where Element == RakutenBookItemWrapper {
    func toRakutenBooks() -> [RakutenBook] {
        self.map { RakutenBook(from: $0.Item) }
    }
}
