import Foundation
import SwiftData
import Observation

// MARK: - Grant Model
@Model
@Observable
final class Grant {
    // Core Properties
    var id: UUID = UUID()
    var title: String
    var grantNumber: String?
    var externalID: String? // For API integrations
    
    // Funder Information
    var funderName: String
    var funderType: FunderType
    var funderWebsite: String?
    var programOfficer: String?
    var programOfficerEmail: String?
    
    // Financial Details
    var minAmount: Decimal
    var maxAmount: Decimal
    var averageAward: Decimal?
    var matchingRequired: Bool = false
    var matchingPercentage: Double?
    
    // Timeline
    var openDate: Date?
    var deadline: Date
    var notificationDate: Date?
    var projectStartDate: Date?
    var projectEndDate: Date?
    
    // Eligibility
    var eligibilityRequirements: [String]
    var geographicRestrictions: [String]?
    var organizationTypes: [OrganizationType]
    var focusAreas: [String]
    
    // Metadata
    var source: DataSource
    var lastUpdated: Date
    var createdAt: Date
    var isActive: Bool = true
    
    // Relationships
    @Relationship(deleteRule: .cascade)
    var proposals: [Proposal]?
    
    @Relationship
    var savedByUsers: [User]?
    
    init(
        title: String,
        funderName: String,
        funderType: FunderType,
        minAmount: Decimal,
        maxAmount: Decimal,
        deadline: Date,
        eligibilityRequirements: [String],
        organizationTypes: [OrganizationType],
        focusAreas: [String],
        source: DataSource
    ) {
        self.title = title
        self.funderName = funderName
        self.funderType = funderType
        self.minAmount = minAmount
        self.maxAmount = maxAmount
        self.deadline = deadline
        self.eligibilityRequirements = eligibilityRequirements
        self.organizationTypes = organizationTypes
        self.focusAreas = focusAreas
        self.source = source
        self.lastUpdated = Date()
        self.createdAt = Date()
    }
}

// MARK: - Proposal Model
@Model
@Observable
final class Proposal {
    var id: UUID = UUID()
    var title: String
    var status: ProposalStatus
    var version: Int = 1
    
    // Content Sections
    var executiveSummary: ProposalSection?
    var organizationBackground: ProposalSection?
    var problemStatement: ProposalSection?
    var projectDescription: ProposalSection?
    var methodology: ProposalSection?
    var evaluationPlan: ProposalSection?
    var budget: BudgetSection?
    var timeline: TimelineSection?
    var sustainability: ProposalSection?
    var appendices: [Attachment]?
    
    // Compliance Tracking
    var complianceChecks: [ComplianceItem]
    var wordCount: Int = 0
    var pageCount: Int = 0
    
    // Collaboration
    var lastEditedBy: String?
    var lastEditedAt: Date
    var collaborators: [String]?
    
    // Metadata
    var createdAt: Date
    var submittedAt: Date?
    var dueDate: Date
    
    // AI Assistance Tracking
    var aiSuggestionsUsed: Int = 0
    var aiGeneratedContent: [String: String]? // section: content mapping
    
    // Relationships
    @Relationship(inverse: \Grant.proposals)
    var grant: Grant?
    
    @Relationship(inverse: \User.proposals)
    var owner: User?
    
    init(
        title: String,
        status: ProposalStatus = .draft,
        dueDate: Date,
        grant: Grant? = nil,
        owner: User? = nil
    ) {
        self.title = title
        self.status = status
        self.dueDate = dueDate
        self.grant = grant
        self.owner = owner
        self.complianceChecks = []
        self.createdAt = Date()
        self.lastEditedAt = Date()
    }
}

// MARK: - User Model
@Model
@Observable
final class User {
    var id: UUID = UUID()
    var email: String
    var name: String
    var role: UserRole
    
    // Organization Information
    var organizationName: String
    var organizationType: OrganizationType
    var ein: String? // Employer Identification Number
    var organizationWebsite: String?
    var organizationMission: String?
    
    // Profile
    var title: String?
    var department: String?
    var phone: String?
    var timezone: String = TimeZone.current.identifier
    
    // Preferences
    var notificationPreferences: NotificationPreferences
    var searchPreferences: SearchPreferences
    var focusAreas: [String]
    var grantAmountRange: ClosedRange<Decimal>?
    
    // History & Analytics
    var successRate: Double = 0.0
    var totalGrantsWon: Int = 0
    var totalAmountWon: Decimal = 0
    var averageProposalScore: Double?
    
    // Subscription
    var subscriptionTier: SubscriptionTier
    var subscriptionStartDate: Date?
    var subscriptionEndDate: Date?
    
    // Metadata
    var createdAt: Date
    var lastLoginAt: Date?
    var isActive: Bool = true
    
    // Relationships
    @Relationship
    var proposals: [Proposal]?
    
    @Relationship(inverse: \Grant.savedByUsers)
    var savedGrants: [Grant]?
    
    init(
        email: String,
        name: String,
        organizationName: String,
        organizationType: OrganizationType,
        role: UserRole = .grantWriter,
        subscriptionTier: SubscriptionTier = .free
    ) {
        self.email = email
        self.name = name
        self.organizationName = organizationName
        self.organizationType = organizationType
        self.role = role
        self.subscriptionTier = subscriptionTier
        self.notificationPreferences = NotificationPreferences()
        self.searchPreferences = SearchPreferences()
        self.focusAreas = []
        self.createdAt = Date()
    }
}

// MARK: - Supporting Models

@Model
final class ProposalSection {
    var id: UUID = UUID()
    var type: SectionType
    var content: String
    var wordCount: Int
    var lastModified: Date
    var isComplete: Bool = false
    var aiAssisted: Bool = false
    
    init(type: SectionType, content: String = "") {
        self.type = type
        self.content = content
        self.wordCount = content.split(separator: " ").count
        self.lastModified = Date()
    }
}

@Model
final class BudgetSection {
    var id: UUID = UUID()
    var lineItems: [BudgetLineItem]
    var totalDirect: Decimal
    var totalIndirect: Decimal
    var indirectRate: Double
    var budgetNarrative: String?
    var matchingFunds: Decimal?
    
    init() {
        self.lineItems = []
        self.totalDirect = 0
        self.totalIndirect = 0
        self.indirectRate = 0
    }
}

@Model
final class BudgetLineItem {
    var id: UUID = UUID()
    var category: BudgetCategory
    var description: String
    var amount: Decimal
    var justification: String?
    
    init(category: BudgetCategory, description: String, amount: Decimal) {
        self.category = category
        self.description = description
        self.amount = amount
    }
}

@Model
final class TimelineSection {
    var id: UUID = UUID()
    var milestones: [Milestone]
    var ganttChartData: Data? // For visual representation
    
    init() {
        self.milestones = []
    }
}

@Model
final class Milestone {
    var id: UUID = UUID()
    var title: String
    var description: String?
    var startDate: Date
    var endDate: Date
    var deliverables: [String]
    var responsibleParty: String?
    
    init(title: String, startDate: Date, endDate: Date) {
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
        self.deliverables = []
    }
}

@Model
final class ComplianceItem {
    var id: UUID = UUID()
    var requirement: String
    var isMet: Bool
    var notes: String?
    var section: SectionType?
    
    init(requirement: String, isMet: Bool = false) {
        self.requirement = requirement
        self.isMet = isMet
    }
}

@Model
final class Attachment {
    var id: UUID = UUID()
    var fileName: String
    var fileType: String
    var fileSize: Int64
    var uploadDate: Date
    var fileData: Data?
    var cloudURL: String?
    
    init(fileName: String, fileType: String, fileSize: Int64) {
        self.fileName = fileName
        self.fileType = fileType
        self.fileSize = fileSize
        self.uploadDate = Date()
    }
}

// MARK: - Preference Models

struct NotificationPreferences: Codable {
    var emailEnabled: Bool = true
    var pushEnabled: Bool = true
    var deadlineReminders: Bool = true
    var reminderDaysBefore: Int = 7
    var newGrantAlerts: Bool = true
    var proposalStatusUpdates: Bool = true
    var weeklyDigest: Bool = false
}

struct SearchPreferences: Codable {
    var defaultSortBy: SortOption = .deadline
    var showExpiredGrants: Bool = false
    var autoSaveSearches: Bool = true
    var resultLimit: Int = 50
}

// MARK: - Enumerations

enum FunderType: String, Codable, CaseIterable {
    case federal = "Federal"
    case state = "State"
    case foundation = "Foundation"
    case corporate = "Corporate"
    case local = "Local"
    case international = "International"
}

enum OrganizationType: String, Codable, CaseIterable {
    case nonprofit = "501(c)(3)"
    case university = "University"
    case schoolDistrict = "School District"
    case government = "Government"
    case forProfit = "For-Profit"
    case tribal = "Tribal Organization"
    case other = "Other"
}

enum ProposalStatus: String, Codable, CaseIterable {
    case draft = "Draft"
    case inProgress = "In Progress"
    case review = "Under Review"
    case submitted = "Submitted"
    case awarded = "Awarded"
    case rejected = "Rejected"
    case withdrawn = "Withdrawn"
}

enum UserRole: String, Codable, CaseIterable {
    case admin = "Administrator"
    case grantWriter = "Grant Writer"
    case reviewer = "Reviewer"
    case viewer = "Viewer"
    case organizationAdmin = "Organization Admin"
}

enum SubscriptionTier: String, Codable, CaseIterable {
    case free = "Free"
    case starter = "Starter"
    case professional = "Professional"
    case enterprise = "Enterprise"
}

enum SectionType: String, Codable, CaseIterable {
    case executiveSummary = "Executive Summary"
    case organizationBackground = "Organization Background"
    case problemStatement = "Problem Statement"
    case projectDescription = "Project Description"
    case methodology = "Methodology"
    case evaluationPlan = "Evaluation Plan"
    case budget = "Budget"
    case timeline = "Timeline"
    case sustainability = "Sustainability"
    case appendices = "Appendices"
}

enum BudgetCategory: String, Codable, CaseIterable {
    case personnel = "Personnel"
    case fringe = "Fringe Benefits"
    case travel = "Travel"
    case equipment = "Equipment"
    case supplies = "Supplies"
    case contractual = "Contractual"
    case other = "Other"
    case indirect = "Indirect Costs"
}

enum DataSource: String, Codable, CaseIterable {
    case grantsGov = "Grants.gov"
    case foundationDirectory = "Foundation Directory"
    case stateDatabase = "State Database"
    case manual = "Manual Entry"
    case imported = "Imported"
}

enum SortOption: String, Codable, CaseIterable {
    case deadline = "Deadline"
    case amount = "Amount"
    case relevance = "Relevance"
    case dateAdded = "Date Added"
}

// MARK: - API Integration Protocols

protocol GrantDataSource {
    func fetchGrants(criteria: SearchCriteria) async throws -> [Grant]
    func fetchGrantDetails(id: String) async throws -> Grant
    func syncGrants() async throws
}

struct SearchCriteria {
    var keywords: [String]?
    var funderTypes: [FunderType]?
    var minAmount: Decimal?
    var maxAmount: Decimal?
    var deadlineRange: ClosedRange<Date>?
    var focusAreas: [String]?
    var eligibleOrganizationTypes: [OrganizationType]?
}

// MARK: - Core Data Migration Support

extension Grant {
    var coreDataRepresentation: [String: Any] {
        [
            "id": id.uuidString,
            "title": title,
            "funderName": funderName,
            "deadline": deadline,
            "minAmount": NSDecimalNumber(decimal: minAmount),
            "maxAmount": NSDecimalNumber(decimal: maxAmount)
        ]
    }
}

extension Proposal {
    var coreDataRepresentation: [String: Any] {
        [
            "id": id.uuidString,
            "title": title,
            "status": status.rawValue,
            "dueDate": dueDate,
            "createdAt": createdAt
        ]
    }
}

extension User {
    var coreDataRepresentation: [String: Any] {
        [
            "id": id.uuidString,
            "email": email,
            "name": name,
            "organizationName": organizationName
        ]
    }
}