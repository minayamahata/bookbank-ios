// RakutenBooksGenreAPI.swift
import Foundation

/// 楽天ブックスのジャンル名を取得するための API
struct RakutenBooksGenreAPI {

    struct GenreResponse: Decodable {
        struct GenreNode: Decodable {
            let booksGenreId: String
            let booksGenreName: String
        }
        let current: GenreNode
    }

    /// 指定した booksGenreId の日本語ジャンル名を取得
    static func fetchGenreName(
        booksGenreId: String,
        applicationId: String
    ) async throws -> String {

        var components = URLComponents(
            string: "https://app.rakuten.co.jp/services/api/BooksGenre/Search/20121128"
        )!

        components.queryItems = [
            URLQueryItem(name: "format", value: "json"),
            URLQueryItem(name: "applicationId", value: applicationId),
            URLQueryItem(name: "booksGenreId", value: booksGenreId)
        ]

        guard let url = components.url else {
            throw URLError(.badURL)
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        let decoded = try JSONDecoder().decode(GenreResponse.self, from: data)
        return decoded.current.booksGenreName
    }
}
