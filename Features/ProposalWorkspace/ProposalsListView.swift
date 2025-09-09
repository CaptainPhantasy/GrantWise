import SwiftUI

struct ProposalsListView: View {
    @EnvironmentObject var appState: AppState
    @State private var proposals: [Proposal] = []
    @State private var showNewProposal = false
    @State private var selectedProposal: Proposal?
    
    var body: some View {
        NavigationStack {
            Group {
                if proposals.isEmpty {
                    EmptyProposalsView(showNewProposal: $showNewProposal)
                } else {
                    List(proposals) { proposal in
                        ProposalRowView(proposal: proposal)
                            .onTapGesture {
                                selectedProposal = proposal
                            }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Proposals")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showNewProposal = true }) {
                        Image(systemName: "plus")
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
        }
    }
    
    private func loadProposals() async {
        // Load proposals from DataManager
        // For now, use empty array
        proposals = []
    }
}

struct EmptyProposalsView: View {
    @Binding var showNewProposal: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Proposals Yet")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Start your first grant proposal to begin winning funding")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: { showNewProposal = true }) {
                Label("Create Proposal", systemImage: "plus.circle.fill")
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
        }
    }
}

struct ProposalRowView: View {
    let proposal: Proposal
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(proposal.title)
                .font(.headline)
            
            Text(proposal.organizationName)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            HStack {
                Label("\(Int(proposal.completionPercentage * 100))%", systemImage: "chart.pie.fill")
                    .font(.caption)
                    .foregroundColor(.blue)
                
                Spacer()
                
                Text(proposal.lastModified, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    ProposalsListView()
        .environmentObject(AppState())
}