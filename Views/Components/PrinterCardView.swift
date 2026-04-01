import SwiftUI

struct PrinterCardView: View {
    let printer: Printer
    @State private var isGlowing = false
    @State private var showCopiedToast = false
    @State private var isLongPressing = false  // ← для индикации зажатия
    @State private var pressProgress: CGFloat = 0  // ← прогресс зажатия
    
    
    var body: some View {
        VStack(spacing: 8) {
            Image("CFprint")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 32, height: 32)
                .scaleEffect(3)
                .font(.system(size: 28))
                .foregroundColor(Color(hex: "D4AF37"))
                .scaleEffect(isGlowing ? 1.05 : (isLongPressing ? 0.95 : 1.0))
                .animation(.easeInOut(duration: 0.1), value: isLongPressing)
                .padding(30)
            
            Text(printer.name)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                
            
            Text(printer.ip)
                .font(.system(size: 11))
                .foregroundColor(Color.white.opacity(0.7))
        }
        .frame(width: 165, height: 170)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(hex: "0f1a22"))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(hex: "D4AF37"), lineWidth: isGlowing ? 2.5 : 1.2)
                )
                .shadow(
                    color: isGlowing ?
                        Color(hex: "D4AF37").opacity(0.8) :
                        Color(hex: "D4AF37").opacity(0.25),
                    radius: isGlowing ? 15 : 6,
                    x: 0,
                    y: 0
                )
        )
        .overlay(
            Group {
                if showCopiedToast {
                    Text("IP скопирован")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Color(hex: "D4AF37"))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(Color(hex: "0f1a22"))
                                .overlay(
                                    Capsule()
                                        .stroke(Color(hex: "D4AF37"), lineWidth: 1)
                                )
                        )
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .offset(y: 55)
                }
            }
        )
        // Короткое нажатие - открыть браузер
        .onTapGesture {
            openBrowser()
        }
        // Долгое нажатие - копировать IP (с минимальным смещением, чтобы не мешать прокрутке)
        .onLongPressGesture(minimumDuration: 0.5, maximumDistance: 50) {
            copyIPAddress()
        }
        .onChange(of: showCopiedToast) { newValue in
            if newValue {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation {
                        showCopiedToast = false
                    }
                }
            }
        }
    }
    
    private func openBrowser() {
        withAnimation(.easeInOut(duration: 0.15)) {
            isGlowing = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.easeOut(duration: 0.2)) {
                isGlowing = false
            }
        }
        
        if let url = printer.url {
            UIApplication.shared.open(url)
        }
    }
    
    private func copyIPAddress() {
        UIPasteboard.general.string = printer.ip
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            showCopiedToast = true
        }
        
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        
        withAnimation(.easeInOut(duration: 0.2)) {
            isGlowing = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeOut(duration: 0.2)) {
                isGlowing = false
            }
        }
        
        print("IP скопирован: \(printer.ip)")
    }
}
