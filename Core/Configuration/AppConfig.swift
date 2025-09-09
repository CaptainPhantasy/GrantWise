//
//  AppConfig.swift
//  GrantWise
//
//  Application configuration and constants
//

import Foundation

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