import SwiftUI

/// 「+¥780」みたいなテキストが、ふわっと上に浮いて消えるトースト
struct FloatingToastView: View {

    let text: String

    @State private var yOffset: CGFloat = 0
    @State private var opacity: Double = 0

    var body: some View {
        Text(text)
            .font(.system(size: 18, weight: .semibold))
            .foregroundColor(.green)         // ★ 通帳と同じ緑色
            .offset(y: yOffset)
            .opacity(opacity)
            .onAppear {
                // ▼ 初期状態（少し下 & 透明）
                yOffset = 16
                opacity = 0

                // ▼ 上に浮きながら出現
                withAnimation(.easeOut(duration: 0.5)) {
                    yOffset = -10
                    opacity = 1
                }

                // ▼ 少し待ってから、さらに上に昇りつつ消える
                withAnimation(.easeIn(duration: 0.6).delay(0.5)) {
                    yOffset = -40
                    opacity = 0
                }
            }
    }
}

#Preview {
    ZStack {
        Color.gray.opacity(0.2).ignoresSafeArea()
        FloatingToastView(text: "+¥780")
            .padding(.bottom, 120)
    }
}
