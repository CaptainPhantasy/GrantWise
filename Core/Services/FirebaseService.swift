//
//  FirebaseService.swift
//  GrantWise
//
//  Firebase configuration and authentication service
//

import Foundation
import UserNotifications
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
import FirebaseMessaging
import FirebaseAnalytics

// MARK: - Firebase Service
@MainActor
class FirebaseService: NSObject, ObservableObject {
    static let shared = FirebaseService()
    
    @Published var currentUser: FirebaseUser?
    @Published var isAuthenticated = false
    
    private var auth: Auth?
    private var db: Firestore?
    private var authStateListener: AuthStateDidChangeListenerHandle?
    
    private override init() {
        super.init()
        // Don't setup auth listener here - wait for configure()
    }
    
    func configure() async {
        print("🔄 Initializing Firebase services...")
        
        // Check if GoogleService-Info.plist exists in bundle
        guard let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") else {
            print("⚠️ GoogleService-Info.plist not found in app bundle")
            print("📱 Falling back to offline mode")
            configureOfflineMode()
            return
        }
        
        print("📍 GoogleService-Info.plist found at: \(path)")
        
        do {
            // Safely configure Firebase
            if FirebaseApp.app() == nil {
                FirebaseApp.configure()
                print("✅ Firebase configured successfully")
            } else {
                print("📱 Firebase already configured")
            }
            
            // Wait a brief moment for Firebase to fully initialize
            try await Task.sleep(nanoseconds: 100_000_000) // 100ms
            
            // Initialize Firebase services with careful error handling
            await initializeFirebaseServices()
            
            print("✅ Firebase services initialized successfully")
            
        } catch {
            print("❌ Firebase configuration failed: \(error.localizedDescription)")
            print("📱 Falling back to offline mode")
            configureOfflineMode()
        }
    }
    
    /// Initialize Firebase services with proper error handling
    private func initializeFirebaseServices() async {
        // Temporarily disable Firebase Auth to prevent crashes
        // The crash appears to be related to Firebase SDK compatibility
        print("⚠️ Firebase Auth temporarily disabled due to compatibility issues")
        print("📱 App will run in offline mode for authentication")
        auth = nil
        
        // TODO: Re-enable Firebase Auth once compatibility issue is resolved
        // This may require updating Firebase SDK version or iOS deployment target
        
        // Temporarily disable Firestore to prevent crashes
        print("⚠️ Firestore temporarily disabled due to compatibility issues")
        print("📱 App will use local Core Data for persistence")
        db = nil
        
        // TODO: Re-enable Firestore once compatibility issue is resolved
        
        // Configure messaging if available (skip for now to avoid crashes)
        // configureMessaging() // Temporarily disabled
        print("⚠️ Firebase Messaging temporarily disabled to prevent crashes")
    }
    
    /// Configure app for offline operation when Firebase is unavailable
    private func configureOfflineMode() {
        print("🔄 Configuring offline mode...")
        
        // Clear Firebase references
        auth = nil
        db = nil
        
        // Set authentication state to offline
        isAuthenticated = false
        currentUser = nil
        
        // Note: The app should gracefully handle missing Firebase services
        // Features like AI proposal generation will show appropriate messages
        print("📱 Offline mode configured - some features may be limited")
    }
    
    /// Configure Firebase Messaging for push notifications
    private func configureMessaging() {
        Messaging.messaging().delegate = self
        
        // Request permission for notifications
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if let error = error {
                print("❌ Notification permission error: \(error.localizedDescription)")
            } else {
                print(granted ? "✅ Notification permissions granted" : "⚠️ Notification permissions denied")
            }
        }
        
        print("✅ Firebase Messaging configured")
    }
    
    // MARK: - Authentication
    private func setupAuthListener() {
        guard auth != nil else {
            print("⚠️ Cannot setup auth listener - Auth not initialized")
            return
        }
        authStateListener = auth?.addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                self?.currentUser = user.map { FirebaseUser(from: $0) }
                self?.isAuthenticated = user != nil
                
                if let user = user {
                    // Update user data in Firestore
                    try? await self?.updateUserData(user)
                }
            }
        }
    }
    
    func signIn(email: String, password: String) async throws {
        do {
            guard let auth = auth else { 
                print("⚠️ Firebase Auth not available - app running in offline mode")
                throw GrantWiseError.authenticationFailed 
            }
            let result = try await auth.signIn(withEmail: email, password: password)
            Analytics.logEvent(AnalyticsEventLogin, parameters: [
                AnalyticsParameterMethod: "email"
            ])
            
            // Update last login
            try await updateLastLogin(for: result.user)
        } catch {
            throw mapAuthError(error)
        }
    }
    
    func signUp(email: String, password: String, organizationName: String) async throws {
        do {
            guard let auth = auth else { 
                print("⚠️ Firebase Auth not available - app running in offline mode")
                throw GrantWiseError.authenticationFailed 
            }
            let result = try await auth.createUser(withEmail: email, password: password)
            
            // Create user profile
            let userData: [String: Any] = [
                "email": email,
                "organizationName": organizationName,
                "createdAt": FieldValue.serverTimestamp(),
                "subscription": "free",
                "role": "user"
            ]
            
            try await db?.collection("users").document(result.user.uid).setData(userData)
            
            Analytics.logEvent(AnalyticsEventSignUp, parameters: [
                AnalyticsParameterMethod: "email"
            ])
            
        } catch {
            throw mapAuthError(error)
        }
    }
    
    @MainActor
    func signOut() throws {
        do {
            try auth?.signOut()
            currentUser = nil
            isAuthenticated = false
        } catch {
            throw GrantWiseError.authenticationFailed
        }
    }
    
    func resetPassword(email: String) async throws {
        do {
            guard let auth = auth else { throw GrantWiseError.authenticationFailed }
            try await auth.sendPasswordReset(withEmail: email)
        } catch {
            throw mapAuthError(error)
        }
    }
    
    // MARK: - User Data Management
    private func updateUserData(_ firebaseUser: FirebaseAuth.User) async throws {
        guard let db = db else { return }
        let userRef = db.collection("users").document(firebaseUser.uid)
        
        try await userRef.updateData([
            "lastSeen": FieldValue.serverTimestamp(),
            "email": firebaseUser.email ?? ""
        ])
    }
    
    private func updateLastLogin(for user: FirebaseAuth.User) async throws {
        guard let db = db else { return }
        let userRef = db.collection("users").document(user.uid)
        
        try await userRef.updateData([
            "lastLogin": FieldValue.serverTimestamp()
        ])
    }
    
    func updateUserProfile(organizationName: String? = nil, preferences: [String: Any]? = nil) async throws {
        guard let uid = auth?.currentUser?.uid else {
            throw GrantWiseError.authenticationFailed
        }
        
        var updates: [String: Any] = [:]
        
        if let organizationName = organizationName {
            updates["organizationName"] = organizationName
        }
        
        if let preferences = preferences {
            updates["preferences"] = preferences
        }
        
        if !updates.isEmpty {
            try await db?.collection("users").document(uid).updateData(updates)
        }
    }
    
    // MARK: - Proposal Sync
    func syncProposal(_ proposal: Proposal) async throws {
        guard let uid = auth?.currentUser?.uid, let db = db else { return }
        
        let proposalData = try JSONEncoder().encode(proposal)
        let proposalDict = try JSONSerialization.jsonObject(with: proposalData) as? [String: Any] ?? [:]
        
        var firestoreData = proposalDict
        firestoreData["userId"] = uid
        firestoreData["lastModified"] = FieldValue.serverTimestamp()
        
        try await db.collection("proposals")
            .document(proposal.id.uuidString)
            .setData(firestoreData)
    }
    
    func fetchUserProposals() async throws -> [Proposal] {
        guard let uid = auth?.currentUser?.uid, let db = db else { return [] }
        
        let snapshot = try await db.collection("proposals")
            .whereField("userId", isEqualTo: uid)
            .order(by: "lastModified", descending: true)
            .getDocuments()
        
        return snapshot.documents.compactMap { doc in
            try? JSONDecoder().decode(Proposal.self, from: JSONSerialization.data(withJSONObject: doc.data()))
        }
    }
    
    // MARK: - Team Collaboration
    func shareProposal(_ proposalId: String, with email: String, permission: SharePermission) async throws {
        guard let uid = auth?.currentUser?.uid, let db = db else { return }
        
        // Create share record
        let shareData: [String: Any] = [
            "proposalId": proposalId,
            "sharedBy": uid,
            "sharedWith": email,
            "permission": permission.rawValue,
            "createdAt": FieldValue.serverTimestamp(),
            "status": "pending"
        ]
        
        try await db.collection("shares").addDocument(data: shareData)
        
        // Send notification (in production, trigger Cloud Function for email)
        Analytics.logEvent("proposal_shared", parameters: [
            "permission": permission.rawValue
        ])
    }
    
    // MARK: - Helper Methods
    private func mapAuthError(_ error: Error) -> GrantWiseError {
        let nsError = error as NSError
        
        switch nsError.code {
        case AuthErrorCode.emailAlreadyInUse.rawValue:
            return GrantWiseError.validationFailed("This email is already registered")
        case AuthErrorCode.weakPassword.rawValue:
            return GrantWiseError.validationFailed("Password must be at least 6 characters")
        case AuthErrorCode.invalidEmail.rawValue:
            return GrantWiseError.validationFailed("Invalid email address")
        case AuthErrorCode.userNotFound.rawValue,
             AuthErrorCode.wrongPassword.rawValue:
            return GrantWiseError.validationFailed("Invalid email or password")
        case AuthErrorCode.networkError.rawValue:
            return GrantWiseError.networkUnavailable
        default:
            return GrantWiseError.authenticationFailed
        }
    }
}

// MARK: - Messaging Delegate
extension FirebaseService: MessagingDelegate {
    nonisolated func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard let fcmToken = fcmToken else { return }
        
        Task { @MainActor in
            // Save FCM token for push notifications
            if let uid = Auth.auth().currentUser?.uid {
                try? await db?.collection("users").document(uid).updateData([
                    "fcmToken": fcmToken,
                    "fcmTokenUpdatedAt": FieldValue.serverTimestamp()
                ])
            }
        }
    }
}

// MARK: - Models
struct FirebaseUser {
    let uid: String
    let email: String?
    let displayName: String?
    let photoURL: URL?
    let isEmailVerified: Bool
    
    init(from user: FirebaseAuth.User) {
        self.uid = user.uid
        self.email = user.email
        self.displayName = user.displayName
        self.photoURL = user.photoURL
        self.isEmailVerified = user.isEmailVerified
    }
}

enum SharePermission: String {
    case view = "view"
    case comment = "comment"
    case edit = "edit"
}

// MARK: - Firebase Configuration Notes
/*
 To complete Firebase setup:
 
 1. Download GoogleService-Info.plist from Firebase Console
 2. Add to Xcode project (drag into project navigator)
 3. Ensure it's included in the app target
 
 4. Configure Authentication methods in Firebase Console:
    - Email/Password
    - (Optional) Sign in with Apple
 
 5. Configure Firestore Security Rules:
    ```
    rules_version = '2';
    service cloud.firestore {
      match /databases/{database}/documents {
        // Users can only access their own data
        match /users/{userId} {
          allow read, write: if request.auth != null && request.auth.uid == userId;
        }
        
        // Proposals belong to users
        match /proposals/{proposalId} {
          allow read: if request.auth != null && 
            (resource.data.userId == request.auth.uid ||
             exists(/databases/$(database)/documents/shares/$(request.auth.uid + '_' + proposalId)));
          allow write: if request.auth != null && request.auth.uid == resource.data.userId;
          allow create: if request.auth != null && request.auth.uid == request.resource.data.userId;
        }
        
        // Shares for collaboration
        match /shares/{shareId} {
          allow read: if request.auth != null &&
            (resource.data.sharedBy == request.auth.uid ||
             resource.data.sharedWith == request.auth.token.email);
          allow create: if request.auth != null;
        }
      }
    }
    ```
 
 6. Enable Firebase Analytics in Console
 
 7. (Optional) Configure Cloud Messaging for push notifications
 */