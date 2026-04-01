import Foundation
import SwiftUI
import Combine

class ScannerViewModel: ObservableObject {
    @Published var scanState: ScanState = .idle
    @Published var isLoading = false  // ← добавили для анимации
    
    private let networkService = NetworkService.shared
    private let permissionService = PermissionService.shared
    
    func startScan() {
        // Анимация: показываем загрузку
        withAnimation(.easeInOut(duration: 0.3)) {
            isLoading = true
        }
        
        // Немного задержки для плавности анимации
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.scanState = .scanning
        }
        
        networkService.scanForPrinters { [weak self] printers in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                if printers.isEmpty {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        self.scanState = .error("Принтеры не найдены")
                        self.isLoading = false
                    }
                } else {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        self.scanState = .success(printers.sorted { $0.lastOctet < $1.lastOctet })
                        self.isLoading = false
                    }
                }
            }
        }
    }
    
    func reset() {
        withAnimation(.easeInOut(duration: 0.3)) {
            scanState = .idle
            isLoading = false
        }
    }
    
    func checkPermissions() {
        // Не показываем ошибку, просто логируем
        permissionService.checkLocalNetworkPermission { hasPermission in
            print("Доступ к локальной сети: \(hasPermission)")
        }
    }
}
