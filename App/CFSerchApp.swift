import SwiftUI
import Network
@main
struct CFSerchApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    init() {
        requestLocalNetworkPermission()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
    
    private func requestLocalNetworkPermission() {
        let host = NWEndpoint.Host("224.0.0.251")
        let port = NWEndpoint.Port(rawValue: 5353)!
        let connection = NWConnection(host: host, port: port, using: .udp)
        connection.start(queue: .main)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            connection.cancel()
        }
    }
}
