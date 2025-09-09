//
//  AIAssistantView.swift
//  GrantWise
//
//  AI writing assistant for grant proposal sections
//

import SwiftUI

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
            VStack(spacing: 24) {
                // Header Section
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "sparkles")
                            .font(.title2)
                            .foregroundStyle(.purple)
                        
                        Text("AI Writing Assistant")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Spacer()
                    }
                    
                    Text("Tell me about your \(section.title.lowercased()) and I'll help you write compelling content")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal)
                
                // Input Section
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Label("Your notes and ideas:", systemImage: "pencil")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        if !userInput.isEmpty {
                            Text("\(userInput.split(separator: " ").count) words")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    TextEditor(text: $userInput)
                        .frame(minHeight: 120)
                        .padding(12)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(userInput.isEmpty ? Color.clear : Color.purple.opacity(0.3), lineWidth: 1)
                        )
                        .overlay(
                            Group {
                                if userInput.isEmpty {
                                    Text("Describe your project, goals, or key points you want to include...")
                                        .foregroundColor(.secondary)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 20)
                                        .allowsHitTesting(false)
                                }
                            },
                            alignment: .topLeading
                        )
                }
                .padding(.horizontal)
                
                // Generated Content Section
                if !generatedContent.isEmpty || isGenerating {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("AI Generated Content", systemImage: "wand.and.stars")
                                .font(.headline)
                                .foregroundColor(.purple)
                            
                            Spacer()
                            
                            if showMagicMoment {
                                HStack(spacing: 4) {
                                    Image(systemName: "sparkles")
                                        .foregroundStyle(.purple)
                                    Text("Generated!")
                                        .font(.caption)
                                        .fontWeight(.medium)
                                        .foregroundColor(.purple)
                                }
                                .transition(.scale.combined(with: .opacity))
                            }
                        }
                        
                        if isGenerating {
                            VStack(spacing: 16) {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle())
                                    .scaleEffect(1.2)
                                
                                Text("Generating compelling content...")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 120)
                            .background(Color.purple.opacity(0.05))
                            .cornerRadius(12)
                        } else if !generatedContent.isEmpty {
                            ScrollView {
                                Text(generatedContent)
                                    .font(.body)
                                    .lineSpacing(2)
                                    .padding(16)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .frame(maxHeight: 200)
                            .background(Color.purple.opacity(0.05))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.purple.opacity(0.2), lineWidth: 1)
                            )
                        }
                    }
                    .padding(.horizontal)
                }
                
                Spacer(minLength: 20)
                
                // Action Buttons
                VStack(spacing: 12) {
                    HStack(spacing: 16) {
                        Button("Cancel") {
                            dismiss()
                        }
                        .buttonStyle(.bordered)
                        .frame(maxWidth: .infinity)
                        
                        Button(action: generateContent) {
                            HStack(spacing: 8) {
                                if isGenerating {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        .scaleEffect(0.8)
                                } else {
                                    Image(systemName: "sparkles")
                                }
                                Text(isGenerating ? "Generating..." : "Generate Suggestion")
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(userInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isGenerating)
                        .frame(maxWidth: .infinity)
                    }
                    
                    if !generatedContent.isEmpty && !isGenerating {
                        Button("Use This Content") {
                            onGenerate(generatedContent)
                            dismiss()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.green)
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
    
    private func generateContent() {
        isGenerating = true
        showMagicMoment = false
        generatedContent = ""
        
        let trimmedInput = userInput.trimmingCharacters(in: .whitespacesAndNewlines)
        
        Task {
            do {
                // Create a placeholder grant for now - in production this should come from the proposal's grant
                let placeholderGrant = Grant(
                    title: "Sample Grant Opportunity",
                    organization: "Sample Foundation",
                    amount: GrantAmount(min: 10000, max: 50000, average: 25000),
                    deadline: Date().addingTimeInterval(60*60*24*30), // 30 days from now
                    category: .community,
                    description: "A grant opportunity focused on community development and social impact.",
                    applicationURL: "https://example.com"
                )
                
                generatedContent = try await OpenAIService.shared.generateSection(
                    type: section.type,
                    userInput: trimmedInput,
                    grantDetails: placeholderGrant
                )
                
                // Show success animation
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    showMagicMoment = true
                }
                
                // Hide animation after 2 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        showMagicMoment = false
                    }
                }
                
            } catch {
                // Handle error with user-friendly message
                generatedContent = """
                I encountered an issue generating content. This could be due to:
                
                • Network connectivity issues
                • Temporary service unavailability
                • Invalid API configuration
                
                Please try again in a moment, or consider using the manual writing tools available in the main interface.
                """
            }
            
            isGenerating = false
        }
    }
}

// MARK: - Preview Provider
#Preview {
    AIAssistantView(
        section: ProposalSection(
            title: "Project Description",
            type: .projectDescription,
            content: "",
            isRequired: true,
            wordLimit: 500
        ),
        onGenerate: { _ in }
    )
}