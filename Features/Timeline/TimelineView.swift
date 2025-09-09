import SwiftUI

struct TimelineView: View {
    @State private var selectedFilter = TimelineFilter.all
    @State private var deadlines: [Deadline] = Deadline.sampleDeadlines
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    TimelineFilterBar(selectedFilter: $selectedFilter)
                        .padding(.horizontal)
                    
                    ForEach(filteredDeadlines) { deadline in
                        TimelineCard(deadline: deadline)
                            .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Timeline")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {}) {
                        Label("Calendar", systemImage: "calendar")
                    }
                }
            }
        }
    }
    
    private var filteredDeadlines: [Deadline] {
        switch selectedFilter {
        case .all:
            return deadlines
        case .thisWeek:
            return deadlines.filter { Calendar.current.isDate($0.date, equalTo: Date(), toGranularity: .weekOfYear) }
        case .thisMonth:
            return deadlines.filter { Calendar.current.isDate($0.date, equalTo: Date(), toGranularity: .month) }
        case .upcoming:
            return deadlines.filter { $0.date > Date() }
        }
    }
}

struct TimelineCard: View {
    let deadline: Deadline
    
    var body: some View {
        HStack(spacing: 16) {
            VStack {
                Text(deadline.date.formatted(.dateTime.day()))
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(deadline.date.formatted(.dateTime.month(.abbreviated)))
                    .font(.caption)
                    .textCase(.uppercase)
            }
            .frame(width: 60)
            .padding(.vertical, 8)
            .background(deadline.color.opacity(0.2))
            .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(deadline.title)
                    .font(.headline)
                
                Text(deadline.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Label(deadline.type.rawValue, systemImage: deadline.type.icon)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(deadline.color.opacity(0.1))
                    .foregroundColor(deadline.color)
                    .cornerRadius(6)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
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
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.accentColor : Color(.systemGray5))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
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