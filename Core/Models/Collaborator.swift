import Foundation

struct Collaborator: Identifiable, Codable {
    let id: UUID
    var name: String
    var email: String
    var role: CollaboratorRole
    var permissions: [Permission]
    var lastActive: Date?
    
    init(
        id: UUID = UUID(),
        name: String,
        email: String,
        role: CollaboratorRole,
        permissions: [Permission] = [],
        lastActive: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.role = role
        self.permissions = permissions.isEmpty ? Self.defaultPermissions(for: role) : permissions
        self.lastActive = lastActive
    }
    
    static func defaultPermissions(for role: CollaboratorRole) -> [Permission] {
        switch role {
        case .owner:
            return [.read, .write, .delete, .share, .export]
        case .editor:
            return [.read, .write, .export]
        case .reviewer:
            return [.read, .export]
        case .viewer:
            return [.read]
        }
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