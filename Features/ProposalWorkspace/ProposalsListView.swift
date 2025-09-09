import SwiftUI

struct ProposalsListView: View {
    @EnvironmentObject var appState: AppState
    @State private var proposals: [Proposal] = []
    @State private var showNewProposal = false
    @State private var selectedProposal: Proposal?
    @State private var isLoading = false
    @State private var searchText = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                if proposals.isEmpty && !isLoading {
                    EmptyProposalsView(showNewProposal: $showNewProposal)
                } else {
                    ProposalsList(
                        proposals: filteredProposals,
                        selectedProposal: $selectedProposal,
                        onRefresh: loadProposals
                    )
                }
                
                if isLoading {
                    LoadingOverlayView(message: "Loading your proposals...")
                }
            }
            .navigationTitle("Proposals")
            .searchable(text: $searchText, prompt: "Search proposals...")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showNewProposal = true }) {
                        Label("New Proposal", systemImage: "plus.circle.fill")
                            .symbolRenderingMode(.hierarchical)
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Menu {
                        Button("All Proposals") { }
                        Button("In Progress") { }
                        Button("Completed") { }
                        Button("Submitted") { }
                    } label: {
                        Label("Filter", systemImage: "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .sheet(isPresented: $showNewProposal) {
                NewProposalView()
            }
            .sheet(item: $selectedProposal) { proposal in
                NavigationStack {
                    ProposalWorkspaceView(proposal: proposal)
                }
            }
            .task {
                await loadProposals()
            }
            .refreshable {
                await loadProposals()
            }
        }
    }
    
    private var filteredProposals: [Proposal] {
        if searchText.isEmpty {
            return proposals
        } else {
            return proposals.filter { proposal in
                proposal.title.localizedCaseInsensitiveContains(searchText) ||
                proposal.organizationName.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    private func loadProposals() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Simulate loading delay for better UX
            try await Task.sleep(nanoseconds: 500_000_000)
            // Load proposals from DataManager
            // For now, use empty array
            proposals = []
        } catch {
            // Handle error silently for now
        }
    }
}

struct ProposalsList: View {
    let proposals: [Proposal]
    @Binding var selectedProposal: Proposal?
    let onRefresh: () async -> Void
    
    var body: some View {
        List(proposals) { proposal in
            ProposalRowView(proposal: proposal)
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                .listRowSeparator(.hidden)
                .onTapGesture {
                    selectedProposal = proposal
                }
        }
        .listStyle(.plain)
        .refreshable {
            await onRefresh()
        }
    }
}

struct EmptyProposalsView: View {
    @Binding var showNewProposal: Bool
    
    var body: some View {
        VStack(spacing: 32) {
            VStack(spacing: 20) {
                Image(systemName: "doc.text.below.ecg")
                    .font(.system(size: 72, weight: .light))
                    .foregroundStyle(.secondary.opacity(0.6))
                
                VStack(spacing: 12) {
                    Text("Ready to Win Grants?")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text("Create your first proposal and let our AI help you craft compelling grant applications that stand out to funders.")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                        .lineSpacing(2)
                }
            }
            
            VStack(spacing: 16) {
                Button(action: { showNewProposal = true }) {
                    Label("Start My First Proposal", systemImage: "plus.circle.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 50)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.horizontal, 32)
                
                HStack(spacing: 24) {
                    FeatureHighlight(
                        icon: "brain.filled.head.profile",
                        title: "AI-Powered",
                        description: "Smart writing assistance"
                    )
                    
                    FeatureHighlight(
                        icon: "checkmark.seal",
                        title: "Compliance",
                        description: "Automated checking"
                    )
                    
                    FeatureHighlight(
                        icon: "person.3",
                        title: "Collaboration",
                        description: "Team-friendly"
                    )
                }
                .padding(.top, 8)
            }
        }
        .padding(40)
    }
}

struct FeatureHighlight: View {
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

struct ProposalRowView: View {
    let proposal: Proposal
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(proposal.title)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(2)
                    
                    Text(proposal.organizationName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 16) {
                        CompletionBadge(percentage: proposal.completionPercentage)
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("Last modified")
                                .font(.caption2)
                                .foregroundColor(.secondary.opacity(0.6))
                            
                            Text(proposal.lastModified, style: .date)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary.opacity(0.6))
            }
            .padding(16)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
    }
}

struct CompletionBadge: View {
    let percentage: Double
    
    var body: some View {
        HStack(spacing: 6) {
            ZStack {
                Circle()
                    .stroke(Color(.systemGray5), lineWidth: 2)
                    .frame(width: 20, height: 20)
                
                Circle()
                    .trim(from: 0, to: percentage)
                    .stroke(progressColor, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    .frame(width: 20, height: 20)
                    .rotationEffect(.degrees(-90))
            }
            
            Text("\(Int(percentage * 100))% complete")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    private var progressColor: Color {
        if percentage >= 0.8 { return .green }
        if percentage >= 0.5 { return .orange }
        return .blue
    }
}


#Preview {
    ProposalsListView()
        .environmentObject(AppState())
}