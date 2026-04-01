import SwiftUI

struct BlurredScrollView<Content: View>: View {
    let content: Content
    let topBlurHeight: CGFloat      // высота верхнего размытия
    let bottomBlurHeight: CGFloat   // высота нижнего размытия
    let topBlurOffset: CGFloat      // смещение верхнего размытия (отступ сверху)
    let bottomBlurOffset: CGFloat   // смещение нижнего размытия (отступ снизу)
    
    init(
        topBlurHeight: CGFloat = 30,
        bottomBlurHeight: CGFloat = 30,
        topBlurOffset: CGFloat = 0,
        bottomBlurOffset: CGFloat = 0,
        @ViewBuilder content: () -> Content
    ) {
        self.topBlurHeight = topBlurHeight
        self.bottomBlurHeight = bottomBlurHeight
        self.topBlurOffset = topBlurOffset
        self.bottomBlurOffset = bottomBlurOffset
        self.content = content()
    }
    
    var body: some View {
        ScrollView {
            content
                .padding(.top, topBlurOffset)     // отступ сверху перед размытием
                .padding(.bottom, bottomBlurOffset) // отступ снизу после размытия
        }
        .mask(
            VStack(spacing: 0) {
                // Верхнее размытие (начинается с отступом)
                Rectangle()
                    .fill(Color.black)
                    .frame(height: topBlurOffset)
                    .opacity(0)
                
                LinearGradient(
                    gradient: Gradient(colors: [Color.clear, Color.black]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: topBlurHeight)
                
                Rectangle()
                    .fill(Color.black)
                
                LinearGradient(
                    gradient: Gradient(colors: [Color.black, Color.clear]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: bottomBlurHeight)
                
                // Нижнее размытие (заканчивается с отступом)
                Rectangle()
                    .fill(Color.black)
                    .frame(height: bottomBlurOffset)
                    .opacity(0)
            }
        )
    }
}
