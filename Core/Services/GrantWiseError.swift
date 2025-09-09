//
//  GrantWiseError.swift
//  GrantWise
//
//  Comprehensive error handling for production
//

import Foundation

// MARK: - Error Types
enum GrantWiseError: LocalizedError {
    case networkUnavailable
    case networkError(Int)
    case apiKeyInvalid
    case grantDataCorrupted
    case aiGenerationFailed(String)
    case subscriptionRequired
    case invalidRequest
    case dataNotFound
    case cacheError
    case authenticationFailed
    case quotaExceeded
    case proposalSaveFailed
    case exportFailed(String)
    case teamOperationFailed(String)
    case notificationFailed
    case validationFailed(String)
    case genericError
    case unknownError(String)
    
    var errorDescription: String? {
        switch self {
        case .networkUnavailable:
            return "No internet connection. Your work has been saved and will sync when you're back online."
        case .networkError(let code):
            return "Network error (Code: \(code)). Please try again."
        case .apiKeyInvalid:
            return "API configuration error. Please contact support."
        case .grantDataCorrupted:
            return "Unable to process grant data. We're working on fixing this."
        case .aiGenerationFailed(let reason):
            return "AI generation failed: \(reason). Try simplifying your input."
        case .subscriptionRequired:
            return "This feature requires a premium subscription. Upgrade to unlock all features."
        case .invalidRequest:
            return "Invalid request. Please check your input and try again."
        case .dataNotFound:
            return "The requested data could not be found."
        case .cacheError:
            return "Cache error. Refreshing data..."
        case .authenticationFailed:
            return "Authentication failed. Please sign in again."
        case .quotaExceeded:
            return "Daily limit reached. Please try again tomorrow or upgrade your plan."
        case .proposalSaveFailed:
            return "Failed to save proposal. Your changes are cached locally."
        case .exportFailed(let format):
            return "Failed to export as \(format). Please try a different format."
        case .teamOperationFailed(let operation):
            return "Team operation failed: \(operation)"
        case .notificationFailed:
            return "Failed to schedule notification. Check your notification settings."
        case .validationFailed(let message):
            return "Validation error: \(message)"
        case .genericError:
            return "An error occurred. Please try again."
        case .unknownError(let message):
            return "An unexpected error occurred: \(message)"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .networkUnavailable:
            return "Check your internet connection and try again."
        case .networkError:
            return "Check your connection or try again later."
        case .apiKeyInvalid:
            return "Please reconfigure your API settings in Settings."
        case .grantDataCorrupted:
            return "Try refreshing the grant list."
        case .aiGenerationFailed:
            return "Provide more specific input or try a different section."
        case .subscriptionRequired:
            return "View pricing plans in Settings."
        case .invalidRequest:
            return "Review your input for any errors."
        case .dataNotFound:
            return "Try refreshing or searching again."
        case .cacheError:
            return "Clear cache in Settings if the problem persists."
        case .authenticationFailed:
            return "Sign out and sign back in."
        case .quotaExceeded:
            return "Upgrade to Premium for unlimited usage."
        case .proposalSaveFailed:
            return "Check storage space and try again."
        case .exportFailed:
            return "Ensure you have enough storage space."
        case .teamOperationFailed:
            return "Check your permissions and try again."
        case .notificationFailed:
            return "Enable notifications in iOS Settings."
        case .validationFailed:
            return "Please correct the input and try again."
        case .genericError:
            return "Please try again or restart the app."
        case .unknownError:
            return "Please restart the app and try again."
        }
    }
    
    var isRetryable: Bool {
        switch self {
        case .networkUnavailable, .networkError, .cacheError, .proposalSaveFailed:
            return true
        default:
            return false
        }
    }
    
    var analyticsCode: String {
        switch self {
        case .networkUnavailable: return "ERR_NETWORK_UNAVAILABLE"
        case .networkError(let code): return "ERR_NETWORK_\(code)"
        case .apiKeyInvalid: return "ERR_API_KEY"
        case .grantDataCorrupted: return "ERR_GRANT_DATA"
        case .aiGenerationFailed: return "ERR_AI_GEN"
        case .subscriptionRequired: return "ERR_SUBSCRIPTION"
        case .invalidRequest: return "ERR_INVALID_REQUEST"
        case .dataNotFound: return "ERR_NOT_FOUND"
        case .cacheError: return "ERR_CACHE"
        case .authenticationFailed: return "ERR_AUTH"
        case .quotaExceeded: return "ERR_QUOTA"
        case .proposalSaveFailed: return "ERR_SAVE"
        case .exportFailed: return "ERR_EXPORT"
        case .teamOperationFailed: return "ERR_TEAM"
        case .notificationFailed: return "ERR_NOTIFICATION"
        case .validationFailed: return "ERR_VALIDATION"
        case .genericError: return "ERR_GENERIC"
        case .unknownError: return "ERR_UNKNOWN"
        }
    }
}

