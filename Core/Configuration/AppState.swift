import Foundation
import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var isAuthenticated = false
    @Published var hasCompletedOnboarding = false
    @Published var currentUser: User?
    @Published var activeProposalsCount = 0
    @Published var upcomingDeadlines = 0
    
    private var cancellables = Set<AnyCancellable>()
    private let firebaseService = FirebaseService.shared
    
    init() {
        // Subscribe to Firebase authentication state
        Task { @MainActor in
            observeAuthenticationState()
        }
    }
    
    func initialize() async {
        print("🔄 Initializing AppState...")
        
        // Initialize Firebase
        await firebaseService.configure()
        
        // Check onboarding status
        checkOnboardingStatus()
        
        // Load user data if authenticated
        if isAuthenticated {
            await loadUserData()
        }
        
        print("✅ AppState initialized")
    }
    
    @MainActor
    private func observeAuthenticationState() {
        // Subscribe to Firebase authentication state changes
        firebaseService.$isAuthenticated
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isAuth in
                print("🔐 Authentication state changed: \(isAuth)")
                self?.isAuthenticated = isAuth
            }
            .store(in: &cancellables)
            
        // Subscribe to Firebase user changes
        firebaseService.$currentUser
            .receive(on: DispatchQueue.main)
            .sink { [weak self] firebaseUser in
                if let firebaseUser = firebaseUser {
                    // Convert Firebase user to app User model
                    self?.currentUser = User(
                        id: UUID(uuidString: firebaseUser.uid) ?? UUID(),
                        email: firebaseUser.email ?? "",
                        fullName: firebaseUser.displayName ?? "",
                        organizationName: "" // Will be loaded from Firestore
                    )
                    print("👤 User data updated: \(firebaseUser.email ?? "Unknown")")
                } else {
                    self?.currentUser = nil
                    print("👤 User signed out")
                }
            }
            .store(in: &cancellables)
    }
    
    private func checkOnboardingStatus() {
        // Check UserDefaults for onboarding completion
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        print("🎨 Onboarding status: \(hasCompletedOnboarding ? "Completed" : "Pending")")
    }
    
    private func loadUserData() async {
        print("📄 Loading user data...")
        
        do {
            // Load proposals from Firebase
            let proposals = try await firebaseService.fetchUserProposals()
            
            await MainActor.run {
                self.activeProposalsCount = proposals.filter { $0.status != .submitted }.count
                
                // Note: Proposals don't have deadlines, grants do
                // For now, just set a placeholder value for upcoming deadlines
                self.upcomingDeadlines = 0
                
                print("📊 Active proposals: \(self.activeProposalsCount)")
                print("⏰ Upcoming deadlines: \(self.upcomingDeadlines)")
            }
        } catch {
            print("❌ Failed to load user data: \(error.localizedDescription)")
            // Keep default values on error
        }
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
    }
    
    func signIn(user: User) {
        // Note: Authentication state will be updated through Firebase observer
        // This method is kept for compatibility but Firebase handles the state
        print("🔐 Sign in called - Firebase will handle state updates")
        Task {
            await loadUserData()
        }
    }
    
    func signOut() {
        print("🔐 Signing out...")
        
        Task { @MainActor in
            do {
                try firebaseService.signOut()
                // Firebase observer will update the state
                activeProposalsCount = 0
                upcomingDeadlines = 0
                print("✅ Signed out successfully")
            } catch {
                print("❌ Sign out failed: \(error.localizedDescription)")
            }
        }
    }
}
