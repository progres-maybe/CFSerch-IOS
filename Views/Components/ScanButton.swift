import SwiftUI

struct ScanButton: View {
    let isScanning: Bool
    let action: () -> Void
    
    @State private var isPressed = false
    @State private var showProgress = false
    
    var body: some View {
        Button(action: {
            let generator = UIImpactFeedbackGenerator(style: .medium)
               generator.impactOccurred()
            // Плавно переключаем состояние
            withAnimation(.easeInOut(duration: 0.3)) {
                showProgress = true
            }
            action()
        }) {
            HStack(spacing: 10) {

                // Анимированный текст
                Text(isScanning || showProgress ? "Поиск..." : "Начать поиск")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "D4AF37"))
                    .animation(.easeInOut(duration: 0.3), value: isScanning || showProgress)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .fill(Color(hex: "0f1a22"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 25)
                            .stroke(Color(hex: "D4AF37"), lineWidth: 1.5)
                    )
                    .shadow(
                        color: isPressed ?
                            Color(hex: "D4AF37").opacity(0.9) :
                            Color(hex: "D4AF37").opacity(0.3),
                        radius: isPressed ? 15 : 5,
                        x: 0,
                        y: 0
                    )
            )
            .scaleEffect(isPressed ? 0.97 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
        }
        .disabled(isScanning)
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isPressed = false
                    }
                }
        )
        .onChange(of: isScanning) { newValue in
            if !newValue {
                // Возвращаемся в исходное состояние
                withAnimation(.easeInOut(duration: 0.3)) {
                    showProgress = false
                }
            }
        }
    }
}
