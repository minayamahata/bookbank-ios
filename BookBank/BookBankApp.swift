import SwiftUI

@main
struct BookBankApp: App {

    @StateObject private var model = BookBankModel()

    // 起動時だけ表示するスプラッシュフラグ
    @State private var showSplash: Bool = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                // メインのコンテンツ
                ContentView()
                    .environmentObject(model)

                // 起動直後だけ重ねるスプラッシュ
                if showSplash {
                    SplashView()
                        .transition(.opacity)
                        .zIndex(1)   // 必ず一番上に表示
                }
            }
            .onAppear {
                // 擬似ローディング時間（必要に応じて秒数調整してOK）
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation(.easeOut(duration: 1.4)) {
                        showSplash = false
                    }
                }
            }
        }
    }
}
