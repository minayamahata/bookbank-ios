import Foundation
import SwiftUI

/// BookBank 独自のジャンル定義（細かめの18カテゴリ）
enum BookBankGenre: String, CaseIterable, Identifiable {
    // 文芸系
    case literaryFiction     // 純文学・文芸
    case genreFiction        // ミステリ・SF・ファンタジー・ラノベ
    case essay               // エッセイ・随筆・コラム

    // ビジネス系
    case business            // 経営・ビジネス一般
    case marketingSales      // マーケティング・セールス
    case financeInvesting    // お金・投資・資産運用

    // 自分アップデート系
    case selfHelp            // 自己啓発・ライフデザイン
    case careerWorkStyle     // キャリア・働き方

    // 実務・クリエイティブ
    case techProgramming     // テック・プログラミング
    case designCreative      // デザイン・クリエイティブ

    // 知識系
    case humanitiesSocial    // 人文・社会
    case historyPolitics     // 歴史・政治
    case scienceNature       // 自然科学・テクノロジー
    case healthPsychology    // 健康・心理

    // 生活系
    case lifestyleHobby      // 暮らし・趣味・実用
    case cookingGourmet      // 料理・グルメ

    // フィクションその他
    case manga               // マンガ
    case children            // 児童書・絵本

    var id: String { rawValue }

    /// 円グラフなどに表示する日本語ラベル
    var displayName: String {
        switch self {
        // 文芸系
        case .literaryFiction:  return "純文学・文芸"
        case .genreFiction:     return "ジャンル小説"
        case .essay:            return "エッセイ・コラム"

        // ビジネス系
        case .business:         return "ビジネス一般"
        case .marketingSales:   return "マーケ・セールス"
        case .financeInvesting: return "お金・投資"

        // 自分アップデート系
        case .selfHelp:         return "自己啓発・ライフデザイン"
        case .careerWorkStyle:  return "キャリア・働き方"

        // 実務・クリエイティブ
        case .techProgramming:  return "テック・プログラミング"
        case .designCreative:   return "デザイン・クリエイティブ"

        // 知識系
        case .humanitiesSocial: return "人文・社会"
        case .historyPolitics:  return "歴史・政治"
        case .scienceNature:    return "自然科学・テクノロジー"
        case .healthPsychology: return "健康・心理"

        // 生活系
        case .lifestyleHobby:   return "暮らし・趣味・実用"
        case .cookingGourmet:   return "料理・グルメ"

        // フィクションその他
        case .manga:            return "マンガ"
        case .children:         return "児童書・絵本"
        }
    }

    /// ジャンルにひも付いた固定カラー
    /// （グラフ側はこれを使えば、登録順や件数に関係なく色が変わらない）
    var color: Color {
        switch self {
        // 文芸系
        case .literaryFiction:  return .indigo
        case .genreFiction:     return .blue
        case .essay:            return .cyan

        // ビジネス系
        case .business:         return .orange
        case .marketingSales:   return .pink
        case .financeInvesting: return .red

        // 自分アップデート系
        case .selfHelp:         return .mint
        case .careerWorkStyle:  return .teal

        // 実務・クリエイティブ
        case .techProgramming:  return .purple
        case .designCreative:   return .yellow

        // 知識系
        case .humanitiesSocial: return .brown
        case .historyPolitics:  return .gray
        case .scienceNature:    return .green
        case .healthPsychology: return .mint.opacity(0.8)

        // 生活系
        case .lifestyleHobby:   return .blue.opacity(0.5)
        case .cookingGourmet:   return .orange.opacity(0.7)

        // フィクションその他
        case .manga:            return .pink.opacity(0.7)
        case .children:         return .yellow.opacity(0.7)
        }
    }
}
