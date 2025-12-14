import Foundation

/// 6桁/9桁のジャンルIDを保持するためのヘルパー
struct GenrePath {
    let level6: String?  // 一般（6桁）
    let level9: String?  // 末端・特殊（9桁）
}

/// 楽天 booksGenreId / genreName を BookBankGenre にマッピングするためのユーティリティ
enum GenreMapper {

    // MARK: - ID 分解

    static func splitGenreId(_ id: String?) -> GenrePath {
        guard let trimmed = id?.trimmingCharacters(in: .whitespacesAndNewlines),
              trimmed.isEmpty == false else {
            return GenrePath(level6: nil, level9: nil)
        }

        if trimmed.count == 9 {
            let level6 = String(trimmed.prefix(6))
            return GenrePath(level6: level6, level9: trimmed)
        } else if trimmed.count == 6 {
            return GenrePath(level6: trimmed, level9: nil)
        } else if trimmed.count > 9 {
            let level9 = String(trimmed.prefix(9))
            let level6 = String(level9.prefix(6))
            return GenrePath(level6: level6, level9: level9)
        } else {
            return GenrePath(level6: trimmed, level9: nil)
        }
    }

    // MARK: - 特殊ジャンル判定

    /// 「著者名・◯行」「文庫」「新書」「全集」など棚都合ジャンルかどうか
    static func isSpecialShelfGenre(_ name: String?) -> Bool {
        guard let name else { return false }

        let keywords = [
            "著者名",
            "全集", "叢書", "選書", "双書",
            "文庫", "新書",
            "別巻"
        ]
        return keywords.contains { name.contains($0) }
    }

    // MARK: - 日本語ジャンル名 → BookBankGenre

    /// 日本語ジャンル名から BookBankGenre へ正規化
    static func mapNameToGenre(_ name: String?) -> BookBankGenre {
        guard let raw = name, raw.isEmpty == false else {
            // 何もわからない場合は、ひとまず「人文・社会」寄せ
            return .humanitiesSocial
        }

        let name = raw.lowercased()

        // --- 文芸系 ---

        // 純文学・文芸
        if name.contains("純文学") || name.contains("文芸") {
            return .literaryFiction
        }
        // ジャンル小説（ミステリ・SF・ファンタジー・ラノベ）
        if name.contains("ミステリ") || name.contains("ミステリー")
            || name.contains("推理") || name.contains("sf")
            || name.contains("ファンタジー")
            || name.contains("ライトノベル") || name.contains("ラノベ")
            || name.contains("ホラー") {
            return .genreFiction
        }
        // エッセイ・コラム
        if name.contains("エッセイ") || name.contains("随筆")
            || name.contains("コラム") {
            return .essay
        }

        // --- ビジネス系 ---

        // 経営・ビジネス一般
        if name.contains("ビジネス") || name.contains("経営")
            || name.contains("企業") || name.contains("マネジメント")
            || name.contains("起業") {
            return .business
        }
        // マーケ・セールス
        if name.contains("マーケティング") || name.contains("マーケ")
            || name.contains("セールス") || name.contains("営業")
            || name.contains("ブランディング") {
            return .marketingSales
        }
        // お金・投資
        if name.contains("投資") || name.contains("資産運用")
            || name.contains("マネー") || name.contains("お金")
            || name.contains("株") || name.contains("fx")
            || name.contains("不動産投資") || name.contains("ファイナンス")
            || name.contains("会計") {
            return .financeInvesting
        }

        // --- 自分アップデート系 ---

        // 自己啓発・ライフデザイン
        if name.contains("自己啓発") || name.contains("生き方")
            || name.contains("ライフ") || name.contains("スピリチュアル")
            || name.contains("成功哲学") || name.contains("自己実現")
            || name.contains("メンタル") || name.contains("習慣") {
            return .selfHelp
        }
        // キャリア・働き方
        if name.contains("キャリア") || name.contains("働き方")
            || name.contains("転職") || name.contains("副業")
            || name.contains("仕事術") {
            return .careerWorkStyle
        }

        // --- 実務・クリエイティブ ---

        // テック・プログラミング
        if name.contains("プログラミング") || name.contains("エンジニア")
            || name.contains("it") || name.contains("システム")
            || name.contains("データサイエンス") || name.contains("ai")
            || name.contains("機械学習") {
            return .techProgramming
        }
        // デザイン・クリエイティブ
        if name.contains("デザイン") || name.contains("ux")
            || name.contains("ui") || name.contains("クリエイティブ")
            || name.contains("アートディレクション")
            || name.contains("写真") || name.contains("フォト")
            || name.contains("イラスト") || name.contains("アート")
            || name.contains("建築") || name.contains("ファッション") {
            return .designCreative
        }

        // --- 知識系 ---

        // 人文・社会
        if name.contains("哲学") || name.contains("思想") || name.contains("宗教")
            || name.contains("文化") || name.contains("社会")
            || name.contains("倫理") || name.contains("教育")
            || name.contains("心理学") {
            return .humanitiesSocial
        }
        // 歴史・政治
        if name.contains("歴史") || name.contains("戦争")
            || name.contains("政治") || name.contains("国際関係") {
            return .historyPolitics
        }
        // 自然科学・テクノロジー
        if name.contains("科学") || name.contains("自然科学")
            || name.contains("数学") || name.contains("物理")
            || name.contains("化学") || name.contains("生物")
            || name.contains("医学") || name.contains("工学")
            || name.contains("テクノロジー") {
            return .scienceNature
        }
        // 健康・心理（応用寄り）
        if name.contains("健康") || name.contains("医療")
            || name.contains("栄養") || name.contains("メンタルヘルス")
            || name.contains("カウンセリング") {
            return .healthPsychology
        }

        // --- 生活系 ---

        // 暮らし・趣味・実用
        if name.contains("暮らし") || name.contains("ライフスタイル")
            || name.contains("インテリア") || name.contains("ガーデニング")
            || name.contains("アウトドア") || name.contains("趣味")
            || name.contains("実用") || name.contains("資格") {
            return .lifestyleHobby
        }
        // 料理・グルメ
        if name.contains("料理") || name.contains("レシピ")
            || name.contains("グルメ") || name.contains("食") {
            return .cookingGourmet
        }

        // --- フィクションその他 ---

        // マンガ
        if name.contains("コミック") || name.contains("マンガ") || name.contains("漫画") {
            return .manga
        }
        // 児童書・絵本
        if name.contains("児童書") || name.contains("絵本")
            || name.contains("児童文学") || name.contains("子ども")
            || name.contains("子供") {
            return .children
        }

        // どこにも当てはまらなければ、とりあえず「人文・社会」に寄せる
        return .humanitiesSocial
    }

    // MARK: - 最終決定（特殊9桁 → 一般6桁 の優先順位）

    /// 楽天の booksGenreId / ジャンル名から BookBankGenre を決定する
    ///
    /// - Parameters:
    ///   - booksGenreId: 楽天のジャンルID（6桁 or 9桁）
    ///   - level9Name: 9桁ジャンルIDに対応する日本語名（book.genreName）
    ///   - level6NameProvider: 6桁ID → 日本語名 を返すクロージャ
    static func resolveGenre(
        booksGenreId: String?,
        level9Name: String?,
        level6NameProvider: (String) -> String?
    ) -> BookBankGenre {

        let path = splitGenreId(booksGenreId)

        // 1. まず 9桁を試す
        if let level9 = path.level9 {
            // 「著者名・◯行」「文庫」「新書」「全集」など、棚都合ジャンルなら 6桁へフォールバック
            if !isSpecialShelfGenre(level9Name) {
                let nameToUse = level9Name ?? level6NameProvider(level9)
                let genre = mapNameToGenre(nameToUse)
                return genre
            }
        }

        // 2. 6桁の一般ジャンルで判定
        if let level6 = path.level6 {
            let level6Name = level6NameProvider(level6)
            let genre = mapNameToGenre(level6Name)
            return genre
        }

        // 3. どちらも無理なら、とりあえず「人文・社会」に寄せる
        return .humanitiesSocial
    }
}
