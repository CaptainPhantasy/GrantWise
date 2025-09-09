import SwiftUI
import SwiftData

/// Community leaderboard designed around positive reinforcement and celebration
/// No losing or competition pressure - everyone gets recognition for their unique contributions
struct CommunityLeaderboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \\CommunityMember.totalGrants, order: .reverse) 
    private var members: [CommunityMember]
    
    @State private var selectedCategory: LeaderboardCategory = .exploration
    @State private var selectedTimeframe: TimeFrame = .thisMonth
    @State private var showingUserProfile = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Encouraging header
                    communityHeader
                    
                    // Category and timeframe selection
                    selectionControls
                    
                    // Featured achievements
                    featuredAchievements
                    
                    // Category leaderboard
                    categoryLeaderboard
                    
                    // Community spotlights
                    communitySpotlights
                }
                .padding()
            }
            .navigationTitle("Our Amazing Community")
            .background(Color("CommunityBackground"))
        }
    }
}

// MARK: - Community Header
extension CommunityLeaderboardView {
    private var communityHeader: some View {
        VStack(spacing: 16) {
            // Community stats with celebration
            HStack(spacing: 24) {
                CommunityStatCard(
                    title: "Active Explorers",
                    value: "\\(members.count)",
                    icon: "person.3.fill",
                    color: .blue
                )
                
                CommunityStatCard(
                    title: "Grants Found",
                    value: "\\(totalGrantsFound)",
                    icon: "magnifyingglass.circle.fill",
                    color: .green
                )
                
                CommunityStatCard(
                    title: "Success Stories",
                    value: "\\(totalSuccessStories)",
                    icon: "trophy.fill",
                    color: .gold
                )
            }
            
            Text(getCommunityMessage())
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
        .background(Color("HeaderCardBackground"))
        .cornerRadius(20)
    }
    
    private var totalGrantsFound: Int {
        members.reduce(0) { $0 + $1.totalGrants }
    }
    
    private var totalSuccessStories: Int {
        members.reduce(0) { $0 + $1.successStories }
    }
    
    private func getCommunityMessage() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        
        switch hour {
        case 22...23, 0...5:
            return "Even in the quiet hours, our community is making progress. Every search matters!"
        case 6...11:
            return "Good morning, grant seekers! Our community has discovered \\(totalGrantsFound) opportunities together."
        default:
            return "Together we're stronger! Our community celebrates every step forward, big or small."
        }
    }
}

// MARK: - Selection Controls
extension CommunityLeaderboardView {
    private var selectionControls: some View {
        VStack(spacing: 16) {
            // Category picker
            Picker("Category", selection: $selectedCategory) {
                ForEach(LeaderboardCategory.allCases, id: \.self) { category in
                    HStack {
                        Image(systemName: category.icon)
                        Text(category.displayName)
                    }
                    .tag(category)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .background(Color("PickerBackground"))
            .cornerRadius(8)
            
            // Timeframe picker
            Picker("Timeframe", selection: $selectedTimeframe) {
                ForEach(TimeFrame.allCases, id: \.self) { timeframe in
                    Text(timeframe.displayName).tag(timeframe)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .background(Color("PickerBackground"))
            .cornerRadius(8)
        }
    }
}

// MARK: - Featured Achievements
extension CommunityLeaderboardView {
    private var featuredAchievements: some View {
        VStack(spacing: 16) {
            HStack {
                Text("This Week's Celebrations")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(getRecentAchievements()) { achievement in
                        AchievementHighlightCard(achievement: achievement)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    private func getRecentAchievements() -> [CommunityAchievement] {
        // Mock recent achievements for demo
        [
            CommunityAchievement(
                id: UUID(),
                memberName: "Sarah M.",
                achievement: "Won her first grant!",
                amount: 2500,
                icon: "trophy.fill",
                color: .gold,
                timeAgo: "2 days ago"
            ),
            CommunityAchievement(
                id: UUID(),
                memberName: "Marcus T.",
                achievement: "30-day discovery streak",
                amount: nil,
                icon: "flame.fill",
                color: .orange,
                timeAgo: "3 days ago"
            ),
            CommunityAchievement(
                id: UUID(),
                memberName: "Elena K.",
                achievement: "Submitted 5th application",
                amount: nil,
                icon: "paperplane.fill",
                color: .blue,
                timeAgo: "1 week ago"
            )
        ]
    }
}

// MARK: - Category Leaderboard
extension CommunityLeaderboardView {
    private var categoryLeaderboard: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: selectedCategory.icon)
                    .foregroundColor(selectedCategory.color)
                Text(selectedCategory.displayName)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text(selectedTimeframe.displayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            LazyVStack(spacing: 12) {
                ForEach(Array(getFilteredMembers().enumerated()), id: \\.element.id) { index, member in
                    CommunityMemberCard(
                        member: member,
                        rank: index + 1,
                        category: selectedCategory,
                        timeframe: selectedTimeframe
                    )
                }
            }
        }
        .padding()
        .background(Color("LeaderboardBackground"))
        .cornerRadius(16)
    }
    
    private func getFilteredMembers() -> [CommunityMember] {
        let filtered = members.filter { member in
            // Filter based on timeframe and activity
            switch selectedTimeframe {
            case .thisWeek:
                return member.weeklyActivity > 0
            case .thisMonth:
                return member.monthlyActivity > 0
            case .allTime:
                return true
            }
        }
        
        // Sort based on category
        return filtered.sorted { member1, member2 in
            switch selectedCategory {
            case .exploration:
                return member1.totalGrants > member2.totalGrants
            case .persistence:
                return member1.applicationsSubmitted > member2.applicationsSubmitted
            case .success:
                return member1.successStories > member2.successStories
            case .community:
                return member1.communityScore > member2.communityScore
            }
        }
    }
}

// MARK: - Community Spotlights
extension CommunityLeaderboardView {
    private var communitySpotlights: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Community Spotlights")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            VStack(spacing: 12) {
                // Rising Star
                if let risingStar = getRisingStar() {
                    SpotlightCard(
                        title: "Rising Star ⭐",
                        member: risingStar,
                        description: "Most improved this month",
                        color: .purple
                    )
                }
                
                // Helping Hand
                if let helpingHand = getHelpingHand() {
                    SpotlightCard(
                        title: "Helping Hand 🤝",
                        member: helpingHand,
                        description: "Most supportive community member",
                        color: .pink
                    )
                }
                
                // Steady Achiever
                if let steadyAchiever = getSteadyAchiever() {
                    SpotlightCard(
                        title: "Steady Achiever 📈",
                        member: steadyAchiever,
                        description: "Consistent progress every week",
                        color: .mint
                    )
                }
            }
        }
    }
    
    private func getRisingStar() -> CommunityMember? {
        members.max(by: { $0.monthlyGrowth < $1.monthlyGrowth })
    }
    
    private func getHelpingHand() -> CommunityMember? {
        members.max(by: { $0.communityScore < $1.communityScore })
    }
    
    private func getSteadyAchiever() -> CommunityMember? {
        members.max(by: { $0.consistencyScore < $1.consistencyScore })
    }
}

// MARK: - Supporting Views

struct CommunityStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

struct AchievementHighlightCard: View {
    let achievement: CommunityAchievement
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(achievement.color.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: achievement.icon)
                    .font(.title2)
                    .foregroundColor(achievement.color)
            }
            
            VStack(spacing: 4) {
                Text(achievement.memberName)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(achievement.achievement)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                if let amount = achievement.amount {
                    Text("$\\(amount)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
                
                Text(achievement.timeAgo)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(width: 140, height: 160)
        .background(Color("AchievementCardBackground"))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

struct CommunityMemberCard: View {
    let member: CommunityMember
    let rank: Int
    let category: LeaderboardCategory
    let timeframe: TimeFrame
    
    var body: some View {
        HStack(spacing: 16) {
            // Rank with encouraging design
            ZStack {
                Circle()
                    .fill(rankColor.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Text("#\\(rank)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(rankColor)
            }
            
            // Member info
            VStack(alignment: .leading, spacing: 4) {
                Text(member.displayName)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(getEncouragingTitle(rank: rank, category: category))
                    .font(.caption)
                    .foregroundColor(category.color)
                    .fontWeight(.medium)
                
                Text(getMemberDescription())
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Category-specific metric
            VStack(alignment: .trailing, spacing: 4) {
                Text("\\(getCategoryValue())")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(category.color)
                
                Text(category.metricLabel)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color("MemberCardBackground"))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(rankColor.opacity(0.3), lineWidth: rank <= 3 ? 2 : 0)
        )
    }
    
    private var rankColor: Color {
        switch rank {
        case 1: return .gold
        case 2: return .gray
        case 3: return Color(red: 0.8, green: 0.5, blue: 0.2) // Bronze
        default: return .blue
        }
    }
    
    private func getEncouragingTitle(rank: Int, category: LeaderboardCategory) -> String {
        switch (rank, category) {
        case (1, .exploration): return "Curiosity Champion"
        case (1, .persistence): return "Persistence Pro"
        case (1, .success): return "Success Star"
        case (1, .community): return "Community Hero"
        case (2...3, .exploration): return "Discovery Leader"
        case (2...3, .persistence): return "Dedication Star"
        case (2...3, .success): return "Success Story"
        case (2...3, .community): return "Community Builder"
        case (4...10, _): return "Rising Achiever"
        default: return "Community Member"
        }
    }
    
    private func getMemberDescription() -> String {
        switch category {
        case .exploration:
            return "Discovered \\(member.totalGrants) amazing opportunities"
        case .persistence:
            return "Submitted \\(member.applicationsSubmitted) applications with courage"
        case .success:
            return "Celebrating \\(member.successStories) wins along the journey"
        case .community:
            return "Supporting others with \\(member.communityScore) helpful actions"
        }
    }
    
    private func getCategoryValue() -> Int {
        switch category {
        case .exploration: return member.totalGrants
        case .persistence: return member.applicationsSubmitted
        case .success: return member.successStories
        case .community: return member.communityScore
        }
    }
}

struct SpotlightCard: View {
    let title: String
    let member: CommunityMember
    let description: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(color.opacity(0.2))
                    .frame(width: 60, height: 60)
                
                Text(String(member.displayName.prefix(2)))
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(member.displayName)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(color)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(Color("SpotlightCardBackground"))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Data Models

enum LeaderboardCategory: String, CaseIterable {
    case exploration = "exploration"
    case persistence = "persistence"
    case success = "success"
    case community = "community"
    
    var displayName: String {
        switch self {
        case .exploration: return "Curiosity Champions"
        case .persistence: return "Persistence Pros"
        case .success: return "Success Stars"
        case .community: return "Community Heroes"
        }
    }
    
    var icon: String {
        switch self {
        case .exploration: return "magnifyingglass.circle.fill"
        case .persistence: return "paperplane.circle.fill"
        case .success: return "trophy.circle.fill"
        case .community: return "heart.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .exploration: return .blue
        case .persistence: return .orange
        case .success: return .gold
        case .community: return .pink
        }
    }
    
    var metricLabel: String {
        switch self {
        case .exploration: return "grants found"
        case .persistence: return "applications"
        case .success: return "wins"
        case .community: return "helpful acts"
        }
    }
}

enum TimeFrame: String, CaseIterable {
    case thisWeek = "week"
    case thisMonth = "month"
    case allTime = "all"
    
    var displayName: String {
        switch self {
        case .thisWeek: return "This Week"
        case .thisMonth: return "This Month"
        case .allTime: return "All Time"
        }
    }
}

@Model
class CommunityMember {
    var id: UUID = UUID()
    var displayName: String = ""
    var totalGrants: Int = 0
    var applicationsSubmitted: Int = 0
    var successStories: Int = 0
    var communityScore: Int = 0
    var weeklyActivity: Int = 0
    var monthlyActivity: Int = 0
    var monthlyGrowth: Int = 0
    var consistencyScore: Int = 0
    var joinDate: Date = Date()
    
    init() {}
}

struct CommunityAchievement: Identifiable {
    let id: UUID
    let memberName: String
    let achievement: String
    let amount: Int?
    let icon: String
    let color: Color
    let timeAgo: String
}

// MARK: - Color Extensions
extension Color {
    static let gold = Color(red: 1.0, green: 0.84, blue: 0.0)
    static let mint = Color(red: 0.0, green: 0.8, blue: 0.6)
}

#Preview {
    CommunityLeaderboardView()
        .modelContainer(for: CommunityMember.self, inMemory: true)
}