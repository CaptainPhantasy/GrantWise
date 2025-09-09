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