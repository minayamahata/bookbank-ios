import SwiftUI

struct BookshelfView: View {

    @EnvironmentObject var model: BookBankModel

    // 本の詳細モーダル用
    @State private var selectedEntry: PassbookEntry?

    var body: some View {
        ScrollView {

            // 4列グリッド
            let columns = [
                GridItem(.flexible(), spacing: 2),
                GridItem(.flexible(), spacing: 2),
                GridItem(.flexible(), spacing: 2),
                GridItem(.flexible(), spacing: 2)
            ]

            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(model.entries) { entry in
                    gridThumbnail(for: entry)
                }
            }
            .padding(.horizontal, 4)
            .padding(.top, 8)
        }

        // ★ NavigationStack は置かない（dismiss が確実に効く）
        .sheet(item: $selectedEntry) { entry in
            BookDetailView(entry: entry)
                .environmentObject(model)
        }
    }

    // MARK: - 本棚サムネイル

    @ViewBuilder
    private func gridThumbnail(for entry: PassbookEntry) -> some View {

        // 元の RakutenBook を取得
        let book = model.registeredBooks[entry.sourceIndex]
        let isFavorite = (book.isFavorite ?? false)
        let memoText = book.memo?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let hasMemo = !memoText.isEmpty

        ZStack(alignment: .bottomTrailing) {

            // 本のカバー画像
            gridBookThumbnail(from: entry.imageUrl)
                .clipped()
                .overlay(
                    // 下だけ黒のグラデーション
                    VStack {
                        Spacer()
                        LinearGradient(
                            colors: [
                                Color.black.opacity(0.0),
                                Color.black.opacity(0.20)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 22)
                    }
                )

            // メモ & ハートアイコン
            HStack(spacing: 4) {
                if hasMemo {
                    Image(systemName: "note.text")
                        .font(.caption2)
                        .foregroundColor(.yellow)
                }
                if isFavorite {
                    Image(systemName: "heart.fill")
                        .font(.caption)
                        .foregroundColor(.pink)
                }
            }
            .padding(4)
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(70.0 / 98.0, contentMode: .fit)
        .onTapGesture {
            // ★ ここでシートを開く
            selectedEntry = entry
        }
        .contextMenu {
            Button(role: .destructive) {
                model.delete(entry)
            } label: {
                Label("この本を削除", systemImage: "trash")
            }
        }
    }

    // MARK: - サムネイル画像

    @ViewBuilder
    private func gridBookThumbnail(from urlString: String?) -> some View {
        if let urlString,
           let url = URL(string: urlString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                case .failure:
                    placeholderThumbnail
                case .empty:
                    Color.gray.opacity(0.15)
                @unknown default:
                    placeholderThumbnail
                }
            }
        } else {
            placeholderThumbnail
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
