import SwiftUI

struct SearchView: View {

    @EnvironmentObject var model: BookBankModel

    @State private var query: String = ""
    @State private var books: [RakutenBook] = []
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?

    @State private var page: Int = 1
    @State private var hasMore: Bool = true
    @State private var excludeRegistered: Bool = false

    @FocusState private var isSearchFieldFocused: Bool

    var body: some View {
        VStack(spacing: 0) {

            // MARK: - 固定ヘッダー（左右パディング 30）
            VStack(alignment: .leading, spacing: 16) {

                // ▼ Spotlight風 検索バー
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                        .font(.system(size: 15, weight: .medium))

                    TextField("タイトル または 著者名", text: $query)
                        .textInputAutocapitalization(.none)
                        .disableAutocorrection(true)
                        .focused($isSearchFieldFocused)
                        .submitLabel(.search)
                        .onSubmit {
                            isSearchFieldFocused = false
                            Task { await search(reset: true) }
                        }

                    if !query.isEmpty {
                        Button {
                            query = ""
                            books = []
                            errorMessage = nil
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.secondary.opacity(0.8))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color(.systemGray5))
                )
                .padding(.top, 30)

                // ▼ 検索ボタン ＋ 未登録のみを表示（2カラム）
                HStack(alignment: .center, spacing: 12) {

                    Button("検索する") {
                        isSearchFieldFocused = false
                        Task { await search(reset: true) }
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    CheckboxView(isOn: $excludeRegistered, label: "未登録のみを表示")
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .padding(.bottom, 12)   // 線との距離を確保

                // ▼ ローディング / エラーも固定側に表示
                if isLoading {
                    HStack {
                        Spacer()
                        ProgressView()
                        Spacer()
                    }
                    .padding(.top, 4)
                }

                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                }

            }
            .padding(.horizontal, 30)   // ★ 固定ヘッダーは左右 30px

            // MARK: - 100vw の境界線（固定）
            Rectangle()
                .frame(height: 0.5)
                .foregroundColor(Color.secondary.opacity(0.3))
                .frame(maxWidth: .infinity)
                .ignoresSafeArea(edges: .horizontal)

            // MARK: - 検索結果リスト（左右パディング 16）
            List {
                ForEach(filteredBooks) { book in
                    let isRegistered = model.registeredBooks.contains { $0.id == book.id }

                    SearchResultRow(
                        book: book,
                        isRegistered: isRegistered,
                        onRegister: {
                            if !isRegistered {
                                model.register(book)
                            }
                        }
                    )
                    .listRowInsets(
                        EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
                    )
                    .listRowSeparator(.hidden)
                }

                if hasMore && !books.isEmpty {
                    moreButton
                }
            }
            .listStyle(.plain)
            .scrollIndicators(.hidden)
            .padding(.horizontal, 16)  // ★ リスト部分は左右 16px
            .padding(.top, 4)          // 線から少しだけ離す
            .padding(.bottom, -8)

            Spacer(minLength: 0)
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - フィルタ（未登録のみ）
    private var filteredBooks: [RakutenBook] {
        if excludeRegistered {
            return books.filter { book in
                !model.registeredBooks.contains { $0.id == book.id }
            }
        }
        return books
    }

    // MARK: - 続きを読み込むボタン
    private var moreButton: some View {
        HStack {
            Spacer()
            Button {
                Task { await loadMore() }
            } label: {
                if isLoading {
                    ProgressView()
                } else {
                    Text("続きを読み込む")
                        .font(.footnote)
                }
            }
            Spacer()
        }
        .listRowSeparator(.hidden)
    }

    // MARK: - 楽天ブックス検索
    @MainActor
    private func search(reset: Bool) async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            errorMessage = "キーワードを入力してください"
            books = []
            return
        }

        if reset {
            page = 1
            hasMore = true
            books = []
        }

        guard hasMore else { return }

        isLoading = true
        errorMessage = nil

        do {
            let results = try await RakutenBookAPI.searchBooks(
                keyword: trimmed,
                applicationId: "1011909627413951348",
                page: page
            )

            books.append(contentsOf: results)

            if results.count < 30 {
                hasMore = false
            } else {
                page += 1
            }

        } catch {
            print("検索エラー:", error)
            errorMessage = "検索に失敗しました"
            hasMore = false
        }

        isLoading = false
    }

    @MainActor
    private func loadMore() async {
        await search(reset: false)
    }
}

// MARK: - 1行分の結果 + ローカルトースト

struct SearchResultRow: View {

    let book: RakutenBook
    let isRegistered: Bool
    let onRegister: () -> Void

    @State private var showToast: Bool = false

    var body: some View {
        VStack(spacing: 0) {

            HStack(alignment: .top, spacing: 12) {

                // ▼ 文庫っぽい縦長サムネイル
                if let urlString = book.imageUrl,
                   let url = URL(string: urlString) {

                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        default:
                            Color.gray.opacity(0.2)
                        }
                    }
                    .frame(width: 64, height: 90)
                    .clipped()

                } else {
                    Color.gray.opacity(0.1)
                        .frame(width: 64, height: 90)
                        .cornerRadius(4)
                }

                // ▼ 右側：左カラム（タイトル＋著者＋金額）＋ 右カラム（追加ボタン＋トースト）
                HStack(alignment: .top) {

                    VStack(alignment: .leading, spacing: 4) {

                        Text(book.title)
                            .font(.system(size: 16))
                            .lineLimit(2)
                            .alignmentGuide(.top) { d in d[.top] }

                        if let author = book.author, !author.isEmpty {
                            Text(author)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        Text("¥\(book.price)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    // ▼ ボタンの「ちょうど上」にトーストを重ねる
                    ZStack(alignment: .bottom) {

                        Button(isRegistered ? "追加済み" : "追加") {
                            guard !isRegistered else { return }
                            onRegister()
                            showLocalToast()
                        }
                        .font(.caption)
                        .buttonStyle(.bordered)
                        .disabled(isRegistered)

                        if showToast {
                            FloatingToastView(text: "+¥\(book.price)")
                                .offset(y: -28)   // ← ボタンの上に少し離して表示
                                .allowsHitTesting(false)
                        }
                    }
                }
                .padding(.vertical, 0)
            }
            .padding(.vertical, 10)
            .padding(.trailing, 0)

            // ▼ 下線（行幅いっぱい）
            Rectangle()
                .frame(height: 0.5)
                .foregroundColor(Color.secondary.opacity(0.25))
        }
    }

    private func showLocalToast() {
        withAnimation(.easeOut(duration: 0.2)) {
            showToast = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.easeIn(duration: 0.2)) {
                showToast = false
            }
        }
    }
}


// MARK: - チェックボックスUI

struct CheckboxView: View {
    @Binding var isOn: Bool
    var label: String

    var body: some View {
        Button(action: { isOn.toggle() }) {
            HStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.secondary, lineWidth: 1.2)
                        .frame(width: 20, height: 20)

                    if isOn {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.blue)
                    }
                }

                Text(label)
                    .foregroundColor(.primary)
                    .font(.subheadline)
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        SearchView()
            .environmentObject(BookBankModel())
    }
}
