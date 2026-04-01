import Foundation
import Network
import SystemConfiguration

class NetworkService {
    static let shared = NetworkService()
    
    private let port: Int = 5010
    private let timeout: TimeInterval = 0.3
    
    private init() {}
    
    func scanForPrinters(completion: @escaping ([Printer]) -> Void) {
        print("🔍 Начинаем сканирование...")
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            // Получаем диапазон IP для маски /23
            let ips = self.getSubnetRange()
            print("📡 Сканируется IP: \(ips.count) адресов")
            
            let openIPs = self.checkPorts(ips: ips)
            print("✅ Открыто портов: \(openIPs.count)")
            
            if openIPs.isEmpty {
                DispatchQueue.main.async {
                    completion([])
                }
                return
            }
            
            let printers = self.checkHTTP(ips: openIPs)
            print("🖨️ Найдено принтеров: \(printers.count)")
            
            DispatchQueue.main.async {
                completion(printers)
            }
        }
    }
    
    // MARK: - Получение диапазона /23
    private func getSubnetRange() -> [String] {
        let currentIP = getCurrentIP()
        print("📱 Текущий IP: \(currentIP)")
        
        let octets = currentIP.split(separator: ".").compactMap { Int($0) }
        guard octets.count == 4 else {
            return getFallbackRange()
        }
        
        let firstOctet = octets[0]
        let secondOctet = octets[1]
        let thirdOctet = octets[2]
        
        let startThird = (thirdOctet / 2) * 2
        let endThird = startThird + 1
        
        var ips: [String] = []
        for third in [startThird, endThird] {
            for fourth in 1...254 {
                ips.append("\(firstOctet).\(secondOctet).\(third).\(fourth)")
            }
        }
        
        return ips
    }
    
    // MARK: - Получение текущего IP устройства
    private func getCurrentIP() -> String {
        var address: String = "192.168.0.1"
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        
        guard getifaddrs(&ifaddr) == 0 else { return address }
        defer { freeifaddrs(ifaddr) }
        
        var ptr = ifaddr
        while ptr != nil {
            defer { ptr = ptr?.pointee.ifa_next }
            
            guard let interface = ptr?.pointee else { continue }
            let name = String(cString: interface.ifa_name)
            
            guard name == "en0" else { continue }
            
            var addr = interface.ifa_addr.pointee
            guard addr.sa_family == UInt8(AF_INET) else { continue }
            
            var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            if getnameinfo(&addr, socklen_t(addr.sa_len), &hostname, socklen_t(hostname.count), nil, 0, NI_NUMERICHOST) == 0 {
                address = String(cString: hostname)
                break
            }
        }
        
        return address
    }
    
    // MARK: - Запасной диапазон
    private func getFallbackRange() -> [String] {
        print("⚠️ Используется запасной диапазон 192.168.0.1 - 192.168.1.254")
        var ips: [String] = []
        for third in [0, 1] {
            for fourth in 1...254 {
                ips.append("192.168.\(third).\(fourth)")
            }
        }
        return ips
    }
    
    // MARK: - Проверка портов
    private func checkPorts(ips: [String]) -> [String] {
        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = 50
        queue.qualityOfService = .userInitiated
        
        var openIPs: [String] = []
        let lock = NSLock()
        let group = DispatchGroup()
        
        for ip in ips {
            group.enter()
            queue.addOperation { [weak self] in
                guard let self = self else {
                    group.leave()
                    return
                }
                if self.checkPort(ip: ip, port: self.port) {
                    lock.lock()
                    openIPs.append(ip)
                    lock.unlock()
                }
                group.leave()
            }
        }
        
        group.wait()
        return openIPs
    }
    
    // MARK: - Проверка отдельного порта
    private func checkPort(ip: String, port: Int) -> Bool {
        let semaphore = DispatchSemaphore(value: 0)
        var isOpen = false
        
        let parameters = NWParameters.tcp
        parameters.requiredInterfaceType = .wifi
        
        let connection = NWConnection(
            host: NWEndpoint.Host(ip),
            port: NWEndpoint.Port(rawValue: UInt16(port))!,
            using: parameters
        )
        
        connection.stateUpdateHandler = { state in
            switch state {
            case .ready:
                isOpen = true
                connection.cancel()
                semaphore.signal()
            case .failed:
                connection.cancel()
                semaphore.signal()
            default:
                break
            }
        }
        
        connection.start(queue: .global())
        _ = semaphore.wait(timeout: .now() + timeout)
        
        // Дополнительная гарантия закрытия
        connection.cancel()
        
        return isOpen
    }
    
    // MARK: - HTTP проверка (с отключенным кэшированием)
    private func checkHTTP(ips: [String]) -> [Printer] {
        var printers: [Printer] = []
        let lock = NSLock()
        let group = DispatchGroup()
        
        // Создаем новую сессию для каждого запроса с отключенным кэшем
        let configuration = URLSessionConfiguration.default
        configuration.allowsCellularAccess = false
        configuration.timeoutIntervalForRequest = 2.0
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData  // ← отключаем кэш
        configuration.urlCache = nil  // ← отключаем кэш полностью
        
        let session = URLSession(configuration: configuration)
        
        for ip in ips {
            group.enter()
            
            guard let url = URL(string: "http://\(ip):\(port)/info") else {
                group.leave()
                continue
            }
            
            let task = session.dataTask(with: url) { data, response, error in
                defer { group.leave() }
                
                let name: String
                
                if let data = data,
                   let httpResponse = response as? HTTPURLResponse,
                   httpResponse.statusCode == 200,
                   let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let printerName = json["printer_name"] as? String,
                   !printerName.isEmpty {
                    name = printerName
                } else {
                    name = ip.split(separator: ".").last.map(String.init) ?? ip
                }
                
                lock.lock()
                printers.append(Printer(ip: ip, name: name))
                lock.unlock()
            }
            
            task.resume()
        }
        
        group.wait()
        
        // Закрываем сессию после использования
        session.finishTasksAndInvalidate()
        
        return printers
    }
}
