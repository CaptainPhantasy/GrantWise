import SwiftUI

struct TimelineView: View {
    @State private var selectedFilter = TimelineFilter.all
    @State private var deadlines: [Deadline] = Deadline.sampleDeadlines
    @State private var isLoading = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                if filteredDeadlines.isEmpty && !isLoading {
                    TimelineEmptyState(selectedFilter: selectedFilter)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            TimelineFilterBar(selectedFilter: $selectedFilter)
                                .padding(.horizontal, 16)
                            
                            LazyVStack(spacing: 12) {
                                ForEach(filteredDeadlines) { deadline in
                                    TimelineCard(deadline: deadline)
                                        .padding(.horizontal, 16)
                                        .transition(.asymmetric(
                                            insertion: .scale.combined(with: .opacity).combined(with: .move(edge: .leading)),
                                            removal: .opacity
                                        ))
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    .refreshable {
                        await loadDeadlines()
                    }
                }
                
                if isLoading {
                    LoadingOverlayView(message: "Loading timeline...")
                }
            }
            .navigationTitle("Timeline")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Calendar View") { }
                        Button("Add Deadline") { }
                        Divider()
                        Button("Export Timeline") { }
                    } label: {
                        Label("More", systemImage: "ellipsis.circle")
                    }
                }
            }
            .task {
                await loadDeadlines()
            }
        }
    }
    
    private var filteredDeadlines: [Deadline] {
        let filtered: [Deadline]
        
        switch selectedFilter {
        case .all:
            filtered = deadlines
        case .thisWeek:
            filtered = deadlines.filter { Calendar.current.isDate($0.date, equalTo: Date(), toGranularity: .weekOfYear) }
        case .thisMonth:
            filtered = deadlines.filter { Calendar.current.isDate($0.date, equalTo: Date(), toGranularity: .month) }
        case .upcoming:
            filtered = deadlines.filter { $0.date > Date() }
        }
        
        return filtered.sorted { $0.date < $1.date }
    }
    
    private func loadDeadlines() async {
        isLoading = true
        defer { isLoading = false }
        
        // Simulate loading
        try? await Task.sleep(nanoseconds: 500_000_000)
        
        // In real app, load from data source
        deadlines = Deadline.sampleDeadlines
    }
}

struct TimelineCard: View {
    let deadline: Deadline
    
    var body: some View {
        HStack(spacing: 16) {
            // Date badge with enhanced styling
            VStack(spacing: 2) {
                Text(deadline.date.formatted(.dateTime.day()))
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(deadline.color)
                
                Text(deadline.date.formatted(.dateTime.month(.abbreviated)))
                    .font(.caption)
                    .textCase(.uppercase)
                    .foregroundColor(deadline.color.opacity(0.8))
                    .fontWeight(.semibold)
            }
            .frame(width: 64, height: 64)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(deadline.color.opacity(0.15))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(deadline.color.opacity(0.3), lineWidth: 1)
                    )
            )
            
            VStack(alignment: .leading, spacing: 6) {
                Text(deadline.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(2)
                
                Text(deadline.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                HStack(spacing: 12) {
                    Label(deadline.type.rawValue, systemImage: deadline.type.icon)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(deadline.color.opacity(0.1))
                        .foregroundColor(deadline.color)
                        .cornerRadius(8)
                    
                    Spacer()
                    
                    Text(deadline.daysUntilString)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary.opacity(0.6))
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color(.systemGray6), lineWidth: 0.5)
        )
    }
}

struct TimelineEmptyState: View {
    let selectedFilter: TimelineFilter
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "calendar.badge.clock")
                .font(.system(size: 64, weight: .light))
                .foregroundStyle(.secondary.opacity(0.6))
                .symbolEffect(.pulse.byLayer, options: .repeating)
            
            VStack(spacing: 8) {
                Text(emptyStateTitle)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(emptyStateMessage)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Button("Add Your First Deadline") {
                // Add deadline action
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding(40)
    }
    
    private var emptyStateTitle: String {
        switch selectedFilter {
        case .all: return "No Deadlines Yet"
        case .thisWeek: return "Nothing Due This Week"
        case .thisMonth: return "Clear Month Ahead"
        case .upcoming: return "All Caught Up!"
        }
    }
    
    private var emptyStateMessage: String {
        switch selectedFilter {
        case .all: return "Stay on top of your grant deadlines by adding important dates to your timeline."
        case .thisWeek: return "You have a clear week ahead. Great job staying organized!"
        case .thisMonth: return "No deadlines this month. Perfect time to plan ahead."
        case .upcoming: return "All your upcoming deadlines are handled. Time to focus on new opportunities."
        }
    }
}


struct TimelineFilterBar: View {
    @Binding var selectedFilter: TimelineFilter
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(TimelineFilter.allCases, id: \.self) { filter in
                    FilterChip(
                        title: filter.rawValue,
                        isSelected: selectedFilter == filter,
                        action: { selectedFilter = filter }
                    )
                }
            }
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .medium)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isSelected ? Color.accentColor : Color(.systemGray6))
                        .shadow(color: isSelected ? Color.accentColor.opacity(0.3) : Color.clear, radius: 4, x: 0, y: 2)
                )
                .foregroundColor(isSelected ? .white : .primary)
                .scaleEffect(isSelected ? 1.05 : 1.0)
                .animation(.easeInOut(duration: 0.2), value: isSelected)
        }
        .buttonStyle(.plain)
    }
}

enum TimelineFilter: String, CaseIterable {
    case all = "All"
    case thisWeek = "This Week"
    case thisMonth = "This Month"
    case upcoming = "Upcoming"
}

struct Deadline: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let date: Date
    let type: DeadlineType
    
    var color: Color {
        switch type {
        case .submission: return .red
        case .draft: return .orange
        case .review: return .blue
        case .meeting: return .purple
        }
    }
    
    var daysUntilString: String {
        let days = Calendar.current.dateComponents([.day], from: Date(), to: date).day ?? 0
        if days == 0 {
            return "Today"
        } else if days == 1 {
            return "Tomorrow"
        } else if days > 0 {
            return "\(days) days left"
        } else {
            return "\(-days) days overdue"
        }
    }
    
    static var sampleDeadlines: [Deadline] {
        [
            Deadline(
                title: "Education Grant Final Submission",
                description: "Submit to Smith Foundation",
                date: Date().addingTimeInterval(7 * 24 * 60 * 60),
                type: .submission
            ),
            Deadline(
                title: "Budget Review Meeting",
                description: "Team review of grant budget",
                date: Date().addingTimeInterval(3 * 24 * 60 * 60),
                type: .meeting
            ),
            Deadline(
                title: "Environmental Grant Draft",
                description: "Complete first draft",
                date: Date().addingTimeInterval(14 * 24 * 60 * 60),
                type: .draft
            ),
            Deadline(
                title: "Community Health Program Review",
                description: "Internal team review session",
                date: Date().addingTimeInterval(21 * 24 * 60 * 60),
                type: .review
            ),
            Deadline(
                title: "Arts Council Grant Application",
                description: "Submit final application materials",
                date: Date().addingTimeInterval(28 * 24 * 60 * 60),
                type: .submission
            )
        ]
    }
}

enum DeadlineType: String {
    case submission = "Submission"
    case draft = "Draft Due"
    case review = "Review"
    case meeting = "Meeting"
    
    var icon: String {
        switch self {
        case .submission: return "paperplane"
        case .draft: return "doc.text"
        case .review: return "eye"
        case .meeting: return "person.3"
        }
    }
}