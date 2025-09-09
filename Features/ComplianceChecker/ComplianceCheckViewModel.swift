//
//  ComplianceCheckViewModel.swift
//  GrantWise
//
//  ViewModel for compliance checking functionality
//

import Foundation
import SwiftUI

@MainActor
class ComplianceCheckViewModel: ObservableObject {
    @Published var checkItems: [ComplianceCheckItem] = []
    @Published var overallScore: Double = 0
    @Published var isChecking = false
    @Published var complianceScore = 0
    @Published var complianceIssues: [ComplianceIssue] = []
    @Published var recommendations: [String] = []
    
    static let allCheckPoints = [
        "Executive Summary Clarity",
        "Problem Statement Definition",
        "Target Audience Identification",
        "Goals and Objectives Alignment",
        "Budget Completeness",
        "Budget Justification",
        "Timeline Feasibility",
        "Evaluation Metrics",
        "Sustainability Plan",
        "Organization Credentials",
        "Team Qualifications",
        "Past Performance Evidence",
        "Community Support Letters",
        "Partnership Documentation",
        "Legal Compliance",
        "Financial Statements",
        "Tax-Exempt Status",
        "Board Resolution",
        "Conflict of Interest",
        "Data Protection Compliance",
        "Environmental Impact",
        "Diversity and Inclusion",
        "Innovation Elements",
        "Scalability Potential",
        "Risk Assessment",
        "Contingency Planning",
        "Communication Strategy",
        "Stakeholder Engagement",
        "Deliverables Specification",
        "Reporting Schedule",
        "Quality Assurance",
        "Resource Allocation",
        "Procurement Process",
        "Subcontractor Management",
        "Intellectual Property",
        "Publication Rights",
        "Acknowledgment Requirements",
        "Matching Funds Evidence",
        "Cost-Share Documentation",
        "Indirect Cost Rate",
        "Equipment Justification",
        "Travel Justification",
        "Personnel Time Allocation",
        "Fringe Benefits Calculation",
        "Administrative Costs",
        "Submission Requirements",
        "Format Compliance"
    ]
    
    func checkCompliance(for proposal: Proposal) async {
        isChecking = true
        defer { isChecking = false }
        
        // Simulate compliance checking logic
        try? await Task.sleep(nanoseconds: 2_000_000_000)
        
        // Mock compliance results
        complianceScore = Int.random(in: 65...95)
        complianceIssues = generateMockIssues()
        recommendations = generateMockRecommendations()
    }
    
    func performComplianceCheck(for proposal: Proposal) async {
        isChecking = true
        checkItems = []
        
        checkItems = Self.allCheckPoints.enumerated().map { index, point in
            let status: ComplianceStatus = {
                let random = Double.random(in: 0...1)
                if random > 0.7 { return .passed }
                if random > 0.3 { return .warning }
                return .failed
            }()
            
            return ComplianceCheckItem(
                id: UUID(),
                title: point,
                category: categoryForIndex(index),
                status: status,
                description: "Checking if your proposal meets the requirements for \(point.lowercased()).",
                evidence: status != .passed ? "Section needs more detail" : nil,
                suggestion: status == .failed ? "Add specific examples and metrics to strengthen this section" : nil
            )
        }
        
        let passedCount = checkItems.filter { $0.status == .passed }.count
        overallScore = Double(passedCount) / Double(Self.allCheckPoints.count) * 100
        
        isChecking = false
    }
    
    private func categoryForIndex(_ index: Int) -> ComplianceCategory {
        switch index {
        case 0..<10: return .content
        case 10..<20: return .organization
        case 20..<30: return .compliance
        case 30..<40: return .budget
        default: return .technical
        }
    }
    
    func suggestFix(for item: ComplianceCheckItem) {
        // Placeholder for AI-powered fix suggestions
    }
    
    private func generateMockIssues() -> [ComplianceIssue] {
        let sampleIssues = [
            ComplianceIssue(id: UUID(), title: "Budget justification unclear", description: "The budget section lacks detailed justification for personnel costs.", severity: .medium),
            ComplianceIssue(id: UUID(), title: "Timeline may be too ambitious", description: "The proposed timeline for Phase 2 appears unrealistic given the scope.", severity: .low),
            ComplianceIssue(id: UUID(), title: "Missing evaluation metrics", description: "Key performance indicators for project success are not clearly defined.", severity: .high)
        ]
        
        return Array(sampleIssues.shuffled().prefix(Int.random(in: 1...3)))
    }
    
    private func generateMockRecommendations() -> [String] {
        let sampleRecommendations = [
            "Add more detailed budget breakdown with hourly rates",
            "Include contingency planning in the timeline",
            "Define specific, measurable outcomes",
            "Strengthen the literature review section",
            "Add more diverse research methodologies"
        ]
        
        return Array(sampleRecommendations.shuffled().prefix(Int.random(in: 2...4)))
    }
}

struct ComplianceIssue: Identifiable {
    let id: UUID
    let title: String
    let description: String
    let severity: Severity
    
    enum Severity: String, CaseIterable {
        case low = "Low"
        case medium = "Medium"
        case high = "High"
        
        var color: Color {
            switch self {
            case .low: return .yellow
            case .medium: return .orange
            case .high: return .red
            }
        }
    }
}

// MARK: - Additional Types
struct ComplianceCheckItem: Identifiable {
    let id: UUID
    let title: String
    let category: ComplianceCategory
    let status: ComplianceStatus
    let description: String
    let evidence: String?
    let suggestion: String?
}

enum ComplianceCategory: String, CaseIterable {
    case all = "All"
    case content = "Content"
    case organization = "Organization"
    case compliance = "Compliance"
    case budget = "Budget"
    case technical = "Technical"
    
    var displayName: String {
        rawValue
    }
}

enum ComplianceStatus {
    case passed
    case warning
    case failed
    
    var color: Color {
        switch self {
        case .passed: return .green
        case .warning: return .orange
        case .failed: return .red
        }
    }
    
    var icon: String {
        switch self {
        case .passed: return "checkmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .failed: return "xmark.circle.fill"
        }
    }
}
