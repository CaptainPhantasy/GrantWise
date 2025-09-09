import SwiftUI
import SwiftData
import Social

/// Social sharing system for celebrating achievements and inspiring other educators
/// Designed to help Maria share her wins and connect with the community
struct SocialSharingView: View {
    let achievement: Achievement
    @State private var showingShareSheet = false
    @State private var selectedPlatforms: Set<SocialPlatform> = []
    @State private var customMessage = ""
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Achievement celebration header
                    achievementHeader
                    
                    // Pre-written message suggestions
                    messageSection
                    
                    // Platform selection
                    platformSelection
                    
                    // Share button
                    shareButton
                    
                    // Alternative sharing options
                    alternativeOptions
                }
                .padding()
            }
            .navigationTitle("Share Your Win!")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Achievement Header
extension SocialSharingView {
    private var achievementHeader: some View {
        VStack(spacing: 16) {
            // Achievement icon with celebration
            ZStack {
                Circle()
                    .fill(achievement.color.opacity(0.2))
                    .frame(width: 100, height: 100)
                
                Image(systemName: achievement.icon)
                    .font(.system(size: 40))
                    .foregroundColor(achievement.color)
            }
            
            VStack(spacing: 8) {
                Text(achievement.title)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                
                Text(achievement.description)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            if let amount = achievement.grantAmount {
                Text("$\\(Int(amount).formatted())")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
            }
        }
        .padding()
        .background(Color("CelebrationBackground"))
        .cornerRadius(20)
    }
}

// MARK: - Message Section
extension SocialSharingView {
    private var messageSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Share Your Story")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            // Pre-written suggestions
            LazyVStack(spacing: 12) {
                ForEach(getMessageSuggestions(), id: \.id) { suggestion in
                    MessageSuggestionCard(
                        suggestion: suggestion,
                        isSelected: customMessage == suggestion.text,
                        onTap: {
                            customMessage = suggestion.text
                        }
                    )
                }
            }
            
            // Custom message area
            VStack(alignment: .leading, spacing: 8) {
                Text("Or write your own:")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                TextEditor(text: $customMessage)
                    .frame(minHeight: 100)
                    .padding()
                    .background(Color("TextFieldBackground"))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
            }
        }
    }
    
    private func getMessageSuggestions() -> [MessageSuggestion] {
        switch achievement.type {
        case .grantWon:
            return [
                MessageSuggestion(
                    id: "professional",
                    text: "Excited to share that I just secured grant funding for my classroom! Every application was worth the effort. #GrantsForEducators #TeacherWin",
                    tone: "Professional & Inspiring",
                    platforms: [.linkedin, .twitter]
                ),
                MessageSuggestion(
                    id: "personal",
                    text: "Amazing news! Just won a grant for my students! 🎉 Small steps, big impact. Thank you GrantWise for making this possible! #TeachersWin",
                    tone: "Personal & Celebratory",
                    platforms: [.facebook, .twitter]
                ),
                MessageSuggestion(
                    id: "encouraging",
                    text: "To all my fellow educators: keep applying! I just received confirmation of grant funding. Persistence really does pay off! 💪 #NeverGiveUp",
                    tone: "Encouraging Others",
                    platforms: [.facebook, .linkedin]
                )
            ]
            
        case .applicationSubmitted:
            return [
                MessageSuggestion(
                    id: "milestone",
                    text: "Just submitted another grant application! Each one is a step toward funding my students' dreams. The journey continues! #GrantWriting",
                    tone: "Progress Update",
                    platforms: [.linkedin, .twitter]
                ),
                MessageSuggestion(
                    id: "hopeful",
                    text: "Fingers crossed! 🤞 Just sent off a grant application. Whether it's a yes or no, I'm proud of putting myself out there! #TeacherLife",
                    tone: "Hopeful & Honest",
                    platforms: [.facebook, .twitter]
                )
            ]
            
        case .milestone:
            return [
                MessageSuggestion(
                    id: "journey",
                    text: "Celebrating a small win today - reached my \\(achievement.milestoneNumber ?? 10)th grant exploration! Every search teaches me something new. #GrowthMindset",
                    tone: "Reflective Journey",
                    platforms: [.linkedin, .facebook]
                ),
                MessageSuggestion(
                    id: "community",
                    text: "Loving the grant discovery process! Found some amazing opportunities for educators. Shoutout to GrantWise for making it easy! #CommunitySupport",
                    tone: "Community Love",
                    platforms: [.twitter, .facebook]
                )
            ]
        }
    }
}

// MARK: - Platform Selection
extension SocialSharingView {
    private var platformSelection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Choose Platforms")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                ForEach(SocialPlatform.allCases, id: \.self) { platform in
                    PlatformSelectionCard(
                        platform: platform,
                        isSelected: selectedPlatforms.contains(platform),
                        onToggle: {
                            if selectedPlatforms.contains(platform) {
                                selectedPlatforms.remove(platform)
                            } else {
                                selectedPlatforms.insert(platform)
                            }
                        }
                    )
                }
            }
        }
    }
}

// MARK: - Share Button
extension SocialSharingView {
    private var shareButton: some View {
        VStack(spacing: 12) {
            Button(action: shareToSelectedPlatforms) {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("Share My Achievement")
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    selectedPlatforms.isEmpty || customMessage.isEmpty ? 
                    Color.gray : Color.blue.gradient
                )
                .cornerRadius(12)
            }
            .disabled(selectedPlatforms.isEmpty || customMessage.isEmpty)
            
            if selectedPlatforms.isEmpty {
                Text("Select at least one platform to share")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else if customMessage.isEmpty {
                Text("Add a message to share your story")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private func shareToSelectedPlatforms() {
        for platform in selectedPlatforms {
            shareToPlatform(platform)
        }
        
        // Track sharing analytics
        AnalyticsManager.shared.trackAchievementShare(
            achievement: achievement,
            platforms: Array(selectedPlatforms)
        )
        
        dismiss()
    }
    
    private func shareToPlatform(_ platform: SocialPlatform) {
        let shareText = customMessage
        let url = URL(string: "https://grantwise.app")!
        
        switch platform {
        case .twitter:
            shareToTwitter(text: shareText, url: url)
        case .facebook:
            shareToFacebook(text: shareText, url: url)
        case .linkedin:
            shareToLinkedIn(text: shareText, url: url)
        case .email:
            shareViaEmail(text: shareText)
        }
    }
}

// MARK: - Alternative Options
extension SocialSharingView {
    private var alternativeOptions: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Other Ways to Share")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            VStack(spacing: 12) {
                AlternativeShareButton(
                    icon: "envelope",
                    title: "Email Your Network",
                    description: "Send a personal email to colleagues and friends",
                    action: shareViaEmail
                )
                
                AlternativeShareButton(
                    icon: "doc.on.clipboard",
                    title: "Copy to Clipboard",
                    description: "Copy text to paste anywhere you'd like",
                    action: copyToClipboard
                )
                
                AlternativeShareButton(
                    icon: "camera",
                    title: "Create Achievement Image",
                    description: "Generate a beautiful image to share",
                    action: createAchievementImage
                )
            }
        }
    }
    
    private func shareViaEmail() {
        let subject = "Exciting News: \\(achievement.title)"
        let body = """
        Hi there!
        
        I wanted to share some exciting news with you - \\(achievement.description)
        
        \\(customMessage.isEmpty ? getDefaultMessage() : customMessage)
        
        I've been using GrantWise to help me discover and apply for grants, and it's been incredible. If you know any educators or nonprofit workers who could benefit from grant funding, I'd love to recommend it!
        
        Check it out: https://grantwise.app
        
        Best,
        [Your name]
        """
        
        EmailManager.shared.composeEmail(subject: subject, body: body)
    }
    
    private func copyToClipboard() {
        UIPasteboard.general.string = customMessage + "\\n\\nhttps://grantwise.app"
        
        // Show confirmation
        NotificationManager.shared.showSuccess("Copied to clipboard!")
    }
    
    private func createAchievementImage() {
        // Navigate to achievement image creator
        // This would open a view that creates a beautiful graphic
    }
    
    private func getDefaultMessage() -> String {
        switch achievement.type {
        case .grantWon:
            return "I'm thrilled to have secured this funding for my work. Every application brings us closer to our goals!"
        case .applicationSubmitted:
            return "Another step forward in my grant journey. Persistence is key!"
        case .milestone:
            return "Celebrating progress along the way. Small wins lead to big victories!"
        }
    }
}

// MARK: - Supporting Views

struct MessageSuggestionCard: View {
    let suggestion: MessageSuggestion
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(suggestion.tone)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.blue)
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        ForEach(Array(suggestion.platforms.prefix(2)), id: \.self) { platform in
                            Image(systemName: platform.icon)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Text(suggestion.text)
                    .font(.body)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)
            }
            .padding()
            .background(isSelected ? Color.blue.opacity(0.1) : Color("MessageCardBackground"))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct PlatformSelectionCard: View {
    let platform: SocialPlatform
    let isSelected: Bool
    let onToggle: () -> Void
    
    var body: some View {
        Button(action: onToggle) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isSelected ? platform.color.opacity(0.2) : Color.gray.opacity(0.1))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: platform.icon)
                        .font(.title2)
                        .foregroundColor(isSelected ? platform.color : .gray)
                }
                
                Text(platform.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(isSelected ? .primary : .secondary)
            }
            .padding()
            .background(isSelected ? platform.color.opacity(0.05) : Color.clear)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? platform.color : Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct AlternativeShareButton: View {
    let icon: String
    let title: String
    let description: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.blue)
                    .frame(width: 30)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color("AlternativeButtonBackground"))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Data Models

enum SocialPlatform: String, CaseIterable {
    case twitter = "twitter"
    case facebook = "facebook"
    case linkedin = "linkedin"
    case email = "email"
    
    var displayName: String {
        switch self {
        case .twitter: return "Twitter"
        case .facebook: return "Facebook"
        case .linkedin: return "LinkedIn"
        case .email: return "Email"
        }
    }
    
    var icon: String {
        switch self {
        case .twitter: return "bird"
        case .facebook: return "f.square"
        case .linkedin: return "briefcase"
        case .email: return "envelope"
        }
    }
    
    var color: Color {
        switch self {
        case .twitter: return Color(red: 0.11, green: 0.63, blue: 0.95)
        case .facebook: return Color(red: 0.26, green: 0.40, blue: 0.70)
        case .linkedin: return Color(red: 0.11, green: 0.42, blue: 0.71)
        case .email: return Color.gray
        }
    }
}

struct MessageSuggestion: Identifiable {
    let id: String
    let text: String
    let tone: String
    let platforms: Set<SocialPlatform>
}

struct Achievement {
    let type: AchievementType
    let title: String
    let description: String
    let icon: String
    let color: Color
    let grantAmount: Double?
    let milestoneNumber: Int?
    
    enum AchievementType {
        case grantWon
        case applicationSubmitted
        case milestone
    }
}

// MARK: - Platform Integration Functions

extension SocialSharingView {
    private func shareToTwitter(text: String, url: URL) {
        if SLComposeViewController.isAvailable(forServiceType: SLServiceTypeTwitter) {
            let tweetSheet = SLComposeViewController(forServiceType: SLServiceTypeTwitter)
            tweetSheet?.setInitialText(text)
            tweetSheet?.add(url)
            
            // Present the tweet sheet
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first,
               let rootViewController = window.rootViewController {
                rootViewController.present(tweetSheet!, animated: true)
            }
        } else {
            // Fallback to URL scheme
            let tweetText = text.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
            let tweetUrl = "twitter://post?message=\\(tweetText)&url=\\(url.absoluteString)"
            
            if let url = URL(string: tweetUrl), UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            } else {
                // Web fallback
                let webUrl = "https://twitter.com/intent/tweet?text=\\(tweetText)&url=\\(url.absoluteString)"
                if let url = URL(string: webUrl) {
                    UIApplication.shared.open(url)
                }
            }
        }
    }
    
    private func shareToFacebook(text: String, url: URL) {
        let activityVC = UIActivityViewController(
            activityItems: [text, url],
            applicationActivities: nil
        )
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootViewController = window.rootViewController {
            rootViewController.present(activityVC, animated: true)
        }
    }
    
    private func shareToLinkedIn(text: String, url: URL) {
        let linkedInText = text.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let linkedInUrl = "https://www.linkedin.com/sharing/share-offsite/?url=\\(url.absoluteString)"
        
        if let url = URL(string: linkedInUrl) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Manager Classes (Stubs)

class AnalyticsManager {
    static let shared = AnalyticsManager()
    
    func trackAchievementShare(achievement: Achievement, platforms: [SocialPlatform]) {
        // Track sharing event
    }
}

class EmailManager {
    static let shared = EmailManager()
    
    func composeEmail(subject: String, body: String) {
        // Compose email
    }
}

class NotificationManager {
    static let shared = NotificationManager()
    
    func showSuccess(_ message: String) {
        // Show success notification
    }
}

#Preview {
    SocialSharingView(
        achievement: Achievement(
            type: .grantWon,
            title: "Grant Awarded!",
            description: "You've been awarded funding for your classroom project",
            icon: "trophy.circle.fill",
            color: .green,
            grantAmount: 5000,
            milestoneNumber: nil
        )
    )
}