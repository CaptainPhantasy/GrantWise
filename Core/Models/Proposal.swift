import Foundation

class Proposal: Identifiable, Codable, ObservableObject, Hashable {
    let id: UUID
    var grantId: UUID
    var title: String
    var organizationName: String
    var sections: [ProposalSection]
    var createdDate: Date
    var lastModified: Date
    var completionPercentage: Double
    var complianceScore: Double?
    var aiGeneratedContent: [String: String]
    var collaborators: [Collaborator]
    var version: Int
    var status: ProposalStatus
    
    init(
        id: UUID = UUID(),
        grantId: UUID,
        title: String,
        organizationName: String,
        sections: [ProposalSection] = [],
        createdDate: Date = Date(),
        lastModified: Date = Date(),
        completionPercentage: Double = 0,
        complianceScore: Double? = nil,
        aiGeneratedContent: [String: String] = [:],
        collaborators: [Collaborator] = [],
        version: Int = 1,
        status: ProposalStatus = .draft
    ) {
        self.id = id
        self.grantId = grantId
        self.title = title
        self.organizationName = organizationName
        self.sections = sections
        self.createdDate = createdDate
        self.lastModified = lastModified
        self.completionPercentage = completionPercentage
        self.complianceScore = complianceScore
        self.aiGeneratedContent = aiGeneratedContent
        self.collaborators = collaborators
        self.version = version
        self.status = status
    }
    
    func updateCompletion() {
        let completedSections = sections.filter { $0.isComplete }.count
        completionPercentage = sections.isEmpty ? 0 : Double(completedSections) / Double(sections.count)
    }
    
    // MARK: - Hashable
    static func == (lhs: Proposal, rhs: Proposal) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

enum SectionType: String, CaseIterable, Codable {
    case projectDescription = "Project Description"
    case needsStatement = "Needs Statement"
    case goals = "Goals and Objectives"
    case methodology = "Methodology"
    case evaluation = "Evaluation"
    case budget = "Budget"
    case sustainability = "Sustainability"
    case timeline = "Timeline"
    case personnel = "Personnel"
    case organization = "Organization Background"
    case appendices = "Appendices"
    case custom = "Custom Section"
}

struct ProposalSection: Identifiable, Codable {
    let id: UUID
    var title: String
    var type: SectionType
    var content: String
    var isRequired: Bool
    var wordLimit: Int?
    var currentWordCount: Int
    var isComplete: Bool
    var aiSuggestions: [String]
    var notes: String
    var lastEditedBy: String?
    var lastEditedDate: Date?
    
    init(
        id: UUID = UUID(),
        title: String,
        type: SectionType = .custom,
        content: String = "",
        isRequired: Bool = true,
        wordLimit: Int? = nil,
        currentWordCount: Int = 0,
        isComplete: Bool = false,
        aiSuggestions: [String] = [],
        notes: String = "",
        lastEditedBy: String? = nil,
        lastEditedDate: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.type = type
        self.content = content
        self.isRequired = isRequired
        self.wordLimit = wordLimit
        self.currentWordCount = currentWordCount
        self.isComplete = isComplete
        self.aiSuggestions = aiSuggestions
        self.notes = notes
        self.lastEditedBy = lastEditedBy
        self.lastEditedDate = lastEditedDate
    }
    
    static func defaultSections() -> [ProposalSection] {
        [
            ProposalSection(title: "Project Description", type: .projectDescription, isRequired: true, wordLimit: 500),
            ProposalSection(title: "Needs Statement", type: .needsStatement, isRequired: true, wordLimit: 300),
            ProposalSection(title: "Goals and Objectives", type: .goals, isRequired: true, wordLimit: 400),
            ProposalSection(title: "Methodology", type: .methodology, isRequired: true, wordLimit: 600),
            ProposalSection(title: "Evaluation", type: .evaluation, isRequired: true, wordLimit: 400),
            ProposalSection(title: "Budget", type: .budget, isRequired: true, wordLimit: 500),
            ProposalSection(title: "Sustainability", type: .sustainability, isRequired: false, wordLimit: 300),
            ProposalSection(title: "Timeline", type: .timeline, isRequired: true, wordLimit: 300),
            ProposalSection(title: "Personnel", type: .personnel, isRequired: false, wordLimit: 400),
            ProposalSection(title: "Organization Background", type: .organization, isRequired: true, wordLimit: 400)
        ]
    }
}

enum ProposalStatus: String, CaseIterable, Codable {
    case draft = "Draft"
    case inReview = "In Review"
    case readyToSubmit = "Ready to Submit"
    case submitted = "Submitted"
    case archived = "Archived"
}

struct Collaborator: Identifiable, Codable {
    let id: UUID
    var name: String
    var email: String
    var role: CollaboratorRole
    var permissions: Set<Permission>
    var avatarURL: String?
    var lastActive: Date?
    
    init(
        id: UUID = UUID(),
        name: String,
        email: String,
        role: CollaboratorRole,
        permissions: Set<Permission> = [],
        avatarURL: String? = nil,
        lastActive: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.role = role
        self.permissions = permissions
        self.avatarURL = avatarURL
        self.lastActive = lastActive
    }
}

enum CollaboratorRole: String, CaseIterable, Codable {
    case owner = "Owner"
    case editor = "Editor"
    case reviewer = "Reviewer"
    case viewer = "Viewer"
}

enum Permission: String, CaseIterable, Codable {
    case read = "View proposals"
    case write = "Edit proposals"
    case delete = "Delete proposals"
    case share = "Share proposals"
    case export = "Export proposals"
}