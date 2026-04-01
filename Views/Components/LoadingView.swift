import SwiftUI
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

struct LoadingView: View {
    @State private var rotation: Double = 0
    
    var body: some View {
        VStack(spacing: 20) {
            // Отступ сверху
            Spacer()
                .frame(height: 120)
            
            // Анимированный индикатор
            ZStack {
                Circle()
                    .stroke(Color(hex: "D4AF37").opacity(0.2), lineWidth: 4)
                    .frame(width: 60, height: 60)
                
                Circle()
                    .trim(from: 0, to: 0.7)
                    .stroke(Color(hex: "D4AF37"), lineWidth: 4)
                    .frame(width: 60, height: 60)
                    .rotationEffect(.degrees(rotation))
                    .animation(
                        Animation.linear(duration: 1).repeatForever(autoreverses: false),
                        value: rotation
                    )
            }
            .onAppear {
                rotation = 360
            }
            
            Text("Сканирование сети...")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(Color.white.opacity(0.8))
            
            Spacer()
        }
        .frame(maxWidth: .infinity, minHeight: 300)
    }
}
