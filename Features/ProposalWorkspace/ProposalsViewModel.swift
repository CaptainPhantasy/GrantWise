import Foundation
import SwiftUI

class ProposalsViewModel: ObservableObject {
    @Published var proposals: [Proposal] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    var activeProposals: [Proposal] {
        proposals.filter { $0.status == .draft || $0.status == .inReview }
    }
    
    var submittedProposals: [Proposal] {
        proposals.filter { $0.status == .submitted }
    }
    
    init() {
        loadProposals()
    }
    
    func loadProposals() {
        // For now, load mock data
        loadMockProposals()
    }
    
    private func loadMockProposals() {
        // Create some sample proposals for testing
        let sampleGrant = UUID()
        
        proposals = [
            Proposal(
                grantId: sampleGrant,
                title: "Community Health Initiative",
                organizationName: "Local Health Foundation",
                completionPercentage: 0.75,
                status: .draft
            ),
            Proposal(
                grantId: sampleGrant,
                title: "Youth Education Program",
                organizationName: "Education First",
                completionPercentage: 0.45,
                status: .inReview
            )
        ]
    }
    
    func createNewProposal() {
        // Handle new proposal creation
    }
    
    func deleteProposal(_ proposal: Proposal) {
        proposals.removeAll { $0.id == proposal.id }
    }
    
    func refreshProposals() async {
        isLoading = true
        // Simulate network delay
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        loadProposals()
        isLoading = false
    }
}
