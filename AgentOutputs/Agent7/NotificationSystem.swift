import SwiftUI
import SwiftData
import UserNotifications

/// Gentle notification system designed for Maria and other tired educators
/// Encouraging reminders that never pressure, always support
class GentleNotificationManager: ObservableObject {
    static let shared = GentleNotificationManager()
    
    @Published var notificationPermission: UNAuthorizationStatus = .notDetermined
    
    private init() {
        checkNotificationStatus()
    }
    
    // MARK: - Permission Management
    
    func requestNotificationPermission() async {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .badge, .sound, .provisional]
            )
            
            await MainActor.run {
                notificationPermission = granted ? .authorized : .denied
            }
        } catch {
            print("Notification permission error: \\(error)")
        }
    }
    
    private func checkNotificationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.notificationPermission = settings.authorizationStatus
            }
        }
    }
    
    // MARK: - Grant Deadline Reminders
    
    func scheduleGrantDeadlineReminders(for grant: Grant, user: UserProfile) {
        guard notificationPermission == .authorized else { return }
        
        let reminders = createDeadlineReminders(grant: grant, user: user)
        
        for reminder in reminders {
            scheduleNotification(reminder)
        }
    }
    
    private func createDeadlineReminders(grant: Grant, user: UserProfile) -> [NotificationReminder] {
        let deadlineDate = grant.deadline
        let now = Date()
        
        var reminders: [NotificationReminder] = []
        
        // 2 weeks before - Friendly heads up
        if let twoWeeksDate = Calendar.current.date(byAdding: .day, value: -14, to: deadlineDate),
           twoWeeksDate > now {
            reminders.append(NotificationReminder(
                id: "\\(grant.id)_2weeks",
                date: twoWeeksDate,
                title: "Friendly heads up ✨",
                body: "\\(grant.title) deadline is in 2 weeks. No pressure, just wanted you to know!",
                category: .deadlineReminder,
                grant: grant,
                tone: .gentle
            ))
        }
        
        // 1 week before - Gentle reminder
        if let oneWeekDate = Calendar.current.date(byAdding: .day, value: -7, to: deadlineDate),
           oneWeekDate > now {
            reminders.append(NotificationReminder(
                id: "\\(grant.id)_1week",
                date: oneWeekDate,
                title: "This looks perfect for you 💜",
                body: "\\(grant.title) deadline is next week. It really matches your work!",
                category: .deadlineReminder,
                grant: grant,
                tone: .encouraging
            ))
        }
        
        // 3 days before - Encouraging nudge
        if let threeDaysDate = Calendar.current.date(byAdding: .day, value: -3, to: deadlineDate),
           threeDaysDate > now {
            reminders.append(NotificationReminder(
                id: "\\(grant.id)_3days",
                date: threeDaysDate,
                title: "You've got this! 💪",
                body: "\\(grant.title) deadline in 3 days. Even a quick application is progress!",
                category: .deadlineReminder,
                grant: grant,
                tone: .motivating
            ))
        }
        
        // Day of deadline - No pressure final reminder
        if deadlineDate > now {
            reminders.append(NotificationReminder(
                id: "\\(grant.id)_today",
                date: Calendar.current.date(byAdding: .hour, value: -4, to: deadlineDate) ?? deadlineDate,
                title: "Last chance, but no pressure 🌟",
                body: "\\(grant.title) deadline is today. If not this one, there will be others!",
                category: .deadlineReminder,
                grant: grant,
                tone: .supportive
            ))
        }
        
        return reminders
    }
    
    // MARK: - Daily Discovery Reminders
    
    func scheduleDailyDiscoveryReminder(for user: UserProfile) {
        guard notificationPermission == .authorized else { return }
        
        let preferredTime = user.preferredNotificationTime ?? DateComponents(hour: 19, minute: 0) // Default 7 PM
        
        let reminder = NotificationReminder(
            id: "daily_discovery",
            date: Date(), // Will be recurring
            title: getPersonalizedDailyTitle(user: user),
            body: getPersonalizedDailyBody(user: user),
            category: .dailyDiscovery,
            grant: nil,
            tone: .friendly
        )
        
        scheduleRecurringNotification(reminder, time: preferredTime)
    }
    
    private func getPersonalizedDailyTitle(user: UserProfile) -> String {
        let titles = [
            "New grants are waiting! 🔍",
            "Discovery time, \\(user.firstName)! ✨",
            "Ready for some grant hunting? 🎯",
            "Your next opportunity awaits! 🌟",
            "Time to explore new possibilities! 🚀"
        ]
        
        return titles.randomElement() ?? titles[0]
    }
    
    private func getPersonalizedDailyBody(user: UserProfile) -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        let streak = user.currentStreak
        
        switch (hour, streak) {
        case (22...23, _), (0...5, _):
            return "Working late? No pressure! Just 5 minutes of browsing can spark great ideas."
        case (_, 0):
            return "Ready to start a new discovery streak? Every journey begins with curiosity!"
        case (_, 1...6):
            return "Day \\(streak) of exploration! You're building something amazing."
        case (_, 7...):
            return "\\(streak) days of consistent discovery! Your dedication inspires others."
        default:
            return "A few minutes of exploration today could lead to tomorrow's funding!"
        }
    }
    
    // MARK: - Success Celebration Reminders
    
    func scheduleSuccessFollowUp(for achievement: Achievement) {
        guard notificationPermission == .authorized else { return }
        
        let followUpDate = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        
        let reminder = NotificationReminder(
            id: "success_\\(achievement.id)",
            date: followUpDate,
            title: "Still celebrating your win! 🎉",
            body: "How does it feel to have achieved \\(achievement.title)? Share your story with the community!",
            category: .successFollowUp,
            grant: nil,
            tone: .celebratory
        )
        
        scheduleNotification(reminder)
    }
    
    // MARK: - Weekly Check-in Reminders
    
    func scheduleWeeklyCheckIn(for user: UserProfile) {
        guard notificationPermission == .authorized else { return }
        
        let sunday = Calendar.current.nextDate(after: Date(), matching: DateComponents(weekday: 1, hour: 18), matchingPolicy: .nextTime)
        
        guard let checkInDate = sunday else { return }
        
        let reminder = NotificationReminder(
            id: "weekly_checkin",
            date: checkInDate,
            title: "Week in review 📊",
            body: getWeeklyReviewMessage(user: user),
            category: .weeklyReview,
            grant: nil,
            tone: .reflective
        )
        
        scheduleRecurringNotification(reminder, time: DateComponents(weekday: 1, hour: 18))
    }
    
    private func getWeeklyReviewMessage(user: UserProfile) -> String {
        let weeklyGrants = user.weeklyGrantsExplored
        
        switch weeklyGrants {
        case 0:
            return "This week was busy! When you're ready, new opportunities are waiting. No rush. 💜"
        case 1...3:
            return "You explored \\(weeklyGrants) grants this week. Every search teaches you something valuable!"
        case 4...7:
            return "Great week! \\(weeklyGrants) grants explored shows real dedication to your goals."
        default:
            return "Incredible week! \\(weeklyGrants) grants explored. You're becoming a grant discovery pro!"
        }
    }
    
    // MARK: - Motivation Boost Reminders
    
    func scheduleMotivationBoost(trigger: MotivationTrigger, user: UserProfile) {
        guard notificationPermission == .authorized else { return }
        
        let boostDate: Date
        
        switch trigger {
        case .applicationRejection:
            boostDate = Calendar.current.date(byAdding: .day, value: 3, to: Date()) ?? Date()
        case .longInactive:
            boostDate = Calendar.current.date(byAdding: .hour, value: 24, to: Date()) ?? Date()
        case .streakBroken:
            boostDate = Calendar.current.date(byAdding: .hour, value: 12, to: Date()) ?? Date()
        }
        
        let reminder = NotificationReminder(
            id: "motivation_\\(trigger.rawValue)_\\(UUID().uuidString)",
            date: boostDate,
            title: getMotivationTitle(trigger: trigger),
            body: getMotivationBody(trigger: trigger, user: user),
            category: .motivationBoost,
            grant: nil,
            tone: .supportive
        )
        
        scheduleNotification(reminder)
    }
    
    private func getMotivationTitle(trigger: MotivationTrigger) -> String {
        switch trigger {
        case .applicationRejection:
            return "You're brave for trying! 💪"
        case .longInactive:
            return "We missed you! 🌟"
        case .streakBroken:
            return "Ready for a fresh start? ✨"
        }
    }
    
    private func getMotivationBody(trigger: MotivationTrigger, user: UserProfile) -> String {
        switch trigger {
        case .applicationRejection:
            return "Every 'no' gets you closer to 'yes'. You've got this, \\(user.firstName)!"
        case .longInactive:
            return "No pressure! When you're ready, new grants are waiting to be discovered."
        case .streakBroken:
            return "Streaks are just numbers. Your dedication to your work is what really matters! 💜"
        }
    }
    
    // MARK: - Notification Scheduling
    
    private func scheduleNotification(_ reminder: NotificationReminder) {
        let content = UNMutableNotificationContent()
        content.title = reminder.title
        content.body = reminder.body
        content.sound = .default
        content.categoryIdentifier = reminder.category.rawValue
        
        // Add user info for handling taps
        content.userInfo = [
            "category": reminder.category.rawValue,
            "tone": reminder.tone.rawValue
        ]
        
        if let grant = reminder.grant {
            content.userInfo["grantId"] = grant.id.uuidString
        }
        
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: max(1, reminder.date.timeIntervalSinceNow),
            repeats: false
        )
        
        let request = UNNotificationRequest(
            identifier: reminder.id,
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule notification: \\(error)")
            }
        }
    }
    
    private func scheduleRecurringNotification(_ reminder: NotificationReminder, time: DateComponents) {
        let content = UNMutableNotificationContent()
        content.title = reminder.title
        content.body = reminder.body
        content.sound = .default
        content.categoryIdentifier = reminder.category.rawValue
        
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: time,
            repeats: true
        )
        
        let request = UNNotificationRequest(
            identifier: reminder.id,
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule recurring notification: \\(error)")
            }
        }
    }
    
    // MARK: - Notification Management
    
    func cancelNotification(id: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }
    
    func cancelAllGrantDeadlineReminders(for grant: Grant) {
        let identifiers = [
            "\\(grant.id)_2weeks",
            "\\(grant.id)_1week",
            "\\(grant.id)_3days",
            "\\(grant.id)_today"
        ]
        
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
    }
    
    func updateDailyReminderTime(_ time: DateComponents, for user: UserProfile) {
        cancelNotification(id: "daily_discovery")
        scheduleDailyDiscoveryReminder(for: user)
    }
    
    // MARK: - Smart Delivery
    
    func shouldSendNotification(_ reminder: NotificationReminder, user: UserProfile) -> Bool {
        // Respect user's quiet hours
        let hour = Calendar.current.component(.hour, from: Date())
        
        if user.quietHoursEnabled {
            let quietStart = user.quietHoursStart ?? 22
            let quietEnd = user.quietHoursEnd ?? 7
            
            if quietStart < quietEnd {
                if hour >= quietStart || hour < quietEnd { return false }
            } else {
                if hour >= quietStart && hour < quietEnd { return false }
            }
        }
        
        // Don't overwhelm with too many notifications
        if getRecentNotificationCount() > 3 { return false }
        
        // Respect notification preferences
        if !user.notificationSettings.contains(reminder.category) { return false }
        
        return true
    }
    
    private func getRecentNotificationCount() -> Int {
        // Count notifications sent in the last 24 hours
        // This would be implemented with local storage tracking
        return 0 // Placeholder
    }
}

// MARK: - Settings View

struct NotificationSettingsView: View {
    @StateObject private var notificationManager = GentleNotificationManager.shared
    @State private var user: UserProfile = UserProfile() // Would come from environment
    
    var body: some View {
        NavigationView {
            Form {
                // Permission status
                permissionSection
                
                // Notification types
                notificationTypesSection
                
                // Timing preferences
                timingSection
                
                // Quiet hours
                quietHoursSection
            }
            .navigationTitle("Gentle Reminders")
        }
    }
    
    private var permissionSection: some View {
        Section("Notification Permission") {
            HStack {
                VStack(alignment: .leading) {
                    Text("Status")
                        .font(.headline)
                    Text(permissionStatusText)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if notificationManager.notificationPermission != .authorized {
                    Button("Enable") {
                        Task {
                            await notificationManager.requestNotificationPermission()
                        }
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }
    
    private var permissionStatusText: String {
        switch notificationManager.notificationPermission {
        case .authorized: return "Enabled - You'll receive gentle reminders"
        case .denied: return "Disabled - Enable in Settings to get support"
        case .provisional: return "Quiet delivery - Notifications appear silently"
        default: return "Not set - Tap to enable encouraging reminders"
        }
    }
    
    private var notificationTypesSection: some View {
        Section("What would you like reminders about?") {
            ForEach(NotificationCategory.allCases, id: \.self) { category in
                HStack {
                    VStack(alignment: .leading) {
                        Text(category.displayName)
                            .font(.headline)
                        Text(category.description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Toggle("", isOn: Binding(
                        get: { user.notificationSettings.contains(category) },
                        set: { enabled in
                            if enabled {
                                user.notificationSettings.insert(category)
                            } else {
                                user.notificationSettings.remove(category)
                            }
                        }
                    ))
                }
            }
        }
    }
    
    private var timingSection: some View {
        Section("When would you like daily reminders?") {
            DatePicker(
                "Preferred time",
                selection: Binding(
                    get: { 
                        let components = user.preferredNotificationTime ?? DateComponents(hour: 19, minute: 0)
                        return Calendar.current.date(from: components) ?? Date()
                    },
                    set: { date in
                        let components = Calendar.current.dateComponents([.hour, .minute], from: date)
                        user.preferredNotificationTime = components
                    }
                ),
                displayedComponents: .hourAndMinute
            )
        }
    }
    
    private var quietHoursSection: some View {
        Section("Quiet Hours") {
            Toggle("Enable quiet hours", isOn: $user.quietHoursEnabled)
            
            if user.quietHoursEnabled {
                HStack {
                    Text("From")
                    Spacer()
                    Picker("Start", selection: Binding(
                        get: { user.quietHoursStart ?? 22 },
                        set: { user.quietHoursStart = $0 }
                    )) {
                        ForEach(0..<24, id: \.self) { hour in
                            Text("\\(hour):00").tag(hour)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(height: 50)
                }
                
                HStack {
                    Text("Until")
                    Spacer()
                    Picker("End", selection: Binding(
                        get: { user.quietHoursEnd ?? 7 },
                        set: { user.quietHoursEnd = $0 }
                    )) {
                        ForEach(0..<24, id: \.self) { hour in
                            Text("\\(hour):00").tag(hour)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(height: 50)
                }
            }
        } footer: {
            if user.quietHoursEnabled {
                Text("You won't receive notifications during these hours. We respect your rest time!")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
        }
    }
}

// MARK: - Data Models

struct NotificationReminder {
    let id: String
    let date: Date
    let title: String
    let body: String
    let category: NotificationCategory
    let grant: Grant?
    let tone: NotificationTone
}

enum NotificationCategory: String, CaseIterable {
    case deadlineReminder = "deadline"
    case dailyDiscovery = "daily"
    case successFollowUp = "success"
    case weeklyReview = "weekly"
    case motivationBoost = "motivation"
    
    var displayName: String {
        switch self {
        case .deadlineReminder: return "Grant Deadlines"
        case .dailyDiscovery: return "Daily Discovery"
        case .successFollowUp: return "Success Celebrations"
        case .weeklyReview: return "Weekly Check-ins"
        case .motivationBoost: return "Motivation Boosts"
        }
    }
    
    var description: String {
        switch self {
        case .deadlineReminder: return "Gentle reminders about upcoming grant deadlines"
        case .dailyDiscovery: return "Daily encouragement to explore new grants"
        case .successFollowUp: return "Celebration of your achievements"
        case .weeklyReview: return "Weekly progress and encouragement"
        case .motivationBoost: return "Support when you need it most"
        }
    }
}

enum NotificationTone: String {
    case gentle = "gentle"
    case encouraging = "encouraging"
    case motivating = "motivating"
    case supportive = "supportive"
    case friendly = "friendly"
    case celebratory = "celebratory"
    case reflective = "reflective"
}

enum MotivationTrigger: String {
    case applicationRejection = "rejection"
    case longInactive = "inactive"
    case streakBroken = "streak_broken"
}

// MARK: - User Profile Extensions

extension UserProfile {
    var notificationSettings: Set<NotificationCategory> {
        get {
            // Would be stored in UserDefaults or SwiftData
            return Set(NotificationCategory.allCases)
        }
        set {
            // Would save to UserDefaults or SwiftData
        }
    }
    
    var preferredNotificationTime: DateComponents? {
        get {
            // Would be stored in UserDefaults
            return DateComponents(hour: 19, minute: 0)
        }
        set {
            // Would save to UserDefaults
        }
    }
    
    var quietHoursEnabled: Bool {
        get { true } // Would be stored
        set { /* Would save */ }
    }
    
    var quietHoursStart: Int? {
        get { 22 } // Would be stored
        set { /* Would save */ }
    }
    
    var quietHoursEnd: Int? {
        get { 7 } // Would be stored
        set { /* Would save */ }
    }
}

// MARK: - Mock Models

struct UserProfile {
    let firstName: String = "Maria"
    let currentStreak: Int = 5
    let weeklyGrantsExplored: Int = 3
}

struct Grant {
    let id = UUID()
    let title: String = "STEM Education Grant"
    let deadline = Calendar.current.date(byAdding: .day, value: 14, to: Date()) ?? Date()
}

struct Achievement {
    let id = UUID()
    let title: String = "First Grant Found"
}

#Preview {
    NotificationSettingsView()
}