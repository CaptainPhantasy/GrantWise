import Foundation
import StoreKit
import RevenueCat

class PurchaseManager: NSObject, ObservableObject {
    static let shared = PurchaseManager()
    
    @Published var currentOffering: Offering?
    @Published var customerInfo: CustomerInfo?
    @Published var isSubscribed: Bool = false
    @Published var currentTier: SubscriptionTier = .free
    
    private override init() {
        // Configuration happens in configure() method
    }
    
    func configure() {
        configureRevenueCat()
    }
    
    private func configureRevenueCat() {
        Task { @MainActor in
            // Check if RevenueCat API key is available
            guard let config = APIConfiguration.shared.getRevenueCatConfiguration() else {
                print("⚠️ RevenueCat not configured - API key status: \(APIConfiguration.shared.validateRevenueCatKey())")
                configureOfflineMode()
                return
            }
            
            #if DEBUG
            Purchases.logLevel = .debug
            #endif
            
            Purchases.configure(withAPIKey: config.apiKey)
            print("✅ RevenueCat configured successfully")
            
            await fetchOfferings()
            await refreshCustomerInfo()
            
            Purchases.shared.delegate = self
        }
    }
    
    func fetchOfferings() async {
        do {
            let offerings = try await Purchases.shared.offerings()
            await MainActor.run {
                self.currentOffering = offerings.current
            }
            print("✅ RevenueCat offerings loaded successfully")
        } catch {
            print("❌ Error fetching RevenueCat offerings: \(error.localizedDescription)")
            await MainActor.run {
                ErrorHandler.shared.handle(GrantWiseError.networkError(0))
            }
        }
    }
    
    func refreshCustomerInfo() async {
        do {
            let info = try await Purchases.shared.customerInfo()
            await MainActor.run {
                self.customerInfo = info
                updateSubscriptionStatus(from: info)
            }
            print("✅ RevenueCat customer info refreshed")
        } catch {
            print("❌ Error fetching RevenueCat customer info: \(error.localizedDescription)")
            await MainActor.run {
                ErrorHandler.shared.handle(GrantWiseError.networkError(0))
            }
        }
    }
    
    func purchase(package: Package) async throws -> PurchaseResult {
        // Check if RevenueCat is properly configured
        let isValid = await APIConfiguration.shared.validateRevenueCatKey() == .valid
        guard isValid else {
            throw PurchaseError.configurationError
        }
        
        do {
            let result = try await Purchases.shared.purchase(package: package)
            await MainActor.run {
                updateSubscriptionStatus(from: result.customerInfo)
            }
            
            if result.userCancelled {
                return .cancelled
            } else {
                return .success(transaction: result.transaction)
            }
        } catch {
            let purchaseError = mapRevenueCatError(error)
            throw purchaseError
        }
    }
    
    func restorePurchases() async throws {
        let isValid = await APIConfiguration.shared.validateRevenueCatKey() == .valid
        guard isValid else {
            throw PurchaseError.configurationError
        }
        
        do {
            let info = try await Purchases.shared.restorePurchases()
            await MainActor.run {
                updateSubscriptionStatus(from: info)
            }
            print("✅ Purchases restored successfully")
        } catch {
            let purchaseError = mapRevenueCatError(error)
            throw purchaseError
        }
    }
    
    private func updateSubscriptionStatus(from customerInfo: CustomerInfo) {
        self.customerInfo = customerInfo
        
        if customerInfo.entitlements[Configuration.Entitlements.premium]?.isActive == true {
            isSubscribed = true
            
            if let productIdentifier = customerInfo.entitlements[Configuration.Entitlements.premium]?.productIdentifier {
                currentTier = tierFromProductId(productIdentifier)
            }
        } else {
            isSubscribed = false
            currentTier = .free
        }
    }
    
    private func tierFromProductId(_ productId: String) -> SubscriptionTier {
        switch productId {
        case Configuration.Products.monthlySubscription, 
             Configuration.Products.annualSubscription,
             Configuration.Products.lifetimeAccess:
            return .professional
        default:
            return .free
        }
    }
    
    func checkFeatureAccess(_ feature: PremiumFeature) -> Bool {
        switch feature {
        case .unlimitedGrants:
            return currentTier != .free
        case .aiProposalGeneration:
            return currentTier != .free
        case .teamCollaboration:
            return currentTier == .professional || currentTier == .team || currentTier == .enterprise
        case .advancedAnalytics:
            return currentTier == .team || currentTier == .enterprise
        case .prioritySupport:
            return currentTier == .professional || currentTier == .team || currentTier == .enterprise
        case .customIntegrations:
            return currentTier == .enterprise
        case .complianceChecker:
            return currentTier != .free
        case .exportOptions:
            return currentTier != .free
        }
    }
    
    private func configureOfflineMode() {
        print("📱 RevenueCat running in offline mode - subscription features limited")
        // Set basic free tier access
        isSubscribed = false
        currentTier = .free
        currentOffering = nil
        customerInfo = nil
    }
    
    private func mapRevenueCatError(_ error: Error) -> PurchaseError {
        if let revenueCatError = error as? RevenueCat.ErrorCode {
            switch revenueCatError {
            case .purchaseCancelledError:
                return .purchaseCancelled
            case .storeProblemError:
                return .storeProblem
            case .purchaseNotAllowedError:
                return .purchaseNotAllowed
            case .purchaseInvalidError:
                return .purchaseInvalid
            case .productNotAvailableForPurchaseError:
                return .productNotFound
            case .networkError:
                return .networkError
            default:
                return .purchaseFailed(error)
            }
        }
        return .purchaseFailed(error)
    }
    
    // Public method to check service availability
    func checkServiceAvailability() async -> (available: Bool, reason: String?) {
        let keyStatus = await APIConfiguration.shared.validateRevenueCatKey()
        switch keyStatus {
        case .valid:
            return (true, nil)
        case .missing:
            return (false, "RevenueCat API key is not configured")
        case .invalid:
            return (false, "RevenueCat API key is invalid")
        case .partial:
            return (false, "RevenueCat configuration is incomplete")
        }
    }
}

extension PurchaseManager: PurchasesDelegate {
    func purchases(_ purchases: Purchases, receivedUpdated customerInfo: CustomerInfo) {
        updateSubscriptionStatus(from: customerInfo)
    }
}

enum PurchaseResult {
    case success(transaction: StoreTransaction?)
    case cancelled
}

enum PurchaseError: LocalizedError {
    case purchaseFailed(Error)
    case purchaseCancelled
    case storeProblem
    case purchaseNotAllowed
    case purchaseInvalid
    case networkError
    case configurationError
    case noOfferingsAvailable
    case productNotFound
    
    var errorDescription: String? {
        switch self {
        case .purchaseFailed(let error):
            return "Purchase failed: \(error.localizedDescription)"
        case .purchaseCancelled:
            return "Purchase was cancelled"
        case .storeProblem:
            return "App Store is experiencing issues"
        case .purchaseNotAllowed:
            return "Purchases are not allowed on this device"
        case .purchaseInvalid:
            return "This purchase is not valid"
        case .networkError:
            return "Network error occurred during purchase"
        case .configurationError:
            return "Subscription service is not properly configured"
        case .noOfferingsAvailable:
            return "No subscription plans available"
        case .productNotFound:
            return "Subscription plan not found"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .purchaseFailed:
            return "Please try again or contact support"
        case .purchaseCancelled:
            return "You can try the purchase again anytime"
        case .storeProblem:
            return "Please try again later"
        case .purchaseNotAllowed:
            return "Check your device restrictions in Settings"
        case .purchaseInvalid:
            return "Please contact support"
        case .networkError:
            return "Check your internet connection"
        case .configurationError:
            return "Please restart the app and try again"
        case .noOfferingsAvailable:
            return "Please check your internet connection"
        case .productNotFound:
            return "Please refresh and try again"
        }
    }
}

enum PremiumFeature {
    case unlimitedGrants
    case aiProposalGeneration
    case teamCollaboration
    case advancedAnalytics
    case prioritySupport
    case customIntegrations
    case complianceChecker
    case exportOptions
}

struct Configuration {
    // Product identifiers matching RevenueCat dashboard configuration
    struct Products {
        static let monthlySubscription = "grantwise_monthly"  // $19.99/month
        static let annualSubscription = "grantwise_annual"    // $199/year ($16.58/mo)
        static let lifetimeAccess = "grantwise_lifetime"      // $499 one-time
    }
    
    // Entitlement identifiers
    struct Entitlements {
        static let premium = "premium"  // Main premium entitlement
    }
}