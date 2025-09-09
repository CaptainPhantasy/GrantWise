//
//  AppConfig.swift
//  GrantWise
//
//  Application configuration and constants
//

import Foundation
import SwiftUI

struct AppConfig {
    // MARK: - App Info
    static let appName = "GrantWise"
    static let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    static let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    
    // MARK: - Legal URLs
    static let privacyPolicyURL = "https://grantwise.app/privacy"
    static let termsOfServiceURL = "https://grantwise.app/terms"
    static let supportEmail = "support@grantwise.app"
    static let websiteURL = "https://grantwise.app"
    
    // MARK: - App Store
    static let appStoreID = "YOUR_APP_STORE_ID" // Update when available
    static let appStoreReviewURL = "https://apps.apple.com/app/idYOUR_APP_STORE_ID?action=write-review"
    
    // MARK: - Social Media
    static let twitterHandle = "@GrantWiseApp"
    static let linkedInURL = "https://linkedin.com/company/grantwise"
    
    // MARK: - Feature Flags
    struct Features {
        static let enableAIGeneration = true
        static let enableTeamCollaboration = true
        static let enableOfflineMode = true
        static let enableAnalytics = true
        static let maxFreeGrants = 3
        static let maxFreeProposals = 2
    }
    
    // MARK: - API Configuration
    struct API {
        static let grantsGovBaseURL = "https://www.grants.gov/grantsws/rest"
        static let maxRetries = 3
        static let timeoutInterval: TimeInterval = 30
        static let cacheExpirationHours = 24
        
        // Note: API Key status should be checked via APIConfiguration.shared directly
        // to avoid main actor issues with static properties
    }
    
    // MARK: - Notifications
    struct Notifications {
        static let deadlineReminderDays = [7, 3, 1]
        static let dailyCheckInHour = 9 // 9 AM local time
    }
    
    // MARK: - Analytics Events
    struct Analytics {
        static let grantSearched = "grant_searched"
        static let proposalCreated = "proposal_created"
        static let proposalCompleted = "proposal_completed"
        static let subscriptionStarted = "subscription_started"
        static let aiGenerationUsed = "ai_generation_used"
        static let proposalExported = "proposal_exported"
        static let teamMemberInvited = "team_member_invited"
    }
    
    // MARK: - Environment
    static var isDebug: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }
    
    static var isTestFlight: Bool {
        guard let path = Bundle.main.appStoreReceiptURL?.path else {
            return false
        }
        return path.contains("sandboxReceipt")
    }
    
    static var isAppStore: Bool {
        !isDebug && !isTestFlight
    }
}

// MARK: - API Configuration Manager
@MainActor
class APIConfiguration: ObservableObject {
    static let shared = APIConfiguration()
    
    @Published var isOfflineMode = false
    @Published var hasValidOpenAIKey = false
    @Published var hasValidRevenueCatKey = false
    @Published var hasValidFirebaseKey = false
    
    // Computed properties for status access
    var openAIKeyStatus: APIKeyStatus {
        return validateOpenAIKey()
    }
    
    var revenueCatKeyStatus: APIKeyStatus {
        return validateRevenueCatKey()
    }
    
    var firebaseKeyStatus: APIKeyStatus {
        return validateFirebaseKey()
    }
    
    private var cachedEnvironmentVariables: [String: String] = [:]
    
    private init() {
        loadEnvironmentVariables()
        validateAllKeys()
    }
    
    private func loadEnvironmentVariables() {
        // Load from .env file first
        if let path = Bundle.main.path(forResource: ".env", ofType: nil),
           let contents = try? String(contentsOfFile: path) {
            let lines = contents.components(separatedBy: .newlines)
            for line in lines {
                let components = line.components(separatedBy: "=")
                if components.count >= 2 {
                    let key = components[0].trimmingCharacters(in: .whitespaces)
                    let value = components.dropFirst().joined(separator: "=").trimmingCharacters(in: .whitespaces)
                    cachedEnvironmentVariables[key] = value
                }
            }
        }
        
        // Fallback to process environment
        ProcessInfo.processInfo.environment.forEach { key, value in
            if cachedEnvironmentVariables[key] == nil {
                cachedEnvironmentVariables[key] = value
            }
        }
    }
    
    func getValue(for key: String) -> String? {
        return cachedEnvironmentVariables[key]
    }
    
    private func validateAllKeys() {
        hasValidOpenAIKey = validateOpenAIKey() == .valid
        hasValidRevenueCatKey = validateRevenueCatKey() == .valid
        hasValidFirebaseKey = validateFirebaseKey() == .valid
        
        // Set offline mode if critical services are unavailable
        isOfflineMode = !hasValidOpenAIKey || !hasValidFirebaseKey
        
        print("📊 API Configuration Status:")
        print("  OpenAI: \(validateOpenAIKey())")
        print("  RevenueCat: \(validateRevenueCatKey())")
        print("  Firebase: \(validateFirebaseKey())")
        print("  Offline Mode: \(isOfflineMode)")
    }
    
    func validateOpenAIKey() -> APIKeyStatus {
        guard let apiKey = getValue(for: "OPENAI_API_KEY"), !apiKey.isEmpty else {
            return .missing
        }
        
        // Basic validation - OpenAI keys start with 'sk-'
        if apiKey.hasPrefix("sk-") && apiKey.count > 10 {
            return .valid
        }
        
        return .invalid
    }
    
    func validateRevenueCatKey() -> APIKeyStatus {
        guard let apiKey = getValue(for: "REVENUECAT_API_KEY"), !apiKey.isEmpty else {
            return .missing
        }
        
        // Basic validation - RevenueCat keys start with 'sk_'
        if apiKey.hasPrefix("sk_") && apiKey.count > 10 {
            return .valid
        }
        
        return .invalid
    }
    
    func validateFirebaseKey() -> APIKeyStatus {
        // Check both .env and GoogleService-Info.plist
        let hasEnvKey = getValue(for: "FIREBASE_API_KEY") != nil
        let hasPlistFile = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil
        
        if hasEnvKey && hasPlistFile {
            return .valid
        } else if hasEnvKey || hasPlistFile {
            return .partial
        } else {
            return .missing
        }
    }
    
    func getOpenAIConfiguration() -> OpenAIConfiguration? {
        guard hasValidOpenAIKey,
              let apiKey = getValue(for: "OPENAI_API_KEY") else {
            return nil
        }
        
        let model = getValue(for: "OPENAI_MODEL") ?? "gpt-4o-mini"
        return OpenAIConfiguration(apiKey: apiKey, model: model)
    }
    
    func getRevenueCatConfiguration() -> RevenueCatConfiguration? {
        guard hasValidRevenueCatKey,
              let apiKey = getValue(for: "REVENUECAT_API_KEY") else {
            return nil
        }
        
        return RevenueCatConfiguration(apiKey: apiKey)
    }
    
    func enableOfflineMode() {
        isOfflineMode = true
        print("📴 Offline mode enabled")
    }
    
    func refreshConfiguration() {
        loadEnvironmentVariables()
        validateAllKeys()
    }
}

// MARK: - API Key Status
enum APIKeyStatus: String, CaseIterable {
    case valid = "Valid"
    case invalid = "Invalid"
    case missing = "Missing"
    case partial = "Partial"
    
    var color: Color {
        switch self {
        case .valid: return .green
        case .invalid: return .red
        case .missing: return .orange
        case .partial: return .yellow
        }
    }
    
    var icon: String {
        switch self {
        case .valid: return "checkmark.circle.fill"
        case .invalid: return "xmark.circle.fill"
        case .missing: return "exclamationmark.triangle.fill"
        case .partial: return "minus.circle.fill"
        }
    }
}

// MARK: - API Configurations
struct OpenAIConfiguration {
    let apiKey: String
    let model: String
}

struct RevenueCatConfiguration {
    let apiKey: String
}