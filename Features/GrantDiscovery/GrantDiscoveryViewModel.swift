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
    
    func clearFilters() {
        filters = GrantFilters()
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
                description: "Supporting innovative educational programs that reach underserved youth in urban communities. Priority given to STEM initiatives and after-school programs.",
                applicationURL: "https://example.com/grant1",
                requirements: ["Project narrative", "Budget", "Board list", "Letters of support", "Evaluation plan"],
                matchScore: 0.85,
                tags: ["Education", "Youth", "Urban", "Innovation", "STEM"],
                isFavorite: true,
                status: .inProgress
            ),
            Grant(
                title: "Green Communities Grant",
                organization: "Environmental Progress Fund",
                amount: GrantAmount(min: 5000, max: 15000, average: 10000),
                deadline: Date().addingTimeInterval(45 * 24 * 60 * 60),
                category: .environment,
                eligibility: ["Environmental nonprofits", "Community organizations", "Must operate in designated green zones"],
                description: "Funding local environmental projects that promote sustainability and community engagement. Focus on urban gardening, renewable energy, and waste reduction initiatives.",
                applicationURL: "https://example.com/grant2",
                requirements: ["Environmental impact statement", "Community support letters", "Sustainability plan"],
                matchScore: 0.72,
                tags: ["Environment", "Sustainability", "Community", "Urban Gardening"]
            ),
            Grant(
                title: "Arts for All Program",
                organization: "National Arts Council",
                amount: GrantAmount(min: 2500, max: 10000, average: 6000),
                deadline: Date().addingTimeInterval(60 * 24 * 60 * 60),
                category: .arts,
                eligibility: ["Arts organizations", "Individual artists", "Schools", "Community centers"],
                description: "Supporting arts programs that increase access to cultural experiences for all community members. Special emphasis on underrepresented artists and inclusive programming.",
                applicationURL: "https://example.com/grant3",
                requirements: ["Artist statement", "Work samples", "Community impact plan", "Diversity statement"],
                matchScore: 0.68,
                tags: ["Arts", "Culture", "Accessibility", "Community", "Diversity"]
            ),
            Grant(
                title: "Healthcare Innovation Fund",
                organization: "Better Health Foundation",
                amount: GrantAmount(min: 50000, max: 150000, average: 100000),
                deadline: Date().addingTimeInterval(15 * 24 * 60 * 60),
                category: .health,
                eligibility: ["Healthcare nonprofits", "Hospitals", "Community health centers", "Mental health organizations"],
                description: "Advancing healthcare delivery through innovative programs and technology. Priority areas include mental health, preventive care, and health equity initiatives.",
                applicationURL: "https://example.com/grant4",
                requirements: ["Clinical impact assessment", "Budget narrative", "IRB approval if applicable", "Partnership agreements"],
                matchScore: 0.91,
                tags: ["Healthcare", "Innovation", "Mental Health", "Health Equity"],
                isFavorite: true,
                status: .draft
            ),
            Grant(
                title: "Tech for Good Initiative",
                organization: "Digital Impact Alliance",
                amount: GrantAmount(min: 20000, max: 75000, average: 45000),
                deadline: Date().addingTimeInterval(21 * 24 * 60 * 60),
                category: .technology,
                eligibility: ["Nonprofits with tech programs", "Educational institutions", "Social enterprises"],
                description: "Supporting organizations using technology to solve social challenges. Focus on digital literacy, accessibility tools, and community tech solutions.",
                applicationURL: "https://example.com/grant5",
                requirements: ["Technical specifications", "Implementation timeline", "User impact metrics", "Security plan"],
                matchScore: 0.78,
                tags: ["Technology", "Digital Literacy", "Social Impact", "Innovation"]
            ),
            Grant(
                title: "Youth Sports and Recreation Grant",
                organization: "Active Communities Foundation",
                amount: GrantAmount(min: 3000, max: 12000, average: 7500),
                deadline: Date().addingTimeInterval(35 * 24 * 60 * 60),
                category: .youthPrograms,
                eligibility: ["Youth organizations", "Schools", "Recreation centers", "After-school programs"],
                description: "Promoting physical activity and team sports for youth aged 6-18. Equipment purchases, program development, and coaching support eligible.",
                applicationURL: "https://example.com/grant6",
                requirements: ["Program description", "Youth served demographics", "Safety protocols", "Coach certifications"],
                matchScore: 0.82,
                tags: ["Youth", "Sports", "Recreation", "Health", "Community"],
                status: .notStarted
            ),
            Grant(
                title: "Senior Services Enhancement Program",
                organization: "Golden Years Trust",
                amount: GrantAmount(min: 8000, max: 30000, average: 18000),
                deadline: Date().addingTimeInterval(52 * 24 * 60 * 60),
                category: .seniorServices,
                eligibility: ["Senior centers", "Healthcare providers", "Nonprofits serving elderly", "Adult day programs"],
                description: "Improving quality of life for seniors through enhanced services, social programs, and health initiatives. Technology adoption for seniors encouraged.",
                applicationURL: "https://example.com/grant7",
                requirements: ["Service delivery plan", "Senior impact assessment", "Accessibility compliance", "Staff qualifications"],
                matchScore: 0.65,
                tags: ["Seniors", "Healthcare", "Social Services", "Aging", "Community"]
            ),
            Grant(
                title: "Veterans Support Initiative",
                organization: "Heroes Foundation",
                amount: GrantAmount(min: 15000, max: 50000, average: 32000),
                deadline: Date().addingTimeInterval(40 * 24 * 60 * 60),
                category: .veterans,
                eligibility: ["Veterans organizations", "VA-affiliated programs", "Nonprofits serving veterans"],
                description: "Comprehensive support for veterans including mental health services, job training, housing assistance, and family support programs.",
                applicationURL: "https://example.com/grant8",
                requirements: ["Veteran demographics", "Service delivery model", "Partnership documentation", "Outcome metrics"],
                matchScore: 0.88,
                tags: ["Veterans", "Mental Health", "Employment", "Housing", "Family Support"],
                isFavorite: true
            ),
            Grant(
                title: "Affordable Housing Development Fund",
                organization: "Housing Trust Initiative",
                amount: GrantAmount(min: 100000, max: 500000, average: 250000),
                deadline: Date().addingTimeInterval(90 * 24 * 60 * 60),
                category: .housing,
                eligibility: ["Housing nonprofits", "Community development corporations", "Land trusts"],
                description: "Supporting affordable housing development and preservation. Includes new construction, rehabilitation, and tenant services.",
                applicationURL: "https://example.com/grant9",
                requirements: ["Development plan", "Financial projections", "Environmental assessment", "Community support documentation"],
                matchScore: 0.75,
                tags: ["Housing", "Affordable Housing", "Community Development", "Real Estate"]
            ),
            Grant(
                title: "Emergency Food Security Grant",
                organization: "Hunger Relief Network",
                amount: GrantAmount(min: 5000, max: 20000, average: 12000),
                deadline: Date().addingTimeInterval(7 * 24 * 60 * 60),
                category: .socialServices,
                eligibility: ["Food banks", "Pantries", "Soup kitchens", "Meal delivery programs"],
                description: "Rapid response funding for food security programs. Supporting food purchase, storage, and distribution to vulnerable populations.",
                applicationURL: "https://example.com/grant10",
                requirements: ["Distribution plan", "Client demographics", "Food safety certification", "Partner network"],
                matchScore: 0.94,
                tags: ["Food Security", "Emergency Relief", "Social Services", "Hunger"],
                status: .readyToSubmit
            ),
            Grant(
                title: "Community Arts Festival Grant",
                organization: "Cultural Alliance",
                amount: GrantAmount(min: 1000, max: 5000, average: 3000),
                deadline: Date().addingTimeInterval(25 * 24 * 60 * 60),
                category: .arts,
                eligibility: ["Arts organizations", "Community groups", "Municipalities", "Event organizers"],
                description: "Supporting community arts festivals and cultural events that bring communities together and celebrate local artists.",
                applicationURL: "https://example.com/grant11",
                requirements: ["Event plan", "Artist roster", "Marketing plan", "Safety protocols"],
                matchScore: 0.70,
                tags: ["Arts", "Festival", "Community Events", "Culture", "Local Artists"]
            ),
            Grant(
                title: "STEM Education Equipment Grant",
                organization: "Science Forward Foundation",
                amount: GrantAmount(min: 2000, max: 8000, average: 5000),
                deadline: Date().addingTimeInterval(18 * 24 * 60 * 60),
                category: .education,
                eligibility: ["K-12 schools", "After-school programs", "STEM nonprofits", "Libraries"],
                description: "Providing equipment and materials for hands-on STEM education. Robotics kits, lab equipment, and maker space tools eligible.",
                applicationURL: "https://example.com/grant12",
                requirements: ["Equipment list", "Curriculum integration plan", "Student demographics", "Teacher training plan"],
                matchScore: 0.86,
                tags: ["STEM", "Education", "Equipment", "Technology", "Science"]
            ),
            Grant(
                title: "Climate Action Community Grant",
                organization: "Green Future Fund",
                amount: GrantAmount(min: 10000, max: 40000, average: 25000),
                deadline: Date().addingTimeInterval(55 * 24 * 60 * 60),
                category: .environment,
                eligibility: ["Environmental groups", "Schools", "Community organizations", "Local governments"],
                description: "Supporting community-led climate action projects including renewable energy, tree planting, and climate education initiatives.",
                applicationURL: "https://example.com/grant13",
                requirements: ["Climate impact assessment", "Community engagement plan", "Measurement framework", "Sustainability plan"],
                matchScore: 0.79,
                tags: ["Climate", "Environment", "Renewable Energy", "Sustainability", "Community Action"]
            ),
            Grant(
                title: "Mental Health Awareness Program",
                organization: "Mind Matters Foundation",
                amount: GrantAmount(min: 15000, max: 60000, average: 35000),
                deadline: Date().addingTimeInterval(28 * 24 * 60 * 60),
                category: .health,
                eligibility: ["Mental health organizations", "Schools", "Community centers", "Healthcare providers"],
                description: "Expanding mental health awareness, reducing stigma, and improving access to mental health services in underserved communities.",
                applicationURL: "https://example.com/grant14",
                requirements: ["Program outline", "Outreach strategy", "Evaluation metrics", "Professional credentials"],
                matchScore: 0.83,
                tags: ["Mental Health", "Healthcare", "Awareness", "Community Health", "Wellness"]
            ),
            Grant(
                title: "Small Business Nonprofit Partnership",
                organization: "Economic Development Alliance",
                amount: GrantAmount(min: 5000, max: 25000, average: 15000),
                deadline: Date().addingTimeInterval(42 * 24 * 60 * 60),
                category: .community,
                eligibility: ["Nonprofits with economic development programs", "Business associations", "Workforce development organizations"],
                description: "Fostering partnerships between nonprofits and small businesses to strengthen local economies and create job opportunities.",
                applicationURL: "https://example.com/grant15",
                requirements: ["Partnership agreements", "Economic impact projection", "Job creation metrics", "Training curriculum"],
                matchScore: 0.71,
                tags: ["Economic Development", "Small Business", "Jobs", "Partnership", "Community"]
            )
        ]
    }
}