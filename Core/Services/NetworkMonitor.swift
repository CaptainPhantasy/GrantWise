//
//  NetworkMonitor.swift
//  GrantWise
//
//  Network connectivity monitoring and offline mode management
//

import Foundation
import Network
import SwiftUI

@MainActor
class NetworkMonitor: ObservableObject {
    static let shared = NetworkMonitor()
    
    @Published var isConnected = true
    @Published var connectionType: ConnectionType = .unknown
    @Published var isOfflineMode = false
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    
    private init() {
        startMonitoring()
    }
    
    private func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                self?.updateConnectionStatus(path)
            }
        }
        monitor.start(queue: queue)
    }
    
    private func updateConnectionStatus(_ path: NWPath) {
        let wasConnected = isConnected
        isConnected = path.status == .satisfied
        
        // Update connection type
        if path.usesInterfaceType(.wifi) {
            connectionType = .wifi
        } else if path.usesInterfaceType(.cellular) {
            connectionType = .cellular
        } else if path.usesInterfaceType(.wiredEthernet) {
            connectionType = .ethernet
        } else {
            connectionType = .unknown
        }
        
        // Log connection changes
        if wasConnected != isConnected {
            print("🌐 Network status changed: \(isConnected ? "Connected (\(connectionType))" : "Disconnected")")
            
            if isConnected {
                handleConnectionRestored()
            } else {
                handleConnectionLost()
            }
        }
        
        // Update offline mode based on connection and API availability
        updateOfflineMode()
    }
    
    private func handleConnectionRestored() {
        print("🌐 Connection restored - refreshing API configurations")
        
        // Refresh API configurations
        APIConfiguration.shared.refreshConfiguration()
        
        // Refresh services that depend on network
        Task {
            await PurchaseManager.shared.fetchOfferings()
            await PurchaseManager.shared.refreshCustomerInfo()
        }
        
        // Show user feedback if they were in offline mode
        if isOfflineMode {
            NotificationCenter.default.post(name: .networkRestored, object: nil)
        }
    }
    
    private func handleConnectionLost() {
        print("🌐 Connection lost - enabling offline mode")
        
        // Enable offline mode for all services
        APIConfiguration.shared.enableOfflineMode()
        
        // Notify user
        NotificationCenter.default.post(name: .networkLost, object: nil)
    }
    
    private func updateOfflineMode() {
        let apiConfig = APIConfiguration.shared
        
        // Offline mode is enabled if:
        // 1. No network connection, OR
        // 2. Network is available but critical API keys are missing/invalid
        isOfflineMode = !isConnected || apiConfig.isOfflineMode
    }
    
    // Check if a specific network operation should be allowed
    func canPerformNetworkOperation() -> Bool {
        return isConnected
    }
    
    // Check if AI features should be available
    func canUseAIFeatures() -> Bool {
        return isConnected && APIConfiguration.shared.hasValidOpenAIKey
    }
    
    // Check if subscription features should be available
    func canUseSubscriptionFeatures() -> Bool {
        return isConnected && APIConfiguration.shared.hasValidRevenueCatKey
    }
    
    // Get user-friendly status message
    func getStatusMessage() -> String {
        if !isConnected {
            return "No internet connection"
        }
        
        if isOfflineMode {
            return "Limited functionality - check API configuration"
        }
        
        switch connectionType {
        case .wifi:
            return "Connected via Wi-Fi"
        case .cellular:
            return "Connected via cellular"
        case .ethernet:
            return "Connected via ethernet"
        case .unknown:
            return "Connected"
        }
    }
    
    // Force refresh network status
    func refreshStatus() {
        // The monitor will automatically update status
        print("🔄 Refreshing network status...")
    }
    
    deinit {
        monitor.cancel()
    }
}

enum ConnectionType: String {
    case wifi = "Wi-Fi"
    case cellular = "Cellular"
    case ethernet = "Ethernet"
    case unknown = "Unknown"
}

// Network status notifications
extension Notification.Name {
    static let networkRestored = Notification.Name("networkRestored")
    static let networkLost = Notification.Name("networkLost")
}

// View modifier for network-dependent operations
struct NetworkDependentModifier: ViewModifier {
    @StateObject private var networkMonitor = NetworkMonitor.shared
    let operation: String
    let showOfflineMessage: Bool
    
    func body(content: Content) -> some View {
        content
            .disabled(networkMonitor.isOfflineMode)
            .overlay(
                Group {
                    if networkMonitor.isOfflineMode && showOfflineMessage {
                        VStack {
                            Spacer()
                            HStack {
                                Image(systemName: "wifi.slash")
                                    .foregroundColor(.orange)
                                Text("\(operation) requires internet connection")
                                    .font(.caption)
                                    .foregroundColor(.orange)
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 8)
                            .background(Color.orange.opacity(0.1))
                            .cornerRadius(8)
                            .padding()
                        }
                    }
                }
            )
    }
}

extension View {
    func networkDependent(operation: String, showMessage: Bool = true) -> some View {
        modifier(NetworkDependentModifier(operation: operation, showOfflineMessage: showMessage))
    }
}

// Network status indicator view
struct NetworkStatusView: View {
    @StateObject private var networkMonitor = NetworkMonitor.shared
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: networkMonitor.isConnected ? "wifi" : "wifi.slash")
                .foregroundColor(networkMonitor.isConnected ? .green : .red)
            
            Text(networkMonitor.getStatusMessage())
                .font(.caption)
                .foregroundColor(.secondary)
            
            if networkMonitor.isOfflineMode {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.orange)
                    .font(.caption)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}