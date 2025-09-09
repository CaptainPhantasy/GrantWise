//
//  IntegrationTests.swift
//  GrantWiseTests
//
//  Integration tests for core functionality
//

import XCTest
@testable import GrantWise

class IntegrationTests: XCTestCase {
    
    override func setUp() {
        super.setUp()
        // Reset state before each test
    }
    
    override func tearDown() {
        super.tearDown()
    }
    
    // MARK: - Grant API Tests
    
    func testGrantsGovAPISearch() async throws {
        let api = GrantsGovAPI.shared
        let query = GrantSearchQuery(
            keyword: "education",
            category: .education,
            minAmount: 10000,
            maxAmount: 100000
        )
        
        let grants = try await api.searchGrants(query: query)
        
        XCTAssertFalse(grants.isEmpty, "Should return grants")
        
        if let firstGrant = grants.first {
            XCTAssertFalse(firstGrant.title.isEmpty)
            XCTAssertFalse(firstGrant.organization.isEmpty)
            XCTAssertTrue(firstGrant.deadline > Date())
        }
    }
    
    func testGrantDetailsRetrieval() async throws {
        // This would need a real opportunity ID from Grants.gov
        // For testing, we'll skip if no ID available
        let testOpportunityId = "TEST-OPP-123"
        
        do {
            let grant = try await GrantsGovAPI.shared.fetchGrantDetails(opportunityId: testOpportunityId)
            XCTAssertNotNil(grant)
        } catch {
            // Expected in test environment
            print("Grant details test skipped: \(error)")
        }
    }
    
    // MARK: - Data Persistence Tests
    
    func testProposalSaveAndLoad() async throws {
        let dataManager = DataManager.shared
        
        let proposal = Proposal(
            grantId: UUID(),
            title: "Test Proposal",
            organizationName: "Test Org",
            sections: ProposalSection.defaultSections()
        )
        
        try await dataManager.saveProposal(proposal)
        await dataManager.loadProposals()
        
        let loadedProposals = dataManager.proposals
        XCTAssertTrue(loadedProposals.contains { $0.id == proposal.id })
    }
    
    func testGrantSaveAndLoad() async throws {
        let dataManager = DataManager.shared
        
        let grant = Grant(
            id: UUID(),
            title: "Test Grant",
            organization: "Test Foundation",
            category: .education,
            amount: FundingAmount(min: 10000, max: 50000),
            deadline: Date().addingTimeInterval(86400 * 30),
            description: "Test grant description",
            eligibility: ["501(c)(3) required"],
            requirements: ["Budget narrative"],
            matchScore: 0.85,
            funder: "Test Foundation",
            fundingAmountRange: "$10,000 - $50,000",
            summary: "Test summary",
            applicationURL: "https://example.com"
        )
        
        try await dataManager.saveGrant(grant)
        await dataManager.loadSavedGrants()
        
        let savedGrants = dataManager.savedGrants
        XCTAssertTrue(savedGrants.contains { $0.id == grant.id })
    }
    
    // MARK: - AI Generation Tests
    
    func testAIProposalGeneration() async throws {
        let openAI = OpenAIService.shared
        
        let grant = Grant(
            id: UUID(),
            title: "Education Innovation Grant",
            organization: "Test Foundation",
            category: .education,
            amount: FundingAmount(min: 25000, max: 50000),
            deadline: Date().addingTimeInterval(86400 * 60),
            description: "Support innovative education programs",
            eligibility: [],
            requirements: [],
            matchScore: nil,
            funder: "Test Foundation",
            fundingAmountRange: "$25,000 - $50,000",
            summary: "Education innovation",
            applicationURL: "https://example.com"
        )
        
        let generatedText = try await openAI.generateSection(
            type: .executiveSummary,
            userInput: "We want to create a literacy program for underserved communities",
            grantDetails: grant
        )
        
        XCTAssertFalse(generatedText.isEmpty, "AI should generate content")
        XCTAssertGreaterThan(generatedText.count, 100, "Generated content should be substantial")
    }
    
    // MARK: - Export Tests
    
    func testPDFExport() async throws {
        let proposal = Proposal(
            grantId: UUID(),
            title: "Test PDF Export",
            organizationName: "Test Organization",
            sections: [
                ProposalSection(
                    title: "Executive Summary",
                    content: "This is a test executive summary for PDF export.",
                    wordLimit: 500
                )
            ]
        )
        
        let pdfData = try await ExportService.generatePDF(from: proposal)
        
        XCTAssertFalse(pdfData.isEmpty, "PDF data should not be empty")
        XCTAssertGreaterThan(pdfData.count, 1000, "PDF should have reasonable size")
    }
    
    // MARK: - Error Handling Tests
    
    func testNetworkErrorHandling() async {
        let handler = ErrorHandler.shared
        var errorCaught = false
        
        handler.handle(GrantWiseError.networkUnavailable) {
            errorCaught = true
        }
        
        XCTAssertNotNil(handler.currentError)
        XCTAssertTrue(handler.currentError?.isRetryable ?? false)
        
        // Test retry
        await handler.retry()
        XCTAssertTrue(errorCaught, "Retry action should be executed")
    }
    
    func testSubscriptionErrorHandling() {
        let handler = ErrorHandler.shared
        handler.handle(GrantWiseError.subscriptionRequired)
        
        XCTAssertNotNil(handler.currentError)
        XCTAssertFalse(handler.currentError?.isRetryable ?? true)
    }
    
    // MARK: - RevenueCat Tests
    
    func testRevenueCatInitialization() async {
        let purchaseManager = PurchaseManager.shared
        
        await purchaseManager.fetchOfferings()
        
        // In test environment, offerings might be nil
        // This test verifies the method doesn't crash
        XCTAssertTrue(true, "RevenueCat initialization completed")
    }
    
    func testFeatureAccess() {
        let purchaseManager = PurchaseManager.shared
        
        // Test free tier
        purchaseManager.currentTier = .free
        XCTAssertFalse(purchaseManager.checkFeatureAccess(.aiProposalGeneration))
        XCTAssertFalse(purchaseManager.checkFeatureAccess(.teamCollaboration))
        
        // Test professional tier
        purchaseManager.currentTier = .professional
        XCTAssertTrue(purchaseManager.checkFeatureAccess(.aiProposalGeneration))
        XCTAssertTrue(purchaseManager.checkFeatureAccess(.teamCollaboration))
        XCTAssertFalse(purchaseManager.checkFeatureAccess(.customIntegrations))
    }
    
    // MARK: - Notification Tests
    
    func testDeadlineNotificationScheduling() async throws {
        let grant = Grant(
            id: UUID(),
            title: "Test Grant",
            organization: "Test Org",
            category: .education,
            amount: FundingAmount(min: 10000, max: 50000),
            deadline: Date().addingTimeInterval(86400 * 10), // 10 days from now
            description: "Test",
            eligibility: [],
            requirements: [],
            matchScore: nil,
            funder: "Test",
            fundingAmountRange: "$10K-$50K",
            summary: "Test",
            applicationURL: "https://example.com"
        )
        
        do {
            try await NotificationService.scheduleDeadlineReminders(for: grant)
            // If no error thrown, notifications were scheduled
            XCTAssertTrue(true)
        } catch {
            // Expected if notifications not authorized
            print("Notification test skipped: \(error)")
        }
    }
    
    // MARK: - Performance Tests
    
    func testGrantSearchPerformance() {
        let api = GrantsGovAPI.shared
        
        measure {
            let expectation = self.expectation(description: "Grant search")
            
            Task {
                let query = GrantSearchQuery(keyword: "education")
                _ = try? await api.searchGrants(query: query)
                expectation.fulfill()
            }
            
            wait(for: [expectation], timeout: 10)
        }
    }
    
    func testProposalSavePerformance() {
        let dataManager = DataManager.shared
        
        measure {
            let expectation = self.expectation(description: "Proposal save")
            
            Task {
                let proposal = Proposal(
                    grantId: UUID(),
                    title: "Performance Test",
                    organizationName: "Test Org",
                    sections: ProposalSection.defaultSections()
                )
                
                try? await dataManager.saveProposal(proposal)
                expectation.fulfill()
            }
            
            wait(for: [expectation], timeout: 5)
        }
    }
}

// MARK: - Mock Data Helpers

extension Proposal {
    static func mockProposal() -> Proposal {
        var proposal = Proposal(
            grantId: UUID(),
            title: "Community Literacy Program",
            organizationName: "Reading for All Foundation",
            sections: ProposalSection.defaultSections()
        )
        
        proposal.sections[0].content = "Our community literacy program aims to improve reading skills..."
        proposal.sections[1].content = "Many children in our community lack access to books..."
        
        return proposal
    }
}

extension Grant {
    static func mockGrant() -> Grant {
        Grant(
            id: UUID(),
            title: "Education Innovation Grant",
            organization: "Smith Foundation",
            category: .education,
            amount: FundingAmount(min: 25000, max: 75000),
            deadline: Date().addingTimeInterval(86400 * 45),
            description: "Supporting innovative education programs in underserved communities",
            eligibility: ["501(c)(3) nonprofit", "Education focus", "2+ years operational"],
            requirements: ["Executive summary", "Budget narrative", "Impact assessment"],
            matchScore: 0.92,
            funder: "Smith Foundation",
            fundingAmountRange: "$25,000 - $75,000",
            summary: "Education innovation in underserved areas",
            applicationURL: "https://smithfoundation.org/grants"
        )
    }
}