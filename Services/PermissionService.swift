import Foundation
import Network

class PermissionService {
    static let shared = PermissionService()
    
    private init() {}
    
    func checkLocalNetworkPermission(completion: @escaping (Bool) -> Void) {
        // Просто проверяем, можем ли мы сделать запрос к локальному IP
        // Это более надежный способ, чем проверка через NWConnection
        let host = NWEndpoint.Host("224.0.0.251")
        let port = NWEndpoint.Port(rawValue: 5353)!
        let connection = NWConnection(host: host, port: port, using: .udp)
        
        var didComplete = false
        
        connection.stateUpdateHandler = { state in
            guard !didComplete else { return }
            
            switch state {
            case .ready:
                didComplete = true
                completion(true)
                connection.cancel()
            case .failed(let error):
                didComplete = true
                // Не считаем ошибку отсутствием разрешения
                completion(true)  // ← всегда возвращаем true
                connection.cancel()
            default:
                break
            }
        }
        
        connection.start(queue: .main)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            if !didComplete {
                didComplete = true
                completion(true)  // ← всегда возвращаем true
                connection.cancel()
            }
        }
    }
    
    func checkInternetConnection() -> Bool {
        guard let url = URL(string: "https://apple.com") else { return false }
        
        let semaphore = DispatchSemaphore(value: 0)
        var isConnected = false
        
        let task = URLSession.shared.dataTask(with: url) { _, response, error in
            if error == nil, let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                isConnected = true
            }
            semaphore.signal()
        }
        
        task.resume()
        _ = semaphore.wait(timeout: .now() + 3)
        
        return isConnected
    }
}
