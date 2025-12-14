import SwiftUI

// 下タブの種類
enum MainTab {
    case home
    case passbook
    case bookshelf
    case portfolio
}

// MARK: - ルート画面（タブ付き）

struct ContentView: View {

    @EnvironmentObject var model: BookBankModel

    @State private var selectedTab: MainTab = .home
    @State private var isShowingSearch = false      // ＋ボタン用シート
    @State private var isShowingSettings = false    // 設定シート用

    // ▼ トースト用
    @State private var toastText: String? = nil
    @State private var showToast: Bool = false

    private var navigationTitle: String {
        switch selectedTab {
        case .home:      return "BookBank"
            
        case .passbook:  return "通帳"
        case .bookshelf: return "本棚"
        case .portfolio: return "ポートフォリオ"
        }
    }

    /// 入金トーストを表示する（例：+¥780）
    private func showDepositToast(amount: Int) {
        let text = "+¥\(amount)"
        toastText = text

        withAnimation(.easeOut(duration: 0.2)) {
            showToast = true
        }

        // 1.2秒後に自動で非表示
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.easeIn(duration: 0.2)) {
                showToast = false
            }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {

                // ▼ 各タブの中身
                Group {
                    switch selectedTab {
                    case .home:
                        HomeView(
                            openSearch: { isShowingSearch = true },
                            openPassbookTab: { selectedTab = .passbook }
                        )
                        .environmentObject(model)

                    case .passbook:
                        PassbookView()
                            .environmentObject(model)

                    case .bookshelf:
                        BookshelfView()
                            .environmentObject(model)

                    case .portfolio:
                        PortfolioView()
                            .environmentObject(model)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                // ▼ 一番下にタブバー
                BottomTabBar(
                    selectedTab: $selectedTab,
                    addAction: { isShowingSearch = true }
                )

                // ▼ トーストを上に重ねる
                if showToast, let text = toastText {
                    FloatingToastView(text: text)
                        .padding(.bottom, 100)      // タブの少し上あたり
                        .transition(.opacity)
                        .zIndex(2)
                        .allowsHitTesting(false)
                }
            }
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            // 右上ギア（設定）
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isShowingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
            // 本検索シート
            .sheet(isPresented: $isShowingSearch) {
                NavigationStack {
                    SearchView()
                        .environmentObject(model)
                }
            }
            // 設定シート
            .sheet(isPresented: $isShowingSettings) {
                NavigationStack {
                    SettingsView()
                }
            }
            // ★ BookBankModel 側で最後に入金された金額が変わったらトーストを出す
            .onChange(of: model.lastDepositAmount) { newValue in
                guard let amount = newValue else { return }
                showDepositToast(amount: amount)
            }
        }
    }
}

// MARK: - ホーム画面

struct HomeView: View {

    @EnvironmentObject var model: BookBankModel
    var openSearch: () -> Void          // 「本を追加する」ボタン用
    var openPassbookTab: () -> Void     // 「通帳を見る」ボタン用

    // 最近の入金履歴（最新8件）
    private var recentBooks: [RakutenBook] {
        Array(model.registeredBooks.suffix(8).reversed())
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                // サマリーカード
                BalanceCard(
                    totalAmount: model.totalAmount,
                    bookCount: model.registeredBooks.count
                )

                // ボタン
                HStack(spacing: 16) {
                    Button("本を追加する") {
                        openSearch()
                    }
                    .buttonStyle(.borderedProminent)

                    Button("通帳を見る") {
                        openPassbookTab()
                    }
                    .buttonStyle(.bordered)
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 8)

                // 最近の入金履歴
                VStack(alignment: .leading, spacing: 16) {

                    Text("最近の入金履歴")
                        .font(.headline)
                        .padding(.horizontal)

                    if recentBooks.isEmpty {
                        Text("まだ登録された本がありません")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                    } else {
                        VStack(alignment: .leading, spacing: 16) {
                            ForEach(recentBooks) { book in
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(book.title)
                                            .font(.body)

                                        if let author = book.author, !author.isEmpty {
                                            Text(author)
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }

                                    Spacer()

                                    Text("+¥\(book.price)")
                                        .font(.caption)
                                        .foregroundColor(.green)
                                }
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.black.opacity(0.08), lineWidth: 1)
                                )
                                .padding(.horizontal)
                            }
                        }
                    }
                }

                Spacer(minLength: 40)
            }
            .padding(.top, 4)
        }
    }
}

// MARK: - サマリーカード

struct BalanceCard: View {
    let totalAmount: Int
    let bookCount: Int

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy.MM.dd"
        return f.string(from: Date())
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {

            Text("\(dateString) 現在")
                .font(.caption2)
                .foregroundColor(.secondary)
                .padding(.top, 8)
                .padding(.trailing, 12)

            VStack(alignment: .leading, spacing: 0) {

                Text("読書銀行")
                    .font(.caption)
                    .foregroundColor(.primary)

                Text("口座残高")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
                    .padding(.top, 36)

                HStack(alignment: .firstTextBaseline, spacing: 1) {
                    Text("¥")
                        .font(.system(size: 20, weight: .semibold))

                    Text("\(totalAmount)")
                        .font(.system(size: 30, weight: .bold))
                        .padding(.top, 6)
                }
                .padding(.top, 2)

                Text("累計 \(bookCount) 冊")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
                    .padding(.top, 36)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 8)
        }
        .padding(28)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.secondarySystemBackground))
                .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 3)
        )
        .padding(.horizontal)
        .padding(.top, 4)
    }
}

// MARK: - 下部タブバー

struct BottomTabBar: View {

    @Binding var selectedTab: MainTab
    var addAction: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            
            // 1. 元々ここにあった Rectangle は削除！
            
            // 2. タブアイコン（変更なし）
            HStack {
                TabItem(
                    icon: "house",
                    title: "ホーム",
                    isSelected: selectedTab == .home
                ) {
                    selectedTab = .home
                }
                
                Spacer()
                
                TabItem(
                    icon: "banknote",
                    title: "通帳",
                    isSelected: selectedTab == .passbook
                ) {
                    selectedTab = .passbook
                }
                
                Spacer()
                    .frame(width: 72)
                
                TabItem(
                    icon: "books.vertical",
                    title: "本棚",
                    isSelected: selectedTab == .bookshelf
                ) {
                    selectedTab = .bookshelf
                }
                
                Spacer()
                
                TabItem(
                    icon: "chart.pie",
                    title: "ポートフォリオ",
                    isSelected: selectedTab == .portfolio
                ) {
                    selectedTab = .portfolio
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 4) // アイコンの位置調整
            
            // 3. ＋ボタン（変更なし）
            Button(action: addAction) {
                Image(systemName: "plus")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 54, height: 54)
                    .background(
                        Circle().fill(Color.blue)
                    )
            }
            .shadow(color: .black.opacity(0.12), radius: 4, y: 2)
            .offset(y: -20)
        }
        // ▼▼▼ ここが修正ポイント ▼▼▼
        .frame(height: 40) // バーの高さをここで固定
        .background(
            Color(.systemBackground)
                .ignoresSafeArea(edges: .bottom) // 背景色だけを Safe Area 無視して下へ伸ばす
        )
        .overlay(Divider(), alignment: .top) // 線を上に乗せる
    }
}

// MARK: - タブアイテム

struct TabItem: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 19))

                Text(title)
                    .font(.system(size: 9))
            }
            .foregroundColor(isSelected ? .primary : .secondary)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    ContentView()
        .environmentObject(BookBankModel())
}
