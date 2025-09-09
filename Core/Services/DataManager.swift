//
//  DataManager.swift
//  GrantWise
//
//  Core Data management for proposals and user data
//

import Foundation
import CoreData
import SwiftUI

// MARK: - Data Manager
@MainActor
class DataManager: ObservableObject {
    static let shared = DataManager()
    
    @Published var proposals: [Proposal] = []
    @Published var savedGrants: [Grant] = []
    
    private let container: NSPersistentContainer
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    init() {
        container = NSPersistentContainer(name: "GrantWise")
        
        container.loadPersistentStores { _, error in
            if let error = error {
                print("Core Data failed to load: \(error)")
            }
        }
        
        // Load initial data
        Task {
            await loadProposals()
            await loadSavedGrants()
        }
    }
    
    // MARK: - Proposal Management
    func loadProposals() async {
        let request = ProposalEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "lastModified", ascending: false)]
        
        do {
            let entities = try container.viewContext.fetch(request) as [ProposalEntity]
            self.proposals = entities.compactMap { entity in
                guard let data = entity.data else { return nil }
                return try? decoder.decode(Proposal.self, from: data)
            }
        } catch {
            ErrorHandler.shared.handle(GrantWiseError.dataNotFound)
        }
    }
    
    func saveProposal(_ proposal: Proposal) async throws {
        // Check if exists
        let request = ProposalEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", proposal.id.uuidString)
        
        let entity: ProposalEntity
        if let existing = try container.viewContext.fetch(request).first as? ProposalEntity {
            entity = existing
        } else {
            entity = ProposalEntity(context: container.viewContext)
            entity.id = proposal.id
        }
        
        entity.title = proposal.title
        entity.lastModified = proposal.lastModified
        entity.data = try encoder.encode(proposal)
        
        try container.viewContext.save()
        
        // Update local cache
        if let index = proposals.firstIndex(where: { $0.id == proposal.id }) {
            proposals[index] = proposal
        } else {
            proposals.append(proposal)
        }
    }
    
    func deleteProposal(_ proposal: Proposal) async throws {
        let request = ProposalEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", proposal.id.uuidString)
        
        if let entity = try container.viewContext.fetch(request).first as? ProposalEntity {
            container.viewContext.delete(entity)
            try container.viewContext.save()
            
            proposals.removeAll { $0.id == proposal.id }
        }
    }
    
    func createProposal(from grant: Grant, title: String, organizationName: String) async throws -> Proposal {
        let proposal = Proposal(
            grantId: grant.id,
            title: title,
            organizationName: organizationName,
            sections: ProposalSection.defaultSections()
        )
        
        try await saveProposal(proposal)
        return proposal
    }
    
    // MARK: - Grant Management
    func loadSavedGrants() async {
        let request = GrantEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "deadline", ascending: true)]
        
        do {
            let entities = try container.viewContext.fetch(request) as [GrantEntity]
            self.savedGrants = entities.compactMap { entity in
                guard let data = entity.data else { return nil }
                return try? decoder.decode(Grant.self, from: data)
            }
        } catch {
            ErrorHandler.shared.handle(GrantWiseError.dataNotFound)
        }
    }
    
    func saveGrant(_ grant: Grant) async throws {
        let request = GrantEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", grant.id.uuidString)
        
        let entity: GrantEntity
        if let existing = try container.viewContext.fetch(request).first as? GrantEntity {
            entity = existing
        } else {
            entity = GrantEntity(context: container.viewContext)
            entity.id = grant.id
        }
        
        entity.title = grant.title
        entity.deadline = grant.deadline
        entity.data = try encoder.encode(grant)
        
        try container.viewContext.save()
        
        if !savedGrants.contains(where: { $0.id == grant.id }) {
            savedGrants.append(grant)
        }
    }
    
    func removeGrant(_ grant: Grant) async throws {
        let request = GrantEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", grant.id.uuidString)
        
        if let entity = try container.viewContext.fetch(request).first as? GrantEntity {
            container.viewContext.delete(entity)
            try container.viewContext.save()
            
            savedGrants.removeAll { $0.id == grant.id }
        }
    }
}

// MARK: - Core Data Entities
@objc(ProposalEntity)
class ProposalEntity: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var title: String
    @NSManaged var lastModified: Date
    @NSManaged var data: Data?
}

@objc(GrantEntity)
class GrantEntity: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var title: String
    @NSManaged var deadline: Date
    @NSManaged var data: Data?
}

// MARK: - Export Service
class ExportService {
    static func generatePDF(from proposal: Proposal) async throws -> Data {
        // Create PDF document
        let pdfMetaData = [
            kCGPDFContextCreator: "GrantWise",
            kCGPDFContextAuthor: proposal.organizationName,
            kCGPDFContextTitle: proposal.title
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792) // Letter size
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let data = renderer.pdfData { context in
            context.beginPage()
            
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 24, weight: .bold)
            ]
            
            let bodyAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 12)
            ]
            
            var yPosition: CGFloat = 50
            
            // Title
            let title = proposal.title as NSString
            title.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: titleAttributes)
            yPosition += 40
            
            // Organization
            let org = "Organization: \(proposal.organizationName)" as NSString
            org.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: bodyAttributes)
            yPosition += 30
            
            // Sections
            for section in proposal.sections {
                if yPosition > 700 { // Start new page if needed
                    context.beginPage()
                    yPosition = 50
                }
                
                // Section title
                let sectionTitle = section.title as NSString
                sectionTitle.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: titleAttributes)
                yPosition += 30
                
                // Section content
                if !section.content.isEmpty {
                    let paragraphStyle = NSMutableParagraphStyle()
                    paragraphStyle.lineBreakMode = .byWordWrapping
                    
                    let contentAttributes: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: 11),
                        .paragraphStyle: paragraphStyle
                    ]
                    
                    let content = section.content as NSString
                    let contentRect = CGRect(x: 50, y: yPosition, width: 512, height: 600)
                    content.draw(in: contentRect, withAttributes: contentAttributes)
                    
                    let contentHeight = content.boundingRect(
                        with: CGSize(width: 512, height: CGFloat.greatestFiniteMagnitude),
                        options: .usesLineFragmentOrigin,
                        attributes: contentAttributes,
                        context: nil
                    ).height
                    
                    yPosition += contentHeight + 20
                }
            }
        }
        
        return data
    }
    
    static func generateDocx(from proposal: Proposal) async throws -> Data {
        // For now, return plain text. In production, use a library like SwiftDocx
        var content = """
        \(proposal.title)
        Organization: \(proposal.organizationName)
        Last Modified: \(proposal.lastModified.formatted())
        
        """
        
        for section in proposal.sections {
            content += """
            
            \(section.title)
            \(String(repeating: "-", count: section.title.count))
            \(section.content)
            
            Word Count: \(section.currentWordCount)/\(section.wordLimit)
            
            """
        }
        
        guard let data = content.data(using: .utf8) else {
            throw GrantWiseError.exportFailed("DOCX")
        }
        
        return data
    }
}

// MARK: - Team Service
class TeamService {
    static func inviteCollaborator(email: String, to proposal: Proposal) async throws {
        // In production, this would send an actual invitation
        // For now, we'll simulate the process
        
        guard email.contains("@") else {
            throw GrantWiseError.teamOperationFailed("Invalid email address")
        }
        
        // Simulate network delay
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // In production:
        // 1. Generate invitation token
        // 2. Send email via backend
        // 3. Track invitation status
        // 4. Handle acceptance/rejection
        
        print("Invitation sent to \(email) for proposal: \(proposal.title)")
    }
    
    static func shareProposal(_ proposal: Proposal) -> String {
        // Generate shareable link
        // In production, this would create a secure, time-limited link
        let baseURL = "https://grantwise.app/share/"
        let token = UUID().uuidString.prefix(8)
        return "\(baseURL)\(token)"
    }
}

// MARK: - Notification Service
import UserNotifications

class NotificationService {
    static func scheduleDeadlineReminders(for grant: Grant) async throws {
        let center = UNUserNotificationCenter.current()
        
        // Request permission if needed
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized else {
            throw GrantWiseError.notificationFailed
        }
        
        // Schedule notifications at 7 days, 3 days, and 1 day before deadline
        let intervals = [7, 3, 1]
        
        for daysBefore in intervals {
            let triggerDate = Calendar.current.date(
                byAdding: .day,
                value: -daysBefore,
                to: grant.deadline
            )!
            
            guard triggerDate > Date() else { continue }
            
            let content = UNMutableNotificationContent()
            content.title = "Grant Deadline Reminder"
            content.body = "\(grant.title) deadline in \(daysBefore) day\(daysBefore == 1 ? "" : "s")"
            content.sound = .default
            content.categoryIdentifier = "GRANT_DEADLINE"
            
            let trigger = UNCalendarNotificationTrigger(
                dateMatching: Calendar.current.dateComponents(
                    [.year, .month, .day, .hour],
                    from: triggerDate
                ),
                repeats: false
            )
            
            let request = UNNotificationRequest(
                identifier: "grant-\(grant.id)-\(daysBefore)days",
                content: content,
                trigger: trigger
            )
            
            try await center.add(request)
        }
    }
    
    static func cancelReminders(for grant: Grant) {
        let identifiers = [7, 3, 1].map { "grant-\(grant.id)-\($0)days" }
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: identifiers
        )
    }
}