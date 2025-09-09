import SwiftUI

struct TeamView: View {
    @State private var teamMembers: [Collaborator] = Collaborator.sampleTeam
    @State private var showInviteSheet = false
    @State private var isLoading = false
    @State private var searchText = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                if teamMembers.isEmpty && !isLoading {
                    TeamEmptyState(showInviteSheet: $showInviteSheet)
                } else {
                    List {
                        if !activeMembers.isEmpty {
                            Section {
                                ForEach(activeMembers) { member in
                                    TeamMemberRow(member: member)
                                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                                }
                            } header: {
                                SectionHeaderView(
                                    title: "Team Members",
                                    count: activeMembers.count,
                                    systemImage: "person.3.fill"
                                )
                            }
                        }
                        
                        if !pendingInvites.isEmpty {
                            Section {
                                ForEach(pendingInvites) { member in
                                    PendingInviteRow(member: member)
                                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                                }
                            } header: {
                                SectionHeaderView(
                                    title: "Pending Invitations",
                                    count: pendingInvites.count,
                                    systemImage: "envelope.fill"
                                )
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .searchable(text: $searchText, prompt: "Search team members...")
                }
                
                if isLoading {
                    LoadingOverlayView(message: "Loading team...")
                }
            }
            .navigationTitle("Team")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Invite Team Member") {
                            showInviteSheet = true
                        }
                        .disabled(teamMembers.count >= 10) // Example limit
                        
                        Button("Manage Permissions") { }
                        
                        Divider()
                        
                        Button("Export Team List") { }
                    } label: {
                        Label("Team Actions", systemImage: "ellipsis.circle")
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showInviteSheet = true }) {
                        Label("Invite", systemImage: "person.badge.plus")
                            .symbolRenderingMode(.hierarchical)
                    }
                }
            }
            .task {
                await loadTeamMembers()
            }
            .refreshable {
                await loadTeamMembers()
            }
            .sheet(isPresented: $showInviteSheet) {
                InviteTeamMemberView()
            }
        }
    }
    
    private var activeMembers: [Collaborator] {
        let filtered = teamMembers.filter { $0.lastActive != nil }
        if searchText.isEmpty {
            return filtered
        } else {
            return filtered.filter { member in
                member.name.localizedCaseInsensitiveContains(searchText) ||
                member.email.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    private var pendingInvites: [Collaborator] {
        teamMembers.filter { $0.lastActive == nil }
    }
    
    private func loadTeamMembers() async {
        isLoading = true
        defer { isLoading = false }
        
        // Simulate loading
        try? await Task.sleep(nanoseconds: 500_000_000)
        
        // In real app, load from data source
        teamMembers = Collaborator.sampleTeam
    }
}

struct SectionHeaderView: View {
    let title: String
    let count: Int
    let systemImage: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.caption)
                .foregroundColor(.accentColor)
            
            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)
            
            Text("\(count)")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color(.systemGray5))
                .cornerRadius(8)
            
            Spacer()
        }
        .padding(.horizontal, 4)
    }
}

struct TeamMemberRow: View {
    let member: Collaborator
    
    var body: some View {
        HStack(spacing: 12) {
            // Avatar with improved styling
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [roleColor.opacity(0.8), roleColor.opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 48, height: 48)
                
                Text(member.name.prefix(2).uppercased())
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(member.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                HStack(spacing: 8) {
                    RoleBadge(role: member.role, color: roleColor)
                    
                    if let lastActive = member.lastActive {
                        ActivityIndicator(lastActive: lastActive)
                    }
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary.opacity(0.6))
            }
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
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

struct RoleBadge: View {
    let role: CollaboratorRole
    let color: Color
    
    var body: some View {
        Text(role.rawValue)
            .font(.caption)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .foregroundColor(color)
            .cornerRadius(6)
    }
}

struct ActivityIndicator: View {
    let lastActive: Date
    
    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(activityColor)
                .frame(width: 6, height: 6)
            
            Text(activityText)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
    
    private var activityColor: Color {
        let hoursSinceActive = Date().timeIntervalSince(lastActive) / 3600
        if hoursSinceActive < 1 { return .green }
        if hoursSinceActive < 24 { return .orange }
        return .gray
    }
    
    private var activityText: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: lastActive, relativeTo: Date())
    }
}

struct PendingInviteRow: View {
    let member: Collaborator
    @State private var isResending = false
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.2))
                    .frame(width: 48, height: 48)
                
                Image(systemName: "envelope.fill")
                    .font(.title3)
                    .foregroundColor(.orange)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(member.email)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                
                HStack(spacing: 8) {
                    Text("Invitation pending")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    RoleBadge(role: member.role, color: Color.orange)
                }
            }
            
            Spacer()
            
            Button(action: resendInvitation) {
                if isResending {
                    ProgressView()
                        .scaleEffect(0.8)
                } else {
                    Text("Resend")
                }
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .disabled(isResending)
        }
        .padding(.vertical, 8)
    }
    
    private func resendInvitation() {
        isResending = true
        // Simulate network call
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            isResending = false
        }
    }
}

struct TeamEmptyState: View {
    @Binding var showInviteSheet: Bool
    
    var body: some View {
        VStack(spacing: 32) {
            VStack(spacing: 20) {
                Image(systemName: "person.3.sequence.fill")
                    .font(.system(size: 72, weight: .light))
                    .foregroundStyle(.tertiary)
                    .symbolEffect(.variableColor.iterative, options: .repeating)
                
                VStack(spacing: 12) {
                    Text("Build Your Dream Team")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text("Collaborate with colleagues, reviewers, and stakeholders to create winning grant proposals together.")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                        .lineSpacing(2)
                }
            }
            
            VStack(spacing: 20) {
                Button(action: { showInviteSheet = true }) {
                    Label("Invite Your First Team Member", systemImage: "person.badge.plus")
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 50)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.horizontal, 32)
                
                HStack(spacing: 24) {
                    CollaborationFeature(
                        icon: "bubble.left.and.bubble.right.fill",
                        title: "Real-time",
                        description: "Live collaboration"
                    )
                    
                    CollaborationFeature(
                        icon: "eye.fill",
                        title: "Reviews",
                        description: "Smart feedback"
                    )
                    
                    CollaborationFeature(
                        icon: "lock.shield.fill",
                        title: "Secure",
                        description: "Role-based access"
                    )
                }
            }
        }
        .padding(40)
    }
}

struct CollaborationFeature: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.accentColor)
            
            VStack(spacing: 2) {
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                
                Text(description)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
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