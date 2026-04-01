import Foundation

struct Printer: Identifiable, Hashable {
    let id = UUID()
    let ip: String
    let name: String
    
    var url: URL? {
        URL(string: "http://\(ip):5010")
    }
    
    var lastOctet: Int {
        Int(ip.split(separator: ".").last ?? "0") ?? 0
    }
}

// Добавляем Equatable
enum ScanState: Equatable {
    case idle
    case scanning
    case success([Printer])
    case error(String)
    
    var isScanning: Bool {
        if case .scanning = self { return true }
        return false
    }
    
    var printers: [Printer] {
        if case .success(let printers) = self { return printers }
        return []
    }
    
    var errorMessage: String? {
        if case .error(let message) = self { return message }
        return nil
    }
    
    // Реализуем Equatable
    static func == (lhs: ScanState, rhs: ScanState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle):
            return true
        case (.scanning, .scanning):
            return true
        case (.success(let lPrinters), .success(let rPrinters)):
            return lPrinters.map { $0.id } == rPrinters.map { $0.id }
        case (.error(let lMessage), .error(let rMessage)):
            return lMessage == rMessage
        default:
            return false
        }
    }
}
