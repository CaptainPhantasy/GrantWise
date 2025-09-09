import Foundation
import SwiftUI

@MainActor
class ProposalWorkspaceViewModel: ObservableObject {
    @Published var proposal: Proposal
    @Published var autoSaveEnabled = true
    @Published var currentSection: ProposalSection?
    private var autoSaveTimer: Timer?
    
    init(proposal: Proposal) {
        self.proposal = proposal
        startAutoSave()
    }
    
    deinit {
        autoSaveTimer?.invalidate()
    }
    
    func toggleAutoSave() {
        autoSaveEnabled.toggle()
        if autoSaveEnabled {
            startAutoSave()
        } else {
            autoSaveTimer?.invalidate()
        }
    }
    
    private func startAutoSave() {
        autoSaveTimer?.invalidate()
        autoSaveTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { _ in
            Task {
                await self.autoSave()
            }
        }
    }
    
    func saveSection(_ section: ProposalSection) async {
        proposal.lastModified = Date()
        proposal.updateCompletion()
        
        await save()
    }
    
    func updateSection(_ section: ProposalSection, with content: String) {
        if let index = proposal.sections.firstIndex(where: { $0.id == section.id }) {
            proposal.sections[index].content = content
            proposal.sections[index].currentWordCount = content.split(separator: " ").count
            proposal.sections[index].lastEditedDate = Date()
            proposal.lastModified = Date()
            proposal.updateCompletion()
        }
    }
    
    func shareProposal() {
        let shareLink = TeamService.shareProposal(proposal)
        
        // Present share sheet
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootViewController = windowScene.windows.first?.rootViewController {
            let activityVC = UIActivityViewController(
                activityItems: [shareLink],
                applicationActivities: nil
            )
            rootViewController.present(activityVC, animated: true)
        }
    }
    
    private func autoSave() async {
        guard autoSaveEnabled else { return }
        await save()
    }
    
    private func save() async {
        do {
            try await DataManager.shared.saveProposal(proposal)
        } catch {
            ErrorHandler.shared.handle(error)
        }
    }
}

struct GrantDetailView: View {
    let grant: Grant
    @State private var showProposalCreation = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(grant.title)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text(grant.organization)
                            .font(.title3)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Label(grant.category.rawValue, systemImage: grant.category.icon)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.accentColor.opacity(0.1))
                                .cornerRadius(8)
                            
                            Spacer()
                            
                            VStack(alignment: .trailing) {
                                Text(grant.amount.displayString)
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.green)
                                
                                if let average = grant.amount.average {
                                    Text("Avg: \(average, format: .currency(code: "USD"))")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Label("Deadline: \(grant.deadline.formatted(date: .abbreviated, time: .omitted))", systemImage: "calendar")
                            .font(.headline)
                            .foregroundColor(deadlineColor)
                        
                        if let matchScore = grant.matchScore {
                            HStack {
                                Label("Match Score", systemImage: "star.fill")
                                    .font(.headline)
                                
                                Spacer()
                                
                                Text("\(Int(matchScore * 100))%")
                                    .font(.title3)
                                    .fontWeight(.semibold)
                                    .foregroundColor(matchColor(for: matchScore))
                            }
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Description")
                            .font(.headline)
                        
                        Text(grant.description)
                            .font(.body)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                    
                    if !grant.eligibility.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Eligibility Requirements")
                                .font(.headline)
                            
                            ForEach(grant.eligibility, id: \.self) { requirement in
                                HStack(alignment: .top) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                        .font(.caption)
                                    
                                    Text(requirement)
                                        .font(.body)
                                }
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                    }
                    
                    if !grant.requirements.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Application Requirements")
                                .font(.headline)
                            
                            ForEach(grant.requirements, id: \.self) { requirement in
                                HStack(alignment: .top) {
                                    Image(systemName: "doc.text")
                                        .foregroundColor(.blue)
                                        .font(.caption)
                                    
                                    Text(requirement)
                                        .font(.body)
                                }
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                    }
                    
                    HStack(spacing: 16) {
                        Button(action: { showProposalCreation = true }) {
                            Label("Start Proposal", systemImage: "doc.badge.plus")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        
                        Link(destination: URL(string: grant.applicationURL)!) {
                            Label("View Website", systemImage: "safari")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                    }
                    .padding(.vertical)
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showProposalCreation) {
                NewProposalView()
            }
        }
    }
    
    private var deadlineColor: Color {
        let days = Calendar.current.dateComponents([.day], from: Date(), to: grant.deadline).day ?? 0
        if days <= 7 { return .red }
        if days <= 30 { return .orange }
        return .green
    }
    
    private func matchColor(for score: Double) -> Color {
        if score >= 0.8 { return .green }
        if score >= 0.6 { return .orange }
        return .gray
    }
}


extension ProposalSection {
    static func defaultSections() -> [ProposalSection] {
        [
            ProposalSection(title: "Executive Summary", wordLimit: 500),
            ProposalSection(title: "Problem Statement", wordLimit: 750),
            ProposalSection(title: "Goals and Objectives", wordLimit: 500),
            ProposalSection(title: "Methodology", wordLimit: 1000),
            ProposalSection(title: "Evaluation Plan", wordLimit: 500),
            ProposalSection(title: "Budget Narrative", wordLimit: 750),
            ProposalSection(title: "Organization Background", wordLimit: 500),
            ProposalSection(title: "Sustainability Plan", wordLimit: 500)
        ]
    }
}