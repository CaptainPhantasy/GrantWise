import Foundation
import SwiftUI

@MainActor
class GrantDiscoveryViewModel: ObservableObject {
    @Published var grants: [Grant] = []
    @Published var isLoading = false
    @Published var searchText = ""
    @Published var filters = GrantFilters()
    @Published var sortOption: SortOption = .deadline
    var activeFiltersCount: Int {
        filters.activeCount
    }
    
    func loadGrants() async {
        isLoading = true
        
        await MainActor.run {
            grants = Grant.sampleGrants
            isLoading = false
        }
    }
    
    func toggleFavorite(_ grant: Grant) {
        if let index = grants.firstIndex(where: { $0.id == grant.id }) {
            grants[index].isFavorite.toggle()
        }
    }
    
    func filteredAndSortedGrants(searchText: String) -> [Grant] {
        var filtered = grants
        
        if !searchText.isEmpty {
            filtered = filtered.filter { grant in
                grant.title.localizedCaseInsensitiveContains(searchText) ||
                grant.organization.localizedCaseInsensitiveContains(searchText) ||
                grant.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        filtered = filters.apply(to: filtered)
        
        switch sortOption {
        case .deadline:
            filtered.sort { $0.deadline < $1.deadline }
        case .amount:
            filtered.sort { $0.amount.max > $1.amount.max }
        case .matchScore:
            filtered.sort { ($0.matchScore ?? 0) > ($1.matchScore ?? 0) }
        case .newest:
            filtered.sort { $0.id.uuidString > $1.id.uuidString }
        }
        
        return filtered
    }
}

struct GrantFilters {
    var categories: Set<GrantCategory> = []
    var minAmount: Double?
    var maxAmount: Double?
    var deadlineRange: ClosedRange<Date>?
    var onlyFavorites = false
    var minimumMatchScore: Double?
    
    var activeCount: Int {
        var count = 0
        if !categories.isEmpty { count += 1 }
        if minAmount != nil || maxAmount != nil { count += 1 }
        if deadlineRange != nil { count += 1 }
        if onlyFavorites { count += 1 }
        if minimumMatchScore != nil { count += 1 }
        return count
    }
    
    func apply(to grants: [Grant]) -> [Grant] {
        grants.filter { grant in
            if !categories.isEmpty && !categories.contains(grant.category) {
                return false
            }
            
            if let min = minAmount, grant.amount.max < min {
                return false
            }
            
            if let max = maxAmount, grant.amount.min > max {
                return false
            }
            
            if let range = deadlineRange, !range.contains(grant.deadline) {
                return false
            }
            
            if onlyFavorites && !grant.isFavorite {
                return false
            }
            
            if let minScore = minimumMatchScore, (grant.matchScore ?? 0) < minScore {
                return false
            }
            
            return true
        }
    }
}

struct FilterView: View {
    @Binding var filters: GrantFilters
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Categories") {
                    ForEach(GrantCategory.allCases, id: \.self) { category in
                        Toggle(isOn: Binding(
                            get: { filters.categories.contains(category) },
                            set: { isOn in
                                if isOn {
                                    filters.categories.insert(category)
                                } else {
                                    filters.categories.remove(category)
                                }
                            }
                        )) {
                            Label(category.rawValue, systemImage: category.icon)
                        }
                    }
                }
                
                Section("Grant Amount") {
                    HStack {
                        Text("Minimum")
                        Spacer()
                        TextField("Min", value: $filters.minAmount, format: .currency(code: "USD"))
                            .multilineTextAlignment(.trailing)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 120)
                    }
                    
                    HStack {
                        Text("Maximum")
                        Spacer()
                        TextField("Max", value: $filters.maxAmount, format: .currency(code: "USD"))
                            .multilineTextAlignment(.trailing)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 120)
                    }
                }
                
                Section("Other Filters") {
                    Toggle("Favorites Only", isOn: $filters.onlyFavorites)
                    
                    HStack {
                        Text("Min Match Score")
                        Spacer()
                        Picker("", selection: Binding(
                            get: { filters.minimumMatchScore ?? 0 },
                            set: { filters.minimumMatchScore = $0 > 0 ? $0 : nil }
                        )) {
                            Text("Any").tag(0.0)
                            Text("50%+").tag(0.5)
                            Text("70%+").tag(0.7)
                            Text("90%+").tag(0.9)
                        }
                        .pickerStyle(.segmented)
                    }
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Clear") {
                        filters = GrantFilters()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

extension Grant {
    static var sampleGrants: [Grant] {
        [
            Grant(
                title: "Community Education Initiative",
                organization: "The Smith Foundation",
                amount: GrantAmount(min: 10000, max: 25000, average: 17500),
                deadline: Date().addingTimeInterval(30 * 24 * 60 * 60),
                category: .education,
                eligibility: ["501(c)(3) organizations", "Educational focus", "Serving underserved communities"],
                description: "Supporting innovative educational programs that reach underserved youth in urban communities.",
                applicationURL: "https://example.com/grant1",
                requirements: ["Project narrative", "Budget", "Board list"],
                matchScore: 0.85,
                tags: ["Education", "Youth", "Urban", "Innovation"]
            ),
            Grant(
                title: "Green Communities Grant",
                organization: "Environmental Progress Fund",
                amount: GrantAmount(min: 5000, max: 15000, average: 10000),
                deadline: Date().addingTimeInterval(45 * 24 * 60 * 60),
                category: .environment,
                eligibility: ["Environmental nonprofits", "Community organizations"],
                description: "Funding local environmental projects that promote sustainability and community engagement.",
                applicationURL: "https://example.com/grant2",
                requirements: ["Environmental impact statement", "Community support letters"],
                matchScore: 0.72,
                tags: ["Environment", "Sustainability", "Community"]
            ),
            Grant(
                title: "Arts for All Program",
                organization: "National Arts Council",
                amount: GrantAmount(min: 2500, max: 10000, average: 6000),
                deadline: Date().addingTimeInterval(60 * 24 * 60 * 60),
                category: .arts,
                eligibility: ["Arts organizations", "Individual artists", "Schools"],
                description: "Supporting arts programs that increase access to cultural experiences for all community members.",
                applicationURL: "https://example.com/grant3",
                requirements: ["Artist statement", "Work samples", "Community impact plan"],
                matchScore: 0.68,
                tags: ["Arts", "Culture", "Accessibility", "Community"]
            )
        ]
    }
}