import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack {
            // 背景色（お好みで）
            Color(.systemBackground)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                // ロゴ代わりのアイコン
                Image(systemName: "book.closed.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.blue)

                // アプリ名
                Text("BookBank")
                    .font(.system(size: 24, weight: .bold))

                // サブコピー（お好みで）
                Text("本を読む人だけの読書銀行")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
    }
}

#Preview {
    SplashView()
}
