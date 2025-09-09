import SwiftUI
import SwiftData
import PhotosUI

/// Success story sharing system to inspire and connect the GrantWise community
/// Designed to help educators like Maria share their wins and learn from others
struct SuccessStoriesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \\SuccessStory.dateCreated, order: .reverse) 
    private var stories: [SuccessStory]
    
    @State private var showingShareStory = false
    @State private var selectedFilter: StoryFilter = .all
    @State private var searchText = ""
    
    var filteredStories: [SuccessStory] {
        var filtered = stories
        
        // Apply filter
        switch selectedFilter {
        case .all:
            break
        case .teachers:
            filtered = filtered.filter { $0.userRole == "Teacher" }
        case .nonprofits:
            filtered = filtered.filter { $0.userRole.contains("Nonprofit") }
        case .recent:
            let oneWeekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
            filtered = filtered.filter { $0.dateCreated >= oneWeekAgo }
        case .highAmount:
            filtered = filtered.filter { $0.grantAmount >= 10000 }
        }
        
        // Apply search
        if !searchText.isEmpty {
            filtered = filtered.filter { story in
                story.title.localizedCaseInsensitiveContains(searchText) ||
                story.story.localizedCaseInsensitiveContains(searchText) ||
                story.grantType.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return filtered
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Inspiring header
                headerSection
                
                // Filters and search
                filterSection
                
                // Success stories
                storiesSection
            }
            .navigationTitle("Success Stories")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingShareStory = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
        }
        .sheet(isPresented: $showingShareStory) {
            ShareSuccessStoryView()
        }
    }
}

// MARK: - Header Section
extension SuccessStoriesView {
    private var headerSection: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Real Stories, Real Impact")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text("Every success started with someone brave enough to try")
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    Text("$\\(totalFundingSecured.formatted(.currency(code: "USD")))")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                    
                    Text("secured together")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color("HeaderBackground"))
            .cornerRadius(16)
        }
        .padding(.horizontal)
    }
    
    private var totalFundingSecured: Double {
        stories.reduce(0) { $0 + $1.grantAmount }
    }
}

// MARK: - Filter Section
extension SuccessStoriesView {
    private var filterSection: some View {
        VStack(spacing: 12) {
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                
                TextField("Search stories by topic, role, or keyword...", text: $searchText)
                    .textFieldStyle(PlainTextFieldStyle())
                
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding()
            .background(Color("SearchBackground"))
            .cornerRadius(12)
            
            // Filter buttons
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(StoryFilter.allCases, id: \.self) { filter in
                        FilterButton(
                            title: filter.displayName,
                            count: getFilterCount(filter),
                            isSelected: selectedFilter == filter,
                            onTap: { selectedFilter = filter }
                        )
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.horizontal)
    }
    
    private func getFilterCount(_ filter: StoryFilter) -> Int {
        switch filter {
        case .all: return stories.count
        case .teachers: return stories.filter { $0.userRole == "Teacher" }.count
        case .nonprofits: return stories.filter { $0.userRole.contains("Nonprofit") }.count
        case .recent:
            let oneWeekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
            return stories.filter { $0.dateCreated >= oneWeekAgo }.count
        case .highAmount: return stories.filter { $0.grantAmount >= 10000 }.count
        }
    }
}

// MARK: - Stories Section
extension SuccessStoriesView {
    private var storiesSection: some View {
        ScrollView {
            if filteredStories.isEmpty {
                emptyState
            } else {
                LazyVStack(spacing: 16) {
                    ForEach(filteredStories) { story in
                        SuccessStoryCard(story: story)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .padding()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: filteredStories.count)
    }
    
    private var emptyState: some View {
        VStack(spacing: 24) {
            Image(systemName: "star.circle")
                .font(.system(size: 60))
                .foregroundColor(.secondary.opacity(0.5))
            
            VStack(spacing: 12) {
                Text("No stories yet")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(getEmptyStateMessage())
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
            }
            
            Button("Share the First Story") {
                showingShareStory = true
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func getEmptyStateMessage() -> String {
        switch selectedFilter {
        case .all:
            return "Be the first to inspire others! Share your grant success story and help others believe in their dreams."
        case .teachers:
            return "No teacher stories yet. Your classroom victories could inspire thousands of educators!"
        case .nonprofits:
            return "Nonprofit stories are waiting to be told. Share how your organization is making a difference."
        case .recent:
            return "No recent stories this week. Share your latest win to celebrate with the community!"
        case .highAmount:
            return "No major funding stories yet. Did you secure significant funding? Your story could inspire others to aim higher!"
        }
    }
}

// MARK: - Supporting Views

struct FilterButton: View {
    let title: String
    let count: Int
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 6) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .regular)
                
                if count > 0 {
                    Text("\\(count)")
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(isSelected ? Color.white : Color.secondary.opacity(0.2))
                        .cornerRadius(8)
                }
            }
            .foregroundColor(isSelected ? .white : .primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(isSelected ? Color.blue : Color("FilterBackground"))
            .cornerRadius(20)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SuccessStoryCard: View {
    let story: SuccessStory
    @State private var showingFullStory = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header with author info
            HStack(spacing: 12) {
                // Author avatar
                if let avatarData = story.authorAvatar,
                   let uiImage = UIImage(data: avatarData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 50, height: 50)
                        .clipShape(Circle())
                } else {
                    Circle()
                        .fill(Color.blue.opacity(0.2))
                        .frame(width: 50, height: 50)
                        .overlay {
                            Text(String(story.authorName.prefix(2)))
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(.blue)
                        }
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(story.authorName)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    HStack {
                        Text(story.userRole)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        if !story.location.isEmpty {
                            Text("• \\(story.location)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(story.dateCreated, style: .relative)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Grant info
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(story.title)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Text("$\\(Int(story.grantAmount).formatted())")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                }
                
                Text(story.grantType)
                    .font(.subheadline)
                    .foregroundColor(.blue)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)
            }
            
            // Story preview
            VStack(alignment: .leading, spacing: 8) {
                Text(story.story.prefix(200) + (story.story.count > 200 ? "..." : ""))
                    .font(.body)
                    .foregroundColor(.primary)
                    .lineLimit(showingFullStory ? nil : 4)
                    .animation(.easeInOut(duration: 0.3), value: showingFullStory)
                
                if story.story.count > 200 {
                    Button(showingFullStory ? "Show less" : "Read more") {
                        withAnimation {
                            showingFullStory.toggle()
                        }
                    }
                    .font(.caption)
                    .foregroundColor(.blue)
                }
            }
            
            // Impact metrics
            if story.studentsImpacted > 0 || story.communityReach > 0 {
                HStack(spacing: 24) {
                    if story.studentsImpacted > 0 {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\\(story.studentsImpacted)")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.orange)
                            Text("students impacted")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    if story.communityReach > 0 {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\\(story.communityReach)")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.purple)
                            Text("community members reached")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                }
                .padding(.top, 8)
            }
            
            // Story image if available
            if let imageData = story.storyImage,
               let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(maxHeight: 200)
                    .cornerRadius(12)
                    .clipped()
            }
            
            // Tags
            if !story.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(story.tags, id: \.self) { tag in
                            Text(tag)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color("TagBackground"))
                                .cornerRadius(8)
                        }
                    }
                    .padding(.horizontal, 1)
                }
            }
            
            // Engagement actions
            HStack {
                Button {
                    // Heart/Like action
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "heart")
                        Text("\\(story.likes)")
                    }
                    .font(.caption)
                    .foregroundColor(.pink)
                }
                
                Spacer()
                
                Button("Share Story") {
                    shareStory(story)
                }
                .font(.caption)
                .foregroundColor(.blue)
                
                Button("Contact Author") {
                    contactAuthor(story)
                }
                .font(.caption)
                .foregroundColor(.green)
            }
            .padding(.top, 8)
        }
        .padding()
        .background(Color("StoryCardBackground"))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
    
    private func shareStory(_ story: SuccessStory) {
        // Implementation for sharing story
        let shareText = "Inspiring success story: \\(story.title) - $\\(Int(story.grantAmount)) secured! Check out GrantWise for more success stories."
        let activityVC = UIActivityViewController(activityItems: [shareText], applicationActivities: nil)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootViewController = window.rootViewController {
            rootViewController.present(activityVC, animated: true)
        }
    }
    
    private func contactAuthor(_ story: SuccessStory) {
        // Implementation for contacting author (could open message composer)
    }
}

// MARK: - Share Success Story View

struct ShareSuccessStoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var grantAmount = ""
    @State private var grantType = ""
    @State private var story = ""
    @State private var location = ""
    @State private var studentsImpacted = ""
    @State private var communityReach = ""
    @State private var tags: [String] = []
    @State private var newTag = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var storyImage: Data?
    
    var body: some View {
        NavigationView {
            Form {
                Section("Your Amazing Achievement") {
                    TextField("Grant title (e.g., STEM Education Grant)", text: $title)
                        .textInputAutocapitalization(.words)
                    
                    TextField("Amount received", text: $grantAmount)
                        .keyboardType(.numberPad)
                    
                    TextField("Grant type (e.g., Education, Health, Arts)", text: $grantType)
                        .textInputAutocapitalization(.words)
                }
                
                Section("Your Story") {
                    TextEditor(text: $story)
                        .frame(minHeight: 120)
                        .overlay(alignment: .topLeading) {
                            if story.isEmpty {
                                Text("Share your journey! How did you find this grant? What challenges did you overcome? How will it impact your work?")
                                    .foregroundColor(.secondary)
                                    .padding(.top, 8)
                                    .padding(.leading, 4)
                                    .allowsHitTesting(false)
                            }
                        }
                }
                
                Section("Location & Impact") {
                    TextField("City, State (optional)", text: $location)
                        .textInputAutocapitalization(.words)
                    
                    TextField("Students impacted (if applicable)", text: $studentsImpacted)
                        .keyboardType(.numberPad)
                    
                    TextField("Community members reached (if applicable)", text: $communityReach)
                        .keyboardType(.numberPad)
                }
                
                Section("Photo") {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        if storyImage != nil {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                Text("Photo selected")
                            }
                        } else {
                            HStack {
                                Image(systemName: "camera")
                                Text("Add a photo (optional)")
                            }
                        }
                    }
                } footer: {
                    Text("Add a photo of your classroom, project, or celebration!")
                }
                
                Section("Tags") {
                    HStack {
                        TextField("Add tag", text: $newTag)
                            .onSubmit {
                                if !newTag.isEmpty && !tags.contains(newTag) {
                                    tags.append(newTag)
                                    newTag = ""
                                }
                            }
                        
                        Button("Add") {
                            if !newTag.isEmpty && !tags.contains(newTag) {
                                tags.append(newTag)
                                newTag = ""
                            }
                        }
                        .disabled(newTag.isEmpty)
                    }
                    
                    if !tags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(tags, id: \.self) { tag in
                                    HStack {
                                        Text(tag)
                                        Button {
                                            tags.removeAll { $0 == tag }
                                        } label: {
                                            Image(systemName: "xmark")
                                        }
                                    }
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.blue.opacity(0.1))
                                    .cornerRadius(8)
                                }
                            }
                        }
                    }
                } footer: {
                    Text("Tags help others find stories like yours (e.g., Science, Elementary, Rural)")
                }
            }
            .navigationTitle("Share Your Success")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Share") {
                        shareStory()
                    }
                    .disabled(!canShare)
                    .fontWeight(.semibold)
                }
            }
        }
        .onChange(of: selectedPhoto) { _, newValue in
            Task {
                if let data = try? await newValue?.loadTransferable(type: Data.self) {
                    storyImage = data
                }
            }
        }
    }
    
    private var canShare: Bool {
        !title.isEmpty && !grantAmount.isEmpty && !story.isEmpty
    }
    
    private func shareStory() {
        let successStory = SuccessStory(
            title: title,
            story: story,
            grantAmount: Double(grantAmount) ?? 0,
            grantType: grantType.isEmpty ? "General" : grantType,
            authorName: "Your Name", // Would come from user profile
            userRole: "Teacher", // Would come from user profile
            location: location,
            studentsImpacted: Int(studentsImpacted) ?? 0,
            communityReach: Int(communityReach) ?? 0,
            tags: tags,
            storyImage: storyImage,
            dateCreated: Date()
        )
        
        modelContext.insert(successStory)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Failed to save success story: \\(error)")
        }
    }
}

// MARK: - Data Models

enum StoryFilter: CaseIterable {
    case all, teachers, nonprofits, recent, highAmount
    
    var displayName: String {
        switch self {
        case .all: return "All Stories"
        case .teachers: return "Teachers"
        case .nonprofits: return "Nonprofits"
        case .recent: return "This Week"
        case .highAmount: return "$10K+"
        }
    }
}

@Model
class SuccessStory {
    var id: UUID = UUID()
    var title: String
    var story: String
    var grantAmount: Double
    var grantType: String
    var authorName: String
    var userRole: String
    var location: String
    var studentsImpacted: Int
    var communityReach: Int
    var tags: [String]
    var storyImage: Data?
    var authorAvatar: Data?
    var dateCreated: Date
    var likes: Int = 0
    var isVerified: Bool = false
    
    init(
        title: String,
        story: String,
        grantAmount: Double,
        grantType: String,
        authorName: String,
        userRole: String,
        location: String = "",
        studentsImpacted: Int = 0,
        communityReach: Int = 0,
        tags: [String] = [],
        storyImage: Data? = nil,
        authorAvatar: Data? = nil,
        dateCreated: Date = Date()
    ) {
        self.title = title
        self.story = story
        self.grantAmount = grantAmount
        self.grantType = grantType
        self.authorName = authorName
        self.userRole = userRole
        self.location = location
        self.studentsImpacted = studentsImpacted
        self.communityReach = communityReach
        self.tags = tags
        self.storyImage = storyImage
        self.authorAvatar = authorAvatar
        self.dateCreated = dateCreated
    }
}

#Preview {
    SuccessStoriesView()
        .modelContainer(for: SuccessStory.self, inMemory: true)
}