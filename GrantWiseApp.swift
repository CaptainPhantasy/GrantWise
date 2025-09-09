import SwiftUI
import RevenueCat
import UserNotifications

@main
struct GrantWiseApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var errorHandler = ErrorHandler.shared
    @StateObject private var networkMonitor = NetworkMonitor.shared
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environmentObject(errorHandler)
                .environmentObject(networkMonitor)
                .handleErrors()
                .task {
                    await appState.initialize()
                }
        }
    }
}

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        
        // Firebase will be configured when AppState initializes
        print("🚀 AppDelegate launched - Firebase will initialize via AppState")
        
        // Configure RevenueCat
        PurchaseManager.shared.configure()
        
        // Request notification permissions
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                }
            }
        }
        
        return true
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        // Firebase will handle the token
    }
}

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab = 0
    
    var body: some View {
        Group {
            if !appState.hasCompletedOnboarding {
                OnboardingFlow()
            } else if !appState.isAuthenticated {
                AuthenticationView()
            } else {
                MainTabView(selectedTab: $selectedTab)
            }
        }
        .animation(.easeInOut, value: appState.hasCompletedOnboarding)
        .animation(.easeInOut, value: appState.isAuthenticated)
    }
}

struct MainTabView: View {
    @Binding var selectedTab: Int
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        TabView(selection: $selectedTab) {
            GrantDiscoveryView()
                .tabItem {
                    Label("Discover", systemImage: "magnifyingglass")
                }
                .tag(0)
            
            ProposalsListView()
                .tabItem {
                    Label("Proposals", systemImage: "doc.text")
                }
                .tag(1)
                .badge(appState.activeProposalsCount)
            
            TimelineView()
                .tabItem {
                    Label("Timeline", systemImage: "calendar")
                }
                .tag(2)
                .badge(appState.upcomingDeadlines)
            
            TeamView()
                .tabItem {
                    Label("Team", systemImage: "person.3")
                }
                .tag(3)
            
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.circle")
                }
                .tag(4)
        }
        .tint(.accentColor)
    }
}

// ProposalsListView is implemented in Features/ProposalWorkspace/ProposalsListView.swift
// ProfileView is implemented in Features/Settings/SettingsView.swift
