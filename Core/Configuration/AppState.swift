import Foundation
import SwiftUI

class AppState: ObservableObject {
    @Published var isAuthenticated = false
    @Published var hasCompletedOnboarding = false
    @Published var currentUser: User?
    @Published var activeProposalsCount = 0
    @Published var upcomingDeadlines = 0
    
    init() {
        // Initialize with default values
    }
    
    func initialize() async {
        // Check if user is authenticated
        checkAuthenticationStatus()
        
        // Check onboarding status
        checkOnboardingStatus()
        
        // Load user data if authenticated
        if isAuthenticated {
            await loadUserData()
        }
    }
    
    private func checkAuthenticationStatus() {
        // Check with Firebase or stored credentials
        // For now, default to not authenticated
        isAuthenticated = false
        
        // TEMPORARY: For testing, bypass authentication
        // TODO: Remove this line once authentication is working properly
        isAuthenticated = true
    }
    
    private func checkOnboardingStatus() {
        // Check UserDefaults for onboarding completion
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        
        // TEMPORARY: For testing, bypass onboarding
        // TODO: Remove this line once onboarding is working properly
        hasCompletedOnboarding = true
    }
    
    private func loadUserData() async {
        // Load user data from Firebase/API
        // Update activeProposalsCount and upcomingDeadlines
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
    }
    
    func signIn(user: User) {
        currentUser = user
        isAuthenticated = true
        Task {
            await loadUserData()
        }
    }
    
    func signOut() {
        currentUser = nil
        isAuthenticated = false
        activeProposalsCount = 0
        upcomingDeadlines = 0
    }
}
