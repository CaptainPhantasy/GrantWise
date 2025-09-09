import SwiftUI

struct ComplianceCheckView: View {
    let proposal: Proposal
    @StateObject private var viewModel = ComplianceCheckViewModel()
    @State private var selectedCategory: ComplianceCategory = .all
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ComplianceScoreHeader(score: viewModel.overallScore)
                    .padding()
                
                CategoryPicker(selectedCategory: $selectedCategory)
                    .padding(.horizontal)
                
                if viewModel.isChecking {
                    CheckingProgressView()
                } else {
                    ComplianceResultsList(
                        checks: filteredChecks,
                        onFixTap: viewModel.suggestFix
                    )
                }
            }
            .navigationTitle("47-Point Compliance Check")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        Task {
                            await runComplianceCheck()
                        }
                    }) {
                        Label("Run Check", systemImage: "arrow.clockwise")
                    }
                    .disabled(viewModel.isChecking)
                }
            }
            .task {
                await runComplianceCheck()
            }
        }
    }
    
    private var filteredChecks: [ComplianceCheckItem] {
        if selectedCategory == .all {
            return viewModel.checkItems
        }
        return viewModel.checkItems.filter { $0.category == selectedCategory }
    }
    
    private func runComplianceCheck() async {
        await viewModel.performComplianceCheck(for: proposal)
    }
}

struct ComplianceScoreHeader: View {
    let score: Double
    
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 20)
                
                Circle()
                    .trim(from: 0, to: score / 100)
                    .stroke(scoreColor, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(), value: score)
                
                VStack(spacing: 4) {
                    Text("\(Int(score))")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                    
                    Text("Compliance Score")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 180, height: 180)
            
            Text(scoreMessage)
                .font(.headline)
                .foregroundColor(scoreColor)
        }
    }
    
    private var scoreColor: Color {
        if score >= 90 { return .green }
        if score >= 70 { return .orange }
        return .red
    }
    
    private var scoreMessage: String {
        if score >= 90 { return "Excellent! Ready to submit" }
        if score >= 70 { return "Good, but needs some improvements" }
        return "Needs significant work"
    }
}

struct CategoryPicker: View {
    @Binding var selectedCategory: ComplianceCategory
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(ComplianceCategory.allCases, id: \.self) { category in
                    CategoryChip(
                        category: category,
                        isSelected: selectedCategory == category,
                        onTap: { selectedCategory = category }
                    )
                }
            }
        }
    }
}

struct CategoryChip: View {
    let category: ComplianceCategory
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Text(category.displayName)
            .font(.subheadline)
            .fontWeight(isSelected ? .semibold : .regular)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(isSelected ? Color.accentColor : Color(.systemGray5))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(20)
            .onTapGesture(perform: onTap)
    }
}

struct ComplianceResultsList: View {
    let checks: [ComplianceCheckItem]
    let onFixTap: (ComplianceCheckItem) -> Void
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(checks) { item in
                    ComplianceCheckCard(item: item, onFixTap: onFixTap)
                }
            }
            .padding()
        }
    }
}

struct ComplianceCheckCard: View {
    let item: ComplianceCheckItem
    let onFixTap: (ComplianceCheckItem) -> Void
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: item.status.icon)
                    .foregroundColor(item.status.color)
                    .font(.title3)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.headline)
                    
                    Text(item.category.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if item.status != .passed {
                    Button(action: { isExpanded.toggle() }) {
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            
            if isExpanded {
                VStack(alignment: .leading, spacing: 12) {
                    Text(item.description)
                        .font(.body)
                        .foregroundColor(.secondary)
                    
                    if let evidence = item.evidence {
                        VStack(alignment: .leading, spacing: 4) {
                            Label("Evidence", systemImage: "doc.text.magnifyingglass")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            
                            Text(evidence)
                                .font(.caption)
                                .padding(8)
                                .background(Color(.systemGray6))
                                .cornerRadius(6)
                        }
                    }
                    
                    if let suggestion = item.suggestion {
                        VStack(alignment: .leading, spacing: 4) {
                            Label("Suggestion", systemImage: "lightbulb")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.orange)
                            
                            Text(suggestion)
                                .font(.caption)
                                .padding(8)
                                .background(Color.orange.opacity(0.1))
                                .cornerRadius(6)
                        }
                    }
                    
                    if item.status == .failed {
                        Button(action: { onFixTap(item) }) {
                            Label("AI Fix Suggestion", systemImage: "sparkles")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                    }
                }
                .transition(.asymmetric(
                    insertion: .scale.combined(with: .opacity),
                    removal: .opacity
                ))
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

struct CheckingProgressView: View {
    @State private var currentCheckIndex = 0
    let checkPoints = ComplianceCheckViewModel.allCheckPoints
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle())
                .scaleEffect(1.5)
            
            VStack(spacing: 8) {
                Text("Analyzing your proposal...")
                    .font(.headline)
                
                Text("Checking: \(checkPoints[currentCheckIndex])")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .animation(.easeInOut, value: currentCheckIndex)
            }
            
            Text("\(currentCheckIndex + 1) of 47 checks complete")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Spacer()
        }
        .padding()
        .onAppear {
            animateProgress()
        }
    }
    
    private func animateProgress() {
        Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { timer in
            if currentCheckIndex < checkPoints.count - 1 {
                currentCheckIndex += 1
            } else {
                timer.invalidate()
            }
        }
    }
}


