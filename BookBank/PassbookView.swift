import SwiftUI

struct PassbookView: View {

    @EnvironmentObject var model: BookBankModel

    // 本の詳細モーダル用
    @State private var selectedEntry: PassbookEntry?

    // ポートフォリオ（グラフ）用
    @State private var isShowingPortfolio = false

    var body: some View {

        Group {
            if model.entries.isEmpty {
                // まだ本がないとき：ScrollView でメッセージだけ
                ScrollView {
                    VStack(spacing: 8) {
                        Text("まだ本が登録されていません")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text("検索から本を追加すると、ここに入金履歴が並びます。")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .top)
                    .padding(.top, 40)
                    .padding(.horizontal, 20)
                }

            } else {
                // ★ 通帳リスト：フル幅のプレーン List
                List {
                    ForEach(Array(model.entries.enumerated()), id: \.element.id) { index, entry in
                        passbookRow(entry: entry, isFirst: index == 0)
                    }
                }
                .listStyle(.plain)                         // 角丸カードスタイルを使わない
                .scrollContentBackground(.hidden)          // List 固有の白背景を消す
                .background(Color(.systemBackground))      // 他画面と同じベースカラー
            }
        }
        .padding(.top, 8)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    isShowingPortfolio = true
                } label: {
                    Image(systemName: "chart.pie.fill")
                }
            }
        }
        // ナビバーの背景はさわらない → ほかのページと同じ「透過＋白グラデ」

        .sheet(isPresented: $isShowingPortfolio) {
            NavigationStack {
                PortfolioView()
                    .environmentObject(model)
            }
        }
        .sheet(item: $selectedEntry) { entry in
            NavigationStack {
                BookDetailView(entry: entry)
                    .environmentObject(model)
            }
        }
    }

    // MARK: - 1行分のレイアウト

    @ViewBuilder
    private func passbookRow(entry: PassbookEntry, isFirst: Bool) -> some View {
        VStack(spacing: 0) {

            // 2行目以降の行の上に水平線
            if !isFirst {
                Divider()
                    .padding(.leading, 60)
            }

            HStack(alignment: .top, spacing: 12) {

                // 左：サムネ
                bookThumbnail(from: entry.imageUrl, width: 48, height: 68)

                // 中：タイトル＆著者
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.title)
                        .font(.subheadline)
                        .lineLimit(2)

                    if !entry.author.isEmpty {
                        Text(entry.author)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                // 右：金額
                Text("+¥\(entry.price)")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.green)
                    .padding(.top, 2)
            }
            .padding(.vertical, 8)
            .contentShape(Rectangle())
            .onTapGesture {
                selectedEntry = entry
            }
        }
        // ★ スワイプ削除（ここはそのまま）
        .swipeActions {
            Button(role: .destructive) {
                model.delete(entry)
            } label: {
                Label("削除", systemImage: "trash")
            }
        }
        // 行の左右の余白＆デフォ区切り線を調整
        .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)   // 行の背景も角丸カードにしない
    }

    // MARK: - サムネ

    @ViewBuilder
    private func bookThumbnail(from urlString: String?, width: CGFloat, height: CGFloat) -> some View {
        if let urlString,
           let url = URL(string: urlString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    placeholderThumbnail
                case .empty:
                    Color.gray.opacity(0.15)
                @unknown default:
                    placeholderThumbnail
                }
            }
            .frame(width: width, height: height)
            .clipped()
        } else {
            placeholderThumbnail
                .frame(width: width, height: height)
        }
    }

    private var placeholderThumbnail: some View {
        Color.gray.opacity(0.1)
            .overlay(
                Image(systemName: "book.closed")
                    .imageScale(.small)
                    .foregroundColor(.secondary)
            )
    }
}

#Preview {
    NavigationStack {
        PassbookView()
            .environmentObject(BookBankModel())
    }
}
