import SwiftUI

struct SettingsView: View {

    @Environment(\.dismiss) private var dismiss

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "-"
    }

    private var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "-"
    }

    var body: some View {
        List {
            Section("表示・挙動") {
                // そのうちテーマ設定などを入れる想定
                Label("テーマ（今後追加予定）", systemImage: "paintpalette")
                    .foregroundColor(.secondary)
            }

            Section("アプリ情報") {
                HStack {
                    Text("バージョン")
                    Spacer()
                    Text("\(appVersion) (\(buildNumber))")
                        .foregroundColor(.secondary)
                }

                NavigationLink {
                    Text("ここに利用規約へのリンクや本文を入れます。")
                        .padding()
                } label: {
                    Text("利用規約")
                }

                NavigationLink {
                    Text("ここにプライバシーポリシーへのリンクや本文を入れます。")
                        .padding()
                } label: {
                    Text("プライバシーポリシー")
                }
            }
        }
        .navigationTitle("設定")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("閉じる") {
                    dismiss()
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
