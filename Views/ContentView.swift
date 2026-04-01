import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ScannerViewModel()
    
    var body: some View {
        VStack {
            // ========== КАРТИНКА (АКТИВНА) ==========
            Image("logo")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 130, height: 180)
                .padding(.top, 15)
                .scaleEffect(2.5)
                .shadow(color: .white.opacity(0.5), radius: 10, x: 0, y: 0)
            
            Spacer()
            
            // Анимированное содержимое
            ZStack {
                // Сетка принтеров (появляется/исчезает)
                if !viewModel.isLoading {
                    ScrollView {
                        Group {
                            switch viewModel.scanState {
                            case .scanning:
                                EmptyView()
                                
                            case .error(let message):
                                MessageView(text: message, type: .error)
                                
                            case .success(let printers):
                                if printers.isEmpty {
                                    MessageView(text: "Принтеры не найдены", type: .info)
                                } else {
                                    PrinterGridView(printers: printers)
                                }
                                
                            case .idle:
                                MessageView(text: "Нажмите кнопку для поиска принтеров", type: .info)
                            }
                        }
                    }
                    .padding(.top, -30)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.95)),
                        removal: .opacity.combined(with: .scale(scale: 0.95))
                    ))
                }
                
                // Загрузка (появляется/исчезает)
                if viewModel.isLoading {
                    LoadingView()
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 1.05)),
                            removal: .opacity
                        ))
                }
            }
            .animation(.easeInOut(duration: 0.4), value: viewModel.isLoading)
            .animation(.easeInOut(duration: 0.3), value: viewModel.scanState)
            
            Spacer()
            
            ScanButton(
                isScanning: viewModel.scanState.isScanning,
                action: {
                    viewModel.startScan()
                }
            )
            .padding(.bottom, 60)
            .padding(.horizontal, 20)
        }
        .background(
            RadialGradient(
                colors: [
                    Color(hex: "1a2a36"),
                    Color(hex: "121e28"),
                    Color(hex: "0a141c")
                ],
                center: .center,
                startRadius: 100,
                endRadius: 600
            )
        )
        .ignoresSafeArea()
        .onAppear {
            viewModel.checkPermissions()
        }
    }
}

struct MessageView: View {
    let text: String
    let type: MessageType
    
    enum MessageType {
        case info, error
        
        var color: Color {
            switch self {
            case .info: return Color.white.opacity(0.9)
            case .error: return Color.orange
            }
        }
    }
    
    var body: some View {
        Text(AttributedString(text))
            .font(.body)
            .foregroundColor(type.color)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 300)
            .padding(.horizontal, 20)
    }
}
