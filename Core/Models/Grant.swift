import Foundation

class Grant: Identifiable, Codable, ObservableObject {
    let id: UUID
    var title: String
    var organization: String
    var amount: GrantAmount
    var deadline: Date
    var category: GrantCategory
    var eligibility: [String]
    var description: String
    var applicationURL: String
    var requirements: [String]
    var matchScore: Double?
    var tags: [String]
    var isFavorite: Bool
    var status: ApplicationStatus
    var funder: String?
    var fundingAmountRange: String?
    var summary: String?
    
    init(
        id: UUID = UUID(),
        title: String,
        organization: String,
        amount: GrantAmount,
        deadline: Date,
        category: GrantCategory,
        eligibility: [String] = [],
        description: String,
        applicationURL: String,
        requirements: [String] = [],
        matchScore: Double? = nil,
        tags: [String] = [],
        isFavorite: Bool = false,
        status: ApplicationStatus = .notStarted,
        funder: String? = nil,
        fundingAmountRange: String? = nil,
        summary: String? = nil
    ) {
        self.id = id
        self.title = title
        self.organization = organization
        self.amount = amount
        self.deadline = deadline
        self.category = category
        self.eligibility = eligibility
        self.description = description
        self.applicationURL = applicationURL
        self.requirements = requirements
        self.matchScore = matchScore
        self.tags = tags
        self.isFavorite = isFavorite
        self.status = status
        self.funder = funder ?? organization
        self.fundingAmountRange = fundingAmountRange ?? amount.displayString
        self.summary = summary ?? description
    }
}

struct GrantAmount: Codable {
    let min: Double
    let max: Double
    let average: Double?
    
    var displayString: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 0
        
        if min == max {
            return formatter.string(from: NSNumber(value: min)) ?? ""
        } else {
            let minStr = formatter.string(from: NSNumber(value: min)) ?? ""
            let maxStr = formatter.string(from: NSNumber(value: max)) ?? ""
            return "\(minStr) - \(maxStr)"
        }
    }
}

enum GrantCategory: String, CaseIterable, Codable {
    case education = "Education"
    case health = "Health & Wellness"
    case arts = "Arts & Culture"
    case environment = "Environment"
    case community = "Community Development"
    case technology = "Technology & Innovation"
    case socialServices = "Social Services"
    case youthPrograms = "Youth Programs"
    case seniorServices = "Senior Services"
    case veterans = "Veterans Affairs"
    case housing = "Housing & Shelter"
    case youth = "Youth"  // Added for GrantsGovService compatibility
    case other = "Other"
    
    var icon: String {
        switch self {
        case .education: return "graduationcap.fill"
        case .health: return "heart.fill"
        case .arts: return "paintbrush.fill"
        case .environment: return "leaf.fill"
        case .community: return "person.3.fill"
        case .technology: return "cpu"
        case .socialServices: return "hands.sparkles.fill"
        case .youthPrograms, .youth: return "figure.2.and.child.holdinghands"
        case .seniorServices: return "figure.walk.motion"
        case .veterans: return "flag.fill"
        case .housing: return "house.fill"
        case .other: return "square.grid.2x2.fill"
        }
    }
}

enum ApplicationStatus: String, CaseIterable, Codable {
    case notStarted = "Not Started"
    case inProgress = "In Progress"
    case draft = "Draft"
    case readyToSubmit = "Ready to Submit"
    case submitted = "Submitted"
    case underReview = "Under Review"
    case approved = "Approved"
    case rejected = "Rejected"
    
    var color: String {
        switch self {
        case .notStarted: return "gray"
        case .inProgress, .draft: return "blue"
        case .readyToSubmit: return "orange"
        case .submitted, .underReview: return "purple"
        case .approved: return "green"
        case .rejected: return "red"
        }
    }
}