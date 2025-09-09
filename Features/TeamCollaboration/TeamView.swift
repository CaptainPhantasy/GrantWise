import SwiftUI

struct TeamView: View {
    @State private var teamMembers: [Collaborator] = Collaborator.sampleTeam
    @State private var showInviteSheet = false
    
    var body: some View {
        NavigationStack {
            List {
                Section("Active Team Members") {
                    ForEach(teamMembers) { member in
                        TeamMemberRow(member: member)
                    }
                }
                
                Section("Pending Invitations") {
                    if teamMembers.filter({ $0.lastActive == nil }).isEmpty {
                        Text("No pending invitations")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(teamMembers.filter { $0.lastActive == nil }) { member in
                            PendingInviteRow(member: member)
                        }
                    }
                }
            }
            .navigationTitle("Team")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showInviteSheet = true }) {
                        Label("Invite", systemImage: "person.badge.plus")
                    }
                }
            }
            .sheet(isPresented: $showInviteSheet) {
                InviteTeamMemberView()
            }
        }
    }
}

struct TeamMemberRow: View {
    let member: Collaborator
    
    var body: some View {
        HStack {
            Circle()
                .fill(Color.accentColor.opacity(0.2))
                .frame(width: 40, height: 40)
                .overlay(
                    Text(member.name.prefix(2).uppercased())
                        .font(.caption)
                        .fontWeight(.semibold)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(member.name)
                    .font(.headline)
                
                HStack {
                    Text(member.role.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(roleColor.opacity(0.2))
                        .foregroundColor(roleColor)
                        .cornerRadius(4)
                    
                    if let lastActive = member.lastActive {
                        Text("Active \(lastActive.formatted(.relative(presentation: .named)))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
    
    private var roleColor: Color {
        switch member.role {
        case .owner: return .purple
        case .editor: return .blue
        case .reviewer: return .orange
        case .viewer: return .gray
        }
    }
}

struct PendingInviteRow: View {
    let member: Collaborator
    
    var body: some View {
        HStack {
            Image(systemName: "envelope")
                .foregroundColor(.orange)
            
            VStack(alignment: .leading) {
                Text(member.email)
                    .font(.subheadline)
                
                Text("Invitation sent")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button("Resend") {
                
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
    }
}

struct InviteTeamMemberView: View {
    @State private var email = ""
    @State private var role = CollaboratorRole.reviewer
    @State private var message = ""
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Invite Details") {
                    TextField("Email Address", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    
                    Picker("Role", selection: $role) {
                        ForEach(CollaboratorRole.allCases, id: \.self) { role in
                            Text(role.rawValue).tag(role)
                        }
                    }
                }
                
                Section("Personal Message (Optional)") {
                    TextEditor(text: $message)
                        .frame(minHeight: 100)
                }
                
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Permissions for \(role.rawValue)", systemImage: "lock.shield")
                            .font(.headline)
                        
                        ForEach(permissionsForRole(role), id: \.self) { permission in
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                    .font(.caption)
                                
                                Text(permission.rawValue)
                                    .font(.subheadline)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Invite Team Member")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Send Invite") {
                        sendInvite()
                        dismiss()
                    }
                    .disabled(email.isEmpty)
                }
            }
        }
    }
    
    private func permissionsForRole(_ role: CollaboratorRole) -> [Permission] {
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
    
    private func sendInvite() {
        
    }
}

extension Collaborator {
    static var sampleTeam: [Collaborator] {
        [
            Collaborator(
                name: "Sarah Johnson",
                email: "sarah@example.com",
                role: .owner,
                permissions: Set([.read, .write, .delete, .share, .export]),
                lastActive: Date()
            ),
            Collaborator(
                name: "Mike Chen",
                email: "mike@example.com",
                role: .editor,
                permissions: Set([.read, .write, .export]),
                lastActive: Date().addingTimeInterval(-3600)
            ),
            Collaborator(
                name: "Emily Davis",
                email: "emily@example.com",
                role: .reviewer,
                permissions: Set([.read, .export]),
                lastActive: Date().addingTimeInterval(-86400)
            )
        ]
    }
}