import SwiftUI

struct GrantDiscoveryView: View {
    @StateObject private var viewModel = GrantDiscoveryViewModel()
    @State private var searchText = ""
    @State private var showFilters = false
    @State private var selectedGrant: Grant?
    
    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.grants.isEmpty && !viewModel.isLoading {
                    EmptyStateView()
                } else {
                    GrantListView(
                        grants: filteredGrants,
                        selectedGrant: $selectedGrant,
                        onFavorite: viewModel.toggleFavorite,
                        onRefresh: viewModel.loadGrants
                    )
                }
                
                if viewModel.isLoading {
                    ProgressView("Finding grants for you...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.black.opacity(0.3))
                }
            }
            .navigationTitle("Discover Grants")
            .searchable(text: $searchText, prompt: "Search grants...")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showFilters = true }) {
                        Label("Filters", systemImage: "line.3.horizontal.decrease.circle")
                            .symbolRenderingMode(.hierarchical)
                    }
                    .badge(viewModel.activeFiltersCount)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        ForEach(SortOption.allCases, id: \.self) { option in
                            Button(action: { viewModel.sortOption = option }) {
                                Label(option.rawValue, systemImage: option.icon)
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down")
                    }
                }
            }
            .sheet(isPresented: $showFilters) {
                FilterView(filters: $viewModel.filters)
            }
            .sheet(item: $selectedGrant) { grant in
                GrantDetailView(grant: grant)
            }
            .task {
                await viewModel.loadGrants()
            }
        }
    }
    
    private var filteredGrants: [Grant] {
        viewModel.filteredAndSortedGrants(searchText: searchText)
    }
}

struct GrantListView: View {
    let grants: [Grant]
    @Binding var selectedGrant: Grant?
    let onFavorite: (Grant) -> Void
    let onRefresh: () async -> Void
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(grants) { grant in
                    GrantCard(
                        grant: grant,
                        onTap: { selectedGrant = grant },
                        onFavorite: { onFavorite(grant) }
                    )
                    .transition(.asymmetric(
                        insertion: .scale.combined(with: .opacity),
                        removal: .opacity
                    ))
                }
            }
            .padding()
        }
        .refreshable {
            await onRefresh()
        }
    }
}

struct GrantCard: View {
    let grant: Grant
    let onTap: () -> Void
    let onFavorite: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(grant.title)
                        .font(.headline)
                        .lineLimit(2)
                    
                    Text(grant.organization)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(action: onFavorite) {
                    Image(systemName: grant.isFavorite ? "heart.fill" : "heart")
                        .foregroundColor(grant.isFavorite ? .red : .gray)
                }
                .buttonStyle(.plain)
            }
            
            HStack {
                Label(grant.category.rawValue, systemImage: grant.category.icon)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.accentColor.opacity(0.1))
                    .cornerRadius(6)
                
                Spacer()
                
                Text(grant.amount.displayString)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.green)
            }
            
            HStack {
                Label("\(daysUntilDeadline(grant.deadline)) days left", systemImage: "calendar")
                    .font(.caption)
                    .foregroundColor(deadlineColor(for: grant.deadline))
                
                Spacer()
                
                if let matchScore = grant.matchScore {
                    MatchScoreBadge(score: matchScore)
                }
            }
            
            if !grant.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(grant.tags, id: \.self) { tag in
                            Text(tag)
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.gray.opacity(0.2))
                                .cornerRadius(4)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        .onTapGesture(perform: onTap)
    }
    
    private func daysUntilDeadline(_ deadline: Date) -> Int {
        Calendar.current.dateComponents([.day], from: Date(), to: deadline).day ?? 0
    }
    
    private func deadlineColor(for deadline: Date) -> Color {
        let days = daysUntilDeadline(deadline)
        if days <= 7 { return .red }
        if days <= 30 { return .orange }
        return .green
    }
}

struct MatchScoreBadge: View {
    let score: Double
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .font(.caption2)
            Text("\(Int(score * 100))% match")
                .font(.caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(matchColor.opacity(0.2))
        .foregroundColor(matchColor)
        .cornerRadius(6)
    }
    
    private var matchColor: Color {
        if score >= 0.8 { return .green }
        if score >= 0.6 { return .orange }
        return .gray
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "magnifyingglass.circle")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Grants Found")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Try adjusting your filters or search criteria")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

enum SortOption: String, CaseIterable {
    case deadline = "Deadline"
    case amount = "Amount"
    case matchScore = "Best Match"
    case newest = "Newest"
    
    var icon: String {
        switch self {
        case .deadline: return "calendar"
        case .amount: return "dollarsign.circle"
        case .matchScore: return "star"
        case .newest: return "clock"
        }
    }
}