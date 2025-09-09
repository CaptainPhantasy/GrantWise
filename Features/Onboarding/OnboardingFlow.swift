import SwiftUI

struct OnboardingFlow: View {
    @State private var currentPage = 0
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        TabView(selection: $currentPage) {
            WelcomeView()
                .tag(0)
            
            OrganizationSetupView()
                .tag(1)
            
            GrantPreferencesView()
                .tag(2)
            
            GetStartedView(onComplete: {
                appState.completeOnboarding()
            })
                .tag(3)
        }
        .tabViewStyle(.page)
        .indexViewStyle(.page(backgroundDisplayMode: .always))
    }
}

struct WelcomeView: View {
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "sparkles")
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.purple, .blue],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            VStack(spacing: 12) {
                Text("Welcome to GrantWise")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Your AI-powered grant writing assistant")
                    .font(.title3)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            VStack(alignment: .leading, spacing: 20) {
                FeatureRow(
                    icon: "magnifyingglass",
                    title: "Discover Grants",
                    description: "Find perfect funding opportunities"
                )
                
                FeatureRow(
                    icon: "sparkles",
                    title: "AI Writing Assistant",
                    description: "Generate compelling proposals instantly"
                )
                
                FeatureRow(
                    icon: "checkmark.shield",
                    title: "Compliance Checker",
                    description: "47-point review ensures success"
                )
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(16)
            
            Spacer()
            
            Text("Swipe to continue")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
    }
}

struct OrganizationSetupView: View {
    @State private var organizationName = ""
    @State private var organizationType = OrganizationType.nonprofit
    @State private var yearsActive = 0
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            VStack(spacing: 12) {
                Text("Tell us about your organization")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("This helps us find the best grants for you")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
            
            VStack(spacing: 20) {
                TextField("Organization Name", text: $organizationName)
                    .textFieldStyle(.roundedBorder)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Organization Type")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Picker("Type", selection: $organizationType) {
                        ForEach(OrganizationType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Years Active: \(yearsActive)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Slider(value: Binding(
                        get: { Double(yearsActive) },
                        set: { yearsActive = Int($0) }
                    ), in: 0...50, step: 1)
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(16)
            
            Spacer()
        }
        .padding()
    }
}

struct GrantPreferencesView: View {
    @State private var selectedCategories: Set<GrantCategory> = []
    @State private var minAmount: Double = 5000
    @State private var maxAmount: Double = 50000
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            VStack(spacing: 12) {
                Text("Your Grant Preferences")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("We'll prioritize grants that match these criteria")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            VStack(alignment: .leading, spacing: 20) {
                Text("Interested Categories")
                    .font(.headline)
                
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 12) {
                    ForEach(GrantCategory.allCases, id: \.self) { category in
                        CategoryToggle(
                            category: category,
                            isSelected: selectedCategories.contains(category),
                            onToggle: {
                                if selectedCategories.contains(category) {
                                    selectedCategories.remove(category)
                                } else {
                                    selectedCategories.insert(category)
                                }
                            }
                        )
                    }
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Grant Amount Range")
                        .font(.headline)
                    
                    Text("$\(Int(minAmount)) - $\(Int(maxAmount))")
                        .font(.title3)
                        .fontWeight(.semibold)
                    
                    RangeSlider(minValue: $minAmount, maxValue: $maxAmount)
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(16)
            
            Spacer()
        }
        .padding()
    }
}

struct GetStartedView: View {
    let onComplete: () -> Void
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.green)
            
            VStack(spacing: 12) {
                Text("You're all set!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Let's find your first grant opportunity")
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: onComplete) {
                Text("Get Started")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
        }
        .padding()
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.accentColor)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

struct CategoryToggle: View {
    let category: GrantCategory
    let isSelected: Bool
    let onToggle: () -> Void
    
    var body: some View {
        Button(action: onToggle) {
            VStack(spacing: 8) {
                Image(systemName: category.icon)
                    .font(.title2)
                
                Text(category.rawValue)
                    .font(.caption)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isSelected ? Color.accentColor.opacity(0.2) : Color(.tertiarySystemBackground))
            .foregroundColor(isSelected ? .accentColor : .primary)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

struct RangeSlider: View {
    @Binding var minValue: Double
    @Binding var maxValue: Double
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 4)
                
                Rectangle()
                    .fill(Color.accentColor)
                    .frame(
                        width: (maxValue - minValue) / 100000 * geometry.size.width,
                        height: 4
                    )
                    .offset(x: minValue / 100000 * geometry.size.width)
                
                HStack(spacing: 0) {
                    Circle()
                        .fill(Color.accentColor)
                        .frame(width: 20, height: 20)
                        .offset(x: (minValue / 100000) * geometry.size.width - 10)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    let newValue = min(max(0, Double(value.location.x / geometry.size.width) * 100000), maxValue - 1000)
                                    minValue = newValue
                                }
                        )
                    
                    Circle()
                        .fill(Color.accentColor)
                        .frame(width: 20, height: 20)
                        .offset(x: (maxValue / 100000) * geometry.size.width - 10)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    let newValue = min(max(minValue + 1000, Double(value.location.x / geometry.size.width) * 100000), 100000)
                                    maxValue = newValue
                                }
                        )
                }
            }
        }
        .frame(height: 20)
    }
}