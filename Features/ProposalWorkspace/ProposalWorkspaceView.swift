import SwiftUI

struct ProposalWorkspaceView: View {
    @StateObject private var viewModel: ProposalWorkspaceViewModel
    @State private var selectedSection: ProposalSection?
    @State private var showAIAssistant = false
    @State private var showComplianceCheck = false
    @State private var exportFormat: ExportFormat?
    @FocusState private var focusedSection: UUID?
    
    init(proposal: Proposal) {
        _viewModel = StateObject(wrappedValue: ProposalWorkspaceViewModel(proposal: proposal))
    }
    
    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 0) {
                        ProposalHeader(proposal: viewModel.proposal)
                            .padding()
                        
                        ProgressBar(percentage: viewModel.proposal.completionPercentage)
                            .padding(.horizontal)
                            .padding(.bottom)
                        
                        LazyVStack(spacing: 16) {
                            ForEach($viewModel.proposal.sections) { $section in
                                SectionCard(
                                    section: $section,
                                    isExpanded: selectedSection?.id == section.id,
                                    onTap: {
                                        withAnimation(.spring()) {
                                            selectedSection = selectedSection?.id == section.id ? nil : section
                                            focusedSection = section.id
                                        }
                                        proxy.scrollTo(section.id, anchor: .top)
                                    },
                                    onAIAssist: {
                                        viewModel.currentSection = section
                                        showAIAssistant = true
                                    },
                                    onSave: {
                                        Task {
                                            await viewModel.saveSection(section)
                                        }
                                    }
                                )
                                .id(section.id)
                                .focused($focusedSection, equals: section.id)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Proposal Workspace")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: viewModel.toggleAutoSave) {
                        Label(
                            viewModel.autoSaveEnabled ? "Auto-save On" : "Auto-save Off",
                            systemImage: viewModel.autoSaveEnabled ? "checkmark.circle.fill" : "circle"
                        )
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: { showComplianceCheck = true }) {
                            Label("Check Compliance", systemImage: "checkmark.shield")
                        }
                        
                        Divider()
                        
                        Menu("Export") {
                            ForEach(ExportFormat.allCases, id: \.self) { format in
                                Button(action: { exportFormat = format }) {
                                    Label(format.rawValue, systemImage: format.icon)
                                }
                            }
                        }
                        
                        Button(action: viewModel.shareProposal) {
                            Label("Share", systemImage: "square.and.arrow.up")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showAIAssistant) {
                if let section = viewModel.currentSection {
                    AIAssistantView(
                        section: section,
                        onGenerate: { generatedText in
                            viewModel.updateSection(section, with: generatedText)
                        }
                    )
                }
            }
            .sheet(isPresented: $showComplianceCheck) {
                ComplianceCheckView(proposal: viewModel.proposal)
            }
            // TODO: Implement ExportView
            // .sheet(item: $exportFormat) { format in
            //     ExportView(proposal: viewModel.proposal, format: format)
            // }
        }
    }
}

struct SectionCard: View {
    @Binding var section: ProposalSection
    let isExpanded: Bool
    let onTap: () -> Void
    let onAIAssist: () -> Void
    let onSave: () -> Void
    
    @State private var localContent: String = ""
    @State private var hasChanges = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(section.title)
                            .font(.headline)
                        
                        if section.isRequired {
                            Text("Required")
                                .font(.caption)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.red.opacity(0.1))
                                .foregroundColor(.red)
                                .cornerRadius(4)
                        }
                    }
                    
                    if let wordLimit = section.wordLimit {
                        Text("\(section.currentWordCount) / \(wordLimit) words")
                            .font(.caption)
                            .foregroundColor(section.currentWordCount > wordLimit ? .red : .secondary)
                    }
                }
                
                Spacer()
                
                HStack(spacing: 12) {
                    if section.isComplete {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    }
                    
                    Button(action: onAIAssist) {
                        Image(systemName: "sparkles")
                            .foregroundColor(.purple)
                    }
                    .buttonStyle(.plain)
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.secondary)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture(perform: onTap)
            
            if isExpanded {
                VStack(alignment: .leading, spacing: 12) {
                    TextEditor(text: $localContent)
                        .frame(minHeight: 200)
                        .padding(8)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                        .onChange(of: localContent) { oldValue, newValue in
                            hasChanges = true
                            section.content = newValue
                            section.currentWordCount = newValue.split(separator: " ").count
                        }
                    
                    if !section.aiSuggestions.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("AI Suggestions", systemImage: "lightbulb")
                                .font(.subheadline)
                                .foregroundColor(.purple)
                            
                            ForEach(section.aiSuggestions, id: \.self) { suggestion in
                                Text("• \(suggestion)")
                                    .font(.caption)
                                    .padding(.leading)
                            }
                        }
                        .padding()
                        .background(Color.purple.opacity(0.05))
                        .cornerRadius(8)
                    }
                    
                    HStack {
                        if hasChanges {
                            Button(action: {
                                onSave()
                                hasChanges = false
                            }) {
                                Label("Save Section", systemImage: "checkmark")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        
                        Button(action: {
                            section.isComplete.toggle()
                            onSave()
                        }) {
                            Label(
                                section.isComplete ? "Mark Incomplete" : "Mark Complete",
                                systemImage: section.isComplete ? "xmark.circle" : "checkmark.circle"
                            )
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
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
        .onAppear {
            localContent = section.content
        }
    }
}

struct AIAssistantView: View {
    let section: ProposalSection
    let onGenerate: (String) -> Void
    
    @State private var userInput = ""
    @State private var isGenerating = false
    @State private var generatedContent = ""
    @State private var showMagicMoment = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("AI Writing Assistant")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Tell me about your \(section.title.lowercased()) and I'll help you write it")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Your notes:")
                        .font(.headline)
                    
                    TextEditor(text: $userInput)
                        .frame(minHeight: 150)
                        .padding(8)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                }
                
                if !generatedContent.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Label("AI Generated Content", systemImage: "sparkles")
                                .font(.headline)
                                .foregroundColor(.purple)
                            
                            Spacer()
                            
                            if showMagicMoment {
                                Text("✨ Magic!")
                                    .font(.caption)
                                    .foregroundColor(.purple)
                                    .transition(.scale.combined(with: .opacity))
                            }
                        }
                        
                        ScrollView {
                            Text(generatedContent)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .frame(maxHeight: 200)
                        .background(Color.purple.opacity(0.05))
                        .cornerRadius(8)
                    }
                }
                
                Spacer()
                
                HStack(spacing: 16) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .buttonStyle(.bordered)
                    
                    Button(action: generateContent) {
                        if isGenerating {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle())
                        } else {
                            Label("Generate", systemImage: "sparkles")
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(userInput.isEmpty || isGenerating)
                    
                    if !generatedContent.isEmpty {
                        Button("Use This") {
                            onGenerate(generatedContent)
                            dismiss()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.green)
                    }
                }
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func generateContent() {
        isGenerating = true
        showMagicMoment = false
        
        Task {
            do {
                // Create a placeholder grant for now - should be loaded from viewModel.proposal.grantId
                let placeholderGrant = Grant(
                    title: "Grant Title",
                    organization: "Organization",
                    amount: GrantAmount(min: 10000, max: 50000, average: 25000),
                    deadline: Date().addingTimeInterval(60*60*24*30),
                    category: .education,
                    description: "Grant description",
                    applicationURL: "https://example.com"
                )
                
                generatedContent = try await OpenAIService.shared.generateSection(
                    type: section.type,
                    userInput: userInput,
                    grantDetails: placeholderGrant
                )
                
                withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                    showMagicMoment = true
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    withAnimation {
                        showMagicMoment = false
                    }
                }
            } catch {
                generatedContent = "Error generating content. Please try again."
            }
            
            isGenerating = false
        }
    }
}

struct ProposalHeader: View {
    let proposal: Proposal
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(proposal.title)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(proposal.organizationName)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            HStack {
                Label("Version \(proposal.version)", systemImage: "doc.badge.clock")
                Label(proposal.status.rawValue, systemImage: "flag")
                Spacer()
                Text("Modified \(proposal.lastModified.formatted(.relative(presentation: .named)))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .font(.caption)
        }
    }
}

struct ProgressBar: View {
    let percentage: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Completion")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text("\(Int(percentage * 100))%")
                    .font(.caption)
                    .fontWeight(.semibold)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(.systemGray5))
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(progressColor)
                        .frame(width: geometry.size.width * percentage)
                        .animation(.spring(), value: percentage)
                }
            }
            .frame(height: 8)
        }
    }
    
    private var progressColor: Color {
        if percentage >= 1.0 { return .green }
        if percentage >= 0.7 { return .orange }
        return .blue
    }
}

enum ExportFormat: String, CaseIterable, Identifiable {
    var id: String { self.rawValue }
    case pdf = "PDF"
    case word = "Word Document"
    case markdown = "Markdown"
    case plainText = "Plain Text"
    
    var icon: String {
        switch self {
        case .pdf: return "doc.richtext"
        case .word: return "doc"
        case .markdown: return "doc.text"
        case .plainText: return "doc.plaintext"
        }
    }
}