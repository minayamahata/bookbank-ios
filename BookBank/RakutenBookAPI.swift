import Foundation

struct RakutenBookAPI {

    // MARK: - 書籍検索（BooksTotal/Search）

    static func searchBooks(
        keyword: String,
        applicationId: String,
        page: Int = 1,
        hits: Int = 30
    ) async throws -> [RakutenBook] {

        let trimmed = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        let clampedHits = max(1, min(hits, 30))
        let clampedPage = max(1, page)

        var components = URLComponents(
            string: "https://app.rakuten.co.jp/services/api/BooksTotal/Search/20170404"
        )!

        components.queryItems = [
            .init(name: "format", value: "json"),
            .init(name: "applicationId", value: applicationId),
            .init(name: "keyword", value: trimmed),
            .init(name: "hits", value: String(clampedHits)),
            .init(name: "page", value: String(clampedPage))
        ]

        guard let url = components.url else { throw URLError(.badURL) }

        let (data, _) = try await URLSession.shared.data(from: url)
        let decoder = JSONDecoder()
        let response = try decoder.decode(RakutenBookResponse.self, from: data)

        return response.Items.toRakutenBooks()
    }

    // MARK: - ジャンル名取得（BooksGenre/Search）

    private struct GenreResponse: Decodable {
        let current: GenreNode?
    }

    private struct GenreNode: Decodable {
        let booksGenreId: String
        let booksGenreName: String
    }

    static func fetchGenreName(
        for booksGenreId: String,
        applicationId: String
    ) async throws -> String? {

        var components = URLComponents(
            string: "https://app.rakuten.co.jp/services/api/BooksGenre/Search/20121128"
        )!
        components.queryItems = [
            .init(name: "format", value: "json"),
            .init(name: "applicationId", value: applicationId),
            .init(name: "booksGenreId", value: booksGenreId)
        ]

        guard let url = components.url else { throw URLError(.badURL) }

        let (data, _) = try await URLSession.shared.data(from: url)
        let res = try JSONDecoder().decode(GenreResponse.self, from: data)
        return res.current?.booksGenreName
    }
}
