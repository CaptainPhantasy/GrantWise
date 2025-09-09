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
        #if DEBUG
        Purchases.logLevel = .debug
        #endif
        
        Purchases.configure(withAPIKey: Configuration.revenueCatAPIKey)
        
        Task {
            await fetchOfferings()
            await refreshCustomerInfo()
        }
        
        Purchases.shared.delegate = self
    }
    
    func fetchOfferings() async {
        do {
            let offerings = try await Purchases.shared.offerings()
            self.currentOffering = offerings.current
        } catch {
            print("Error fetching offerings: \(error)")
        }
    }
    
    func refreshCustomerInfo() async {
        do {
            let info = try await Purchases.shared.customerInfo()
            self.customerInfo = info
            updateSubscriptionStatus(from: info)
        } catch {
            print("Error fetching customer info: \(error)")
        }
    }
    
    func purchase(package: Package) async throws -> PurchaseResult {
        do {
            let result = try await Purchases.shared.purchase(package: package)
            updateSubscriptionStatus(from: result.customerInfo)
            
            if result.userCancelled {
                return .cancelled
            } else {
                return .success(transaction: result.transaction)
            }
        } catch {
            throw PurchaseError.purchaseFailed(error)
        }
    }
    
    func restorePurchases() async throws {
        let info = try await Purchases.shared.restorePurchases()
        updateSubscriptionStatus(from: info)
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
    case noOfferingsAvailable
    case productNotFound
    
    var errorDescription: String? {
        switch self {
        case .purchaseFailed(let error):
            return "Purchase failed: \(error.localizedDescription)"
        case .noOfferingsAvailable:
            return "No subscription plans available"
        case .productNotFound:
            return "Subscription plan not found"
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
    static let revenueCatAPIKey: String = {
        #if DEBUG
        // Using the same key for debug and production for now
        return "sk_jRVtApVaKIwOcawQdxyAdOImdYkfs"
        #else
        // Production API key
        return "sk_jRVtApVaKIwOcawQdxyAdOImdYkfs"
        #endif
    }()
    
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
