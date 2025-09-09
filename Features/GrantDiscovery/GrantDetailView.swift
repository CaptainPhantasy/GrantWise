import SwiftUI

struct GrantDetailView: View {
    @ObservedObject var grant: Grant
    @Environment(\.dismiss) private var dismiss
    @State private var showingApplication = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header Section
                    headerSection
                    
                    // Key Details Section
                    keyDetailsSection
                    
                    // Description Section
                    descriptionSection
                    
                    // Eligibility Section
                    if !grant.eligibility.isEmpty {
                        eligibilitySection
                    }
                    
                    // Requirements Section
                    if !grant.requirements.isEmpty {
                        requirementsSection
                    }
                    
                    // Tags Section
                    if !grant.tags.isEmpty {
                        tagsSection
                    }
                    
                    // Action Buttons Section
                    actionButtonsSection
                }
                .padding()
            }
            .navigationTitle("Grant Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    favoriteButton
                }
            }
        }
        .sheet(isPresented: $showingApplication) {
            SafariView(url: URL(string: grant.applicationURL)!)
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: grant.category.icon)
                    .font(.title2)
                    .foregroundColor(.accentColor)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(grant.category.rawValue)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.accentColor)
                    
                    Text(grant.organization)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if let matchScore = grant.matchScore {
                    MatchScoreBadge(score: matchScore)
                }
            }
            
            Text(grant.title)
                .font(.title)
                .fontWeight(.bold)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Key Details Section
    private var keyDetailsSection: some View {
        VStack(spacing: 16) {
            HStack {
                DetailCard(
                    icon: "dollarsign.circle.fill",
                    title: "Grant Amount",
                    value: grant.amount.displayString,
                    color: .green
                )
                
                DetailCard(
                    icon: "calendar.circle.fill",
                    title: "Deadline",
                    value: deadlineText,
                    color: deadlineColor
                )
            }
            
            HStack {
                DetailCard(
                    icon: "flag.circle.fill",
                    title: "Status",
                    value: grant.status.rawValue,
                    color: Color(grant.status.color)
                )
                
                DetailCard(
                    icon: "clock.circle.fill",
                    title: "Time Left",
                    value: timeLeftText,
                    color: deadlineColor
                )
            }
        }
    }
    
    // MARK: - Description Section
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Description")
                .font(.headline)
                .fontWeight(.semibold)
            
            Text(grant.description)
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
    
    // MARK: - Eligibility Section
    private var eligibilitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Eligibility Requirements")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(grant.eligibility, id: \.self) { requirement in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.caption)
                            .padding(.top, 2)
                        
                        Text(requirement)
                            .font(.body)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        Spacer()
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
    
    // MARK: - Requirements Section
    private var requirementsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Application Requirements")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(grant.requirements, id: \.self) { requirement in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "doc.circle.fill")
                            .foregroundColor(.blue)
                            .font(.caption)
                            .padding(.top, 2)
                        
                        Text(requirement)
                            .font(.body)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        Spacer()
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
    
    // MARK: - Tags Section
    private var tagsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tags")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: [
                GridItem(.adaptive(minimum: 100))
            ], spacing: 8) {
                ForEach(grant.tags, id: \.self) { tag in
                    Text(tag)
                        .font(.caption)
                        .fontWeight(.medium)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.accentColor.opacity(0.1))
                        .foregroundColor(.accentColor)
                        .cornerRadius(20)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Action Buttons Section
    private var actionButtonsSection: some View {
        VStack(spacing: 12) {
            Button(action: {
                showingApplication = true
            }) {
                HStack {
                    Image(systemName: "paperplane.fill")
                    Text("Apply Now")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.accentColor)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            
            Button(action: {
                // TODO: Implement create proposal functionality
            }) {
                HStack {
                    Image(systemName: "doc.text.fill")
                    Text("Create Proposal")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.secondary.opacity(0.1))
                .foregroundColor(.primary)
                .cornerRadius(12)
            }
        }
        .padding(.top)
    }
    
    // MARK: - Favorite Button
    private var favoriteButton: some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.2)) {
                grant.isFavorite.toggle()
            }
        }) {
            Image(systemName: grant.isFavorite ? "heart.fill" : "heart")
                .foregroundColor(grant.isFavorite ? .red : .gray)
                .font(.title2)
        }
    }
    
    // MARK: - Computed Properties
    private var deadlineText: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: grant.deadline)
    }
    
    private var timeLeftText: String {
        let days = daysUntilDeadline
        if days < 0 {
            return "Expired"
        } else if days == 0 {
            return "Today"
        } else if days == 1 {
            return "1 day"
        } else {
            return "\(days) days"
        }
    }
    
    private var daysUntilDeadline: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: grant.deadline).day ?? 0
    }
    
    private var deadlineColor: Color {
        let days = daysUntilDeadline
        if days <= 0 { return .red }
        if days <= 7 { return .orange }
        if days <= 30 { return .yellow }
        return .green
    }
}

// MARK: - Detail Card Component
struct DetailCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

// MARK: - Safari View for External Links
import SafariServices

struct SafariView: UIViewControllerRepresentable {
    let url: URL
    
    func makeUIViewController(context: Context) -> SFSafariViewController {
        return SFSafariViewController(url: url)
    }
    
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {
        // No updates needed
    }
}

// MARK: - Preview
#Preview {
    GrantDetailView(grant: Grant(
        title: "Educational Technology Innovation Grant",
        organization: "Department of Education",
        amount: GrantAmount(min: 50000, max: 150000, average: 100000),
        deadline: Calendar.current.date(byAdding: .day, value: 45, to: Date()) ?? Date(),
        category: .education,
        eligibility: [
            "501(c)(3) nonprofit organization",
            "Educational institution",
            "Minimum 2 years of operation"
        ],
        description: "This grant supports innovative educational technology projects that enhance learning outcomes for K-12 students. Projects should demonstrate measurable impact on student engagement and academic performance.",
        applicationURL: "https://example.com/apply",
        requirements: [
            "Detailed project proposal",
            "Budget breakdown",
            "Letters of support",
            "Evaluation plan"
        ],
        matchScore: 0.87,
        tags: ["Education", "Technology", "K-12", "Innovation"],
        isFavorite: false
    ))
}