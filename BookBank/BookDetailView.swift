import SwiftUI

struct BookDetailView: View {

    @EnvironmentObject var model: BookBankModel
    @Environment(\.dismiss) private var dismiss

    let entry: PassbookEntry

    @State private var memoText: String
    @State private var isFavorite: Bool

    // ★ TextEditor のフォーカス管理用
    @FocusState private var isMemoFocused: Bool

    init(entry: PassbookEntry) {
        self.entry = entry
        _memoText = State(initialValue: "")
        _isFavorite = State(initialValue: false)
    }

    var body: some View {
        VStack(spacing: 16) {

            // 上部バー：左に✗、右にハート
            HStack {
                Button {
                    saveAndClose()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primary)
                }

                Spacer()

                Button {
                    isFavorite.toggle()
                } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(isFavorite ? .pink : .secondary)
                }
            }
            .padding(.horizontal)
            .padding(.top, 12)

            // 本の情報
            HStack(alignment: .top, spacing: 12) {
                detailThumbnail(from: entry.imageUrl, width: 70, height: 98)

                VStack(alignment: .leading, spacing: 6) {
                    Text(entry.title)
                        .font(.headline)
                        .lineLimit(3)

                    if !entry.author.isEmpty {
                        Text(entry.author)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }

                    Text("¥\(entry.price)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                        .padding(.top, 4)
                }

                Spacer()
            }
            .padding(.horizontal)

            // メモ入力（タイトル非表示 / プレースホルダー表示）
            VStack(alignment: .leading, spacing: 8) {
                ZStack(alignment: .topLeading) {

                    // 枠と背景
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.4), lineWidth: 1) // 1px ボーダー
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.gray.opacity(0.05))
                        )

                    TextEditor(text: $memoText)
                        .padding(8)
                        .font(.footnote)
                        .foregroundColor(.primary)
                        .opacity(memoText.isEmpty ? 0.85 : 1.0)
                        .focused($isMemoFocused)   // ★ フォーカス状態と連動

                    if memoText.isEmpty {
                        Text("メモを入力できます")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                    }
                }
                .frame(minHeight: 120)
            }
            .padding(.horizontal)

            Spacer()
        }
        // ★ 画面が表示されたときにモデルから状態を読み込む
        .onAppear {
            loadStateFromModel()
        }
        // ★ モーダルが閉じられるタイミング（×ボタン以外：スワイプ閉じなど）でも保存
        .onDisappear {
            withAnimation(.none) {
                saveToModel()
            }
        }
        // ★ 背景をタップしたらキーボードを閉じる
        .background(
            VStack { Spacer() }   // ← 上部にタップ領域が来ない
                .contentShape(Rectangle())
                .onTapGesture {
                    if isMemoFocused { isMemoFocused = false }
                }
        )
    }

    // MARK: - Model との同期

    private func loadStateFromModel() {
        guard model.registeredBooks.indices.contains(entry.sourceIndex) else { return }
        let book = model.registeredBooks[entry.sourceIndex]

        memoText = book.memo ?? ""
        isFavorite = book.isFavorite ?? false
    }

    /// モデルに保存だけする（dismiss はしない）
    private func saveToModel() {
        guard model.registeredBooks.indices.contains(entry.sourceIndex) else { return }

        model.registeredBooks[entry.sourceIndex].memo =
            memoText.trimmingCharacters(in: .whitespacesAndNewlines)
        model.registeredBooks[entry.sourceIndex].isFavorite = isFavorite
    }

    /// 保存してモーダルを閉じる（✗ボタン用）
    private func saveAndClose() {
        saveToModel()
        dismiss()
    }

    // MARK: - サムネイル（詳細用）

    @ViewBuilder
    private func detailThumbnail(from urlString: String?, width: CGFloat, height: CGFloat) -> some View {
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
        BookDetailView(
            entry: PassbookEntry(
                sourceIndex: 0,
                title: "サンプルタイトル",
                author: "著者名",
                price: 1500,
                imageUrl: nil
            )
        )
        .environmentObject(BookBankModel())
    }
}
