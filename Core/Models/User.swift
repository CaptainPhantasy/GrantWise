import Foundation

class User: Identifiable, Codable, ObservableObject {
    let id: UUID
    var email: String
    var fullName: String
    var organizationName: String?
    var organizationType: OrganizationType?
    var subscriptionTier: SubscriptionTier
    var subscriptionStatus: SubscriptionStatus
    var onboardingCompleted: Bool
    var preferences: UserPreferences
    var profile: UserProfile
    var createdDate: Date
    var lastActiveDate: Date
    
    init(
        id: UUID = UUID(),
        email: String,
        fullName: String,
        organizationName: String? = nil,
        organizationType: OrganizationType? = nil,
        subscriptionTier: SubscriptionTier = .free,
        subscriptionStatus: SubscriptionStatus = .active,
        onboardingCompleted: Bool = false,
        preferences: UserPreferences = UserPreferences(),
        profile: UserProfile = UserProfile(),
        createdDate: Date = Date(),
        lastActiveDate: Date = Date()
    ) {
        self.id = id
        self.email = email
        self.fullName = fullName
        self.organizationName = organizationName
        self.organizationType = organizationType
        self.subscriptionTier = subscriptionTier
        self.subscriptionStatus = subscriptionStatus
        self.onboardingCompleted = onboardingCompleted
        self.preferences = preferences
        self.profile = profile
        self.createdDate = createdDate
        self.lastActiveDate = lastActiveDate
    }
}

struct UserProfile: Codable {
    var bio: String = ""
    var expertise: [String] = []
    var location: String = ""
    var phone: String = ""
    var linkedIn: String = ""
    var website: String = ""
    var yearsOfExperience: Int = 0
    var successfulGrants: Int = 0
    var totalAmountRaised: Double = 0
}

struct UserPreferences: Codable {
    var notificationsEnabled: Bool = true
    var emailNotifications: Bool = true
    var pushNotifications: Bool = true
    var reminderDaysBefore: Int = 7
    var preferredCategories: [GrantCategory] = []
    var minimumGrantAmount: Double = 0
    var maximumGrantAmount: Double = 1000000
    var autoSaveInterval: Int = 30
    var showTutorials: Bool = true
    var theme: AppTheme = .system
}

enum OrganizationType: String, CaseIterable, Codable {
    case nonprofit = "Nonprofit"
    case school = "School/Educational Institution"
    case government = "Government Agency"
    case individual = "Individual/Community Advocate"
    case smallBusiness = "Small Business"
    case startup = "Startup"
    case other = "Other"
}

enum SubscriptionTier: String, CaseIterable, Codable {
    case free = "Free"
    case starter = "Starter"
    case professional = "Professional"
    case team = "Team"
    case enterprise = "Enterprise"
    
    var monthlyPrice: Double {
        switch self {
        case .free: return 0
        case .starter: return 9.99
        case .professional: return 29.99
        case .team: return 79.99
        case .enterprise: return 199.99
        }
    }
    
    var displayName: String {
        return self.rawValue
    }
    
    var features: [String] {
        switch self {
        case .free:
            return ["3 grants per month", "Basic AI assistance", "1 proposal at a time"]
        case .starter:
            return ["10 grants per month", "Full AI assistance", "3 concurrent proposals", "Email support"]
        case .professional:
            return ["Unlimited grants", "Advanced AI features", "Unlimited proposals", "Priority support", "Team collaboration (3 users)"]
        case .team:
            return ["Everything in Professional", "10 team members", "Admin controls", "Analytics dashboard"]
        case .enterprise:
            return ["Unlimited everything", "Custom integrations", "Dedicated support", "SLA guarantee"]
        }
    }
}

enum SubscriptionStatus: String, Codable {
    case active = "Active"
    case trial = "Trial"
    case expired = "Expired"
    case cancelled = "Cancelled"
    case paused = "Paused"
}

enum AppTheme: String, CaseIterable, Codable {
    case light = "Light"
    case dark = "Dark"
    case system = "System"
}