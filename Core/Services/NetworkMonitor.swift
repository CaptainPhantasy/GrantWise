//
//  NetworkMonitor.swift
//  GrantWise
//
//  Network connectivity monitoring
//

import Foundation
import Network
import Combine

// MARK: - Network Monitor
@MainActor
class NetworkMonitor: ObservableObject {
    static let shared = NetworkMonitor()
    
    @Published var isConnected = true
    @Published var connectionType: ConnectionType = .unknown
    @Published var isExpensiveConnection = false
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.grantwise.networkmonitor")
    
    private init() {
        startMonitoring()
    }
    
    private func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                self?.isConnected = path.status == .satisfied
                self?.isExpensiveConnection = path.isExpensive
                self?.connectionType = self?.getConnectionType(from: path) ?? .unknown
                
                // Notify if connection status changed
                if !path.status.isSatisfied {
                    ErrorHandler.shared.handle(GrantWiseError.networkUnavailable)
                }
            }
        }
        
        monitor.start(queue: queue)
    }
    
    private func getConnectionType(from path: NWPath) -> ConnectionType {
        if path.usesInterfaceType(.wifi) {
            return .wifi
        } else if path.usesInterfaceType(.cellular) {
            return .cellular
        } else if path.usesInterfaceType(.wiredEthernet) {
            return .ethernet
        } else {
            return .unknown
        }
    }
    
    func stopMonitoring() {
        monitor.cancel()
    }
    
    deinit {
        monitor.cancel()
    }
}

// MARK: - Connection Type
enum ConnectionType: String {
    case wifi = "Wi-Fi"
    case cellular = "Cellular"
    case ethernet = "Ethernet"
    case unknown = "Unknown"
    
    var icon: String {
        switch self {
        case .wifi: return "wifi"
        case .cellular: return "antenna.radiowaves.left.and.right"
        case .ethernet: return "cable.connector"
        case .unknown: return "questionmark.circle"
        }
    }
}

// MARK: - Network Status Extension
extension NWPath.Status {
    var isSatisfied: Bool {
        self == .satisfied
    }
}