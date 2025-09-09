import SwiftUI
import SwiftData

/// Progress tracking system that encourages Maria with gentle streaks and positive reinforcement
/// Focus on celebration over competition, progress over perfection
struct ProgressTrackerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var userStats: [UserStats]
    
    var currentStats: UserStats {
        userStats.first ?? UserStats()
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Encouraging header
                headerSection
                
                // Current streak display
                streakSection
                
                // Weekly progress
                weeklyProgressSection
                
                // Monthly achievements
                monthlyAchievementsSection
                
                // Encouraging stats
                lifetimeStatsSection
            }
            .padding()
        }
        .background(Color("BackgroundGradient"))
    }
}

// MARK: - Header Section
extension ProgressTrackerView {
    private var headerSection: some View {
        VStack(spacing: 12) {
            Text(getPersonalizedGreeting())
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
            
            Text(getEncouragingSubtitle())
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color("CardBackground"))
        .cornerRadius(16)
    }
    
    private func getPersonalizedGreeting() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        let name = currentStats.userName.isEmpty ? "there" : currentStats.userName
        
        switch hour {
        case 22...23, 0...5:
            return "Working late tonight, \\(name)? Your dedication is inspiring!"
        case 6...11:
            return "Good morning, \\(name)! Ready to discover something amazing today?"
        case 12...17:
            return "Afternoon, \\(name)! Perfect time for some grant hunting."
        default:
            return "Evening, \\(name)! Great time to explore new opportunities."
        }
    }
    
    private func getEncouragingSubtitle() -> String {
        let totalGrants = currentStats.grantsExplored
        let streak = currentStats.currentStreak
        
        if totalGrants == 0 {
            return "Every great journey starts with a single step. Let's find your first grant!"
        } else if streak >= 7 {
            return "\\(streak) days of consistency! You're building something incredible."
        } else if totalGrants >= 50 {
            return "\\(totalGrants) grants explored! You're becoming a real pro at this."
        } else {
            return "\\(totalGrants) grants explored so far. Each search brings you closer to success!"
        }
    }
}

// MARK: - Streak Section
extension ProgressTrackerView {
    private var streakSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Discovery Streak")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                if currentStats.currentStreak > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .foregroundColor(.orange)
                        Text("\\(currentStats.currentStreak)")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.orange)
                    }
                }
            }
            
            // Streak visualization
            StreakVisualization(
                currentStreak: currentStats.currentStreak,
                longestStreak: currentStats.longestStreak
            )
            
            // Encouraging message based on streak
            Text(getStreakMessage())
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
        .background(Color("CardBackground"))
        .cornerRadius(16)
    }
    
    private func getStreakMessage() -> String {
        let streak = currentStats.currentStreak
        
        switch streak {
        case 0:
            return "Ready to start a new streak? Every day of exploration counts!"
        case 1:
            return "Great start! One day of progress is something to celebrate."
        case 2...6:
            return "You're building momentum! \\(streak) days of consistent effort."
        case 7...13:
            return "Amazing! \\(streak) days in a row. You're developing a powerful habit."
        case 14...29:
            return "Incredible dedication! \\(streak) days shows real commitment to your goals."
        default:
            return "Legendary! \\(streak) days of consistency. You're an inspiration!"
        }
    }
}

// MARK: - Weekly Progress Section
extension ProgressTrackerView {
    private var weeklyProgressSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("This Week's Journey")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text("\\(currentStats.weeklyGrants) grants")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.blue)
            }
            
            // Weekly progress ring
            WeeklyProgressRing(
                progress: Double(currentStats.weeklyGrants) / 10.0, // Target of 10 per week
                grantsThisWeek: currentStats.weeklyGrants
            )
            
            // Daily activity dots
            WeeklyActivityDots(activities: currentStats.weeklyActivity)
            
            Text(getWeeklyEncouragement())
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color("CardBackground"))
        .cornerRadius(16)
    }
    
    private func getWeeklyEncouragement() -> String {
        let weekly = currentStats.weeklyGrants
        
        if weekly == 0 {
            return "No pressure! When you're ready, there are amazing grants waiting to be discovered."
        } else if weekly < 3 {
            return "Every grant you explore teaches you something valuable about the funding landscape."
        } else if weekly < 7 {
            return "Great progress! You're staying active and learning about new opportunities."
        } else {
            return "Fantastic week! \\(weekly) grants explored shows real dedication to your goals."
        }
    }
}

// MARK: - Monthly Achievements Section
extension ProgressTrackerView {
    private var monthlyAchievementsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Monthly Milestones")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                if currentStats.monthlyAchievements.count > 0 {
                    Text("\\(currentStats.monthlyAchievements.count)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.green)
                }
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(getMonthlyMilestones(), id: \.id) { milestone in
                    MilestoneCard(milestone: milestone)
                }
            }
        }
        .padding()
        .background(Color("CardBackground"))
        .cornerRadius(16)
    }
    
    private func getMonthlyMilestones() -> [Milestone] {
        [
            Milestone(
                id: "explorer",
                icon: "magnifyingglass.circle.fill",
                title: "Explorer",
                description: "10 grants discovered",
                isAchieved: currentStats.monthlyGrants >= 10,
                progress: Double(currentStats.monthlyGrants) / 10.0
            ),
            Milestone(
                id: "organizer",
                icon: "bookmark.circle.fill",
                title: "Organizer",
                description: "5 grants bookmarked",
                isAchieved: currentStats.monthlyBookmarks >= 5,
                progress: Double(currentStats.monthlyBookmarks) / 5.0
            ),
            Milestone(
                id: "applicant",
                icon: "paperplane.circle.fill",
                title: "Applicant",
                description: "1 application submitted",
                isAchieved: currentStats.monthlyApplications >= 1,
                progress: Double(currentStats.monthlyApplications) / 1.0
            ),
            Milestone(
                id: "networker",
                icon: "person.2.circle.fill",
                title: "Community Member",
                description: "Share a success story",
                isAchieved: currentStats.hasSharedStory,
                progress: currentStats.hasSharedStory ? 1.0 : 0.0
            ),
            Milestone(
                id: "consistent",
                icon: "calendar.circle.fill",
                title: "Consistent",
                description: "5+ day streak",
                isAchieved: currentStats.longestStreakThisMonth >= 5,
                progress: Double(currentStats.longestStreakThisMonth) / 5.0
            ),
            Milestone(
                id: "winner",
                icon: "trophy.circle.fill",
                title: "Winner",
                description: "Grant awarded",
                isAchieved: currentStats.grantsWon > 0,
                progress: currentStats.grantsWon > 0 ? 1.0 : 0.0
            )
        ]
    }
}

// MARK: - Lifetime Stats Section
extension ProgressTrackerView {
    private var lifetimeStatsSection: some View {
        VStack(spacing: 16) {
            Text("Your Amazing Journey")
                .font(.headline)
                .foregroundColor(.primary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                StatCard(
                    icon: "magnifyingglass",
                    title: "Grants Explored",
                    value: "\\(currentStats.grantsExplored)",
                    subtitle: "Each one teaches you something new",
                    color: .blue
                )
                
                StatCard(
                    icon: "bookmark",
                    title: "Grants Bookmarked",
                    value: "\\(currentStats.grantsBookmarked)",
                    subtitle: "Building your opportunities list",
                    color: .purple
                )
                
                StatCard(
                    icon: "paperplane",
                    title: "Applications Sent",
                    value: "\\(currentStats.applicationsSubmitted)",
                    subtitle: "Every submission is brave",
                    color: .green
                )
                
                StatCard(
                    icon: "trophy",
                    title: "Grants Won",
                    value: "\\(currentStats.grantsWon)",
                    subtitle: "Success through persistence",
                    color: .gold
                )
            }
            
            if currentStats.totalFundingReceived > 0 {
                VStack(spacing: 8) {
                    Text("Total Funding Secured")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("$\\(Int(currentStats.totalFundingReceived).formatted())")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                    
                    Text("Your hard work is paying off!")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.green.opacity(0.1))
                .cornerRadius(12)
            }
        }
        .padding()
        .background(Color("CardBackground"))
        .cornerRadius(16)
    }
}

// MARK: - Supporting Views

struct StreakVisualization: View {
    let currentStreak: Int
    let longestStreak: Int
    
    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                ForEach(0..<min(currentStreak, 10), id: \.self) { _ in
                    Circle()
                        .fill(Color.orange.gradient)
                        .frame(width: 12, height: 12)
                }
                
                if currentStreak > 10 {
                    Text("+\\(currentStreak - 10)")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.orange)
                }
                
                // Empty circles for visual consistency
                ForEach(0..<max(0, 10 - currentStreak), id: \.self) { _ in
                    Circle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 12, height: 12)
                }
            }
            
            if longestStreak > currentStreak {
                Text("Your record: \\(longestStreak) days")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct WeeklyProgressRing: View {
    let progress: Double
    let grantsThisWeek: Int
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                .frame(width: 100, height: 100)
            
            Circle()
                .trim(from: 0, to: min(progress, 1.0))
                .stroke(
                    Color.blue.gradient,
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .frame(width: 100, height: 100)
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 1), value: progress)
            
            VStack(spacing: 2) {
                Text("\\(grantsThisWeek)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
                
                Text("this week")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct WeeklyActivityDots: View {
    let activities: [Bool] // 7 days, true if active
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<7) { day in
                VStack(spacing: 4) {
                    Circle()
                        .fill(activities[day] ? Color.green : Color.gray.opacity(0.3))
                        .frame(width: 8, height: 8)
                    
                    Text(dayLabel(for: day))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    private func dayLabel(for day: Int) -> String {
        let days = ["S", "M", "T", "W", "T", "F", "S"]
        return days[day]
    }
}

struct MilestoneCard: View {
    let milestone: Milestone
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(milestone.isAchieved ? Color.green.opacity(0.2) : Color.gray.opacity(0.1))
                    .frame(width: 40, height: 40)
                
                Image(systemName: milestone.icon)
                    .font(.title3)
                    .foregroundColor(milestone.isAchieved ? .green : .gray)
            }
            
            Text(milestone.title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
            
            Text(milestone.description)
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            
            if !milestone.isAchieved && milestone.progress > 0 {
                ProgressView(value: milestone.progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                    .scaleEffect(x: 1, y: 0.5)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
        .background(milestone.isAchieved ? Color.green.opacity(0.05) : Color.clear)
        .cornerRadius(8)
    }
}

struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color("StatCardBackground"))
        .cornerRadius(12)
    }
}

// MARK: - Data Models

@Model
class UserStats {
    var userName: String = ""
    var grantsExplored: Int = 0
    var grantsBookmarked: Int = 0
    var applicationsSubmitted: Int = 0
    var grantsWon: Int = 0
    var totalFundingReceived: Double = 0
    var currentStreak: Int = 0
    var longestStreak: Int = 0
    var lastActiveDate: Date = Date()
    var weeklyGrants: Int = 0
    var weeklyActivity: [Bool] = Array(repeating: false, count: 7)
    var monthlyGrants: Int = 0
    var monthlyBookmarks: Int = 0
    var monthlyApplications: Int = 0
    var monthlyAchievements: [String] = []
    var hasSharedStory: Bool = false
    var longestStreakThisMonth: Int = 0
    
    init() {}
}

struct Milestone: Identifiable {
    let id: String
    let icon: String
    let title: String
    let description: String
    let isAchieved: Bool
    let progress: Double
}

// MARK: - Color Extensions
extension Color {
    static let gold = Color(red: 1.0, green: 0.84, blue: 0.0)
}

#Preview {
    ProgressTrackerView()
        .modelContainer(for: UserStats.self, inMemory: true)
}