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
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.secondarySystemBackground))
                    .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
            )
            
            Spacer()
            
            // Progress indicator
            HStack(spacing: 8) {
                ForEach(0..<4) { index in
                    Circle()
                        .fill(index == 0 ? Color.accentColor : Color(.systemGray4))
                        .frame(width: 8, height: 8)
                }
            }
            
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
    @State private var showingTypePicker = false
    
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
                    .multilineTextAlignment(.center)
            }
            
            VStack(spacing: 20) {
                // Organization Name Field
                VStack(alignment: .leading, spacing: 8) {
                    Text("Organization Name")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    TextField("Enter your organization name", text: $organizationName)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.words)
                }
                
                // Organization Type Dropdown
                VStack(alignment: .leading, spacing: 8) {
                    Text("Organization Type")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    Menu {
                        ForEach(OrganizationType.allCases, id: \.self) { type in
                            Button(action: {
                                organizationType = type
                            }) {
                                HStack {
                                    Text(type.rawValue)
                                    Spacer()
                                    if organizationType == type {
                                        Image(systemName: "checkmark")
                                            .foregroundColor(.accentColor)
                                    }
                                }
                            }
                        }
                    } label: {
                        HStack {
                            Text(organizationType.rawValue)
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "chevron.down")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(Color(.systemBackground))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color(.systemGray4), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
                
                // Years Active Slider
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Years Active")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Text("\(yearsActive) \(yearsActive == 1 ? "year" : "years")")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.accentColor)
                    }
                    
                    Slider(value: Binding(
                        get: { Double(yearsActive) },
                        set: { yearsActive = Int($0) }
                    ), in: 0...50, step: 1)
                    .accentColor(.accentColor)
                    
                    HStack {
                        Text("New")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text("50+ years")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.secondarySystemBackground))
                    .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
            )
            
            Spacer()
            
            // Progress indicator
            HStack(spacing: 8) {
                ForEach(0..<4) { index in
                    Circle()
                        .fill(index <= 1 ? Color.accentColor : Color(.systemGray4))
                        .frame(width: 8, height: 8)
                }
            }
            
            Text("Swipe to continue")
                .font(.caption)
                .foregroundColor(.secondary)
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
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Interested Categories")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("Select all categories that apply to your work")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 110))], spacing: 12) {
                            ForEach(GrantCategory.allCases, id: \.self) { category in
                                CategoryToggle(
                                    category: category,
                                    isSelected: selectedCategories.contains(category),
                                    onToggle: {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            if selectedCategories.contains(category) {
                                                selectedCategories.remove(category)
                                            } else {
                                                selectedCategories.insert(category)
                                            }
                                        }
                                    }
                                )
                            }
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Grant Amount Range")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("Focus on grants within your capacity")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text("$\(NumberFormatter.currency.string(from: NSNumber(value: minAmount)) ?? "0") - $\(NumberFormatter.currency.string(from: NSNumber(value: maxAmount)) ?? "0")")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(.accentColor)
                        
                        RangeSlider(minValue: $minAmount, maxValue: $maxAmount)
                    }
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.secondarySystemBackground))
                    .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
            )
            
            Spacer()
            
            // Progress indicator
            HStack(spacing: 8) {
                ForEach(0..<4) { index in
                    Circle()
                        .fill(index <= 2 ? Color.accentColor : Color(.systemGray4))
                        .frame(width: 8, height: 8)
                }
            }
            
            Text("Swipe to continue")
                .font(.caption)
                .foregroundColor(.secondary)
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
                .foregroundStyle(
                    LinearGradient(
                        colors: [.green, .mint],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            VStack(spacing: 12) {
                Text("You're all set!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Let's find your first grant opportunity")
                    .font(.title3)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            VStack(spacing: 16) {
                Text("What happens next:")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "1.circle.fill")
                            .foregroundColor(.accentColor)
                        Text("Browse personalized grant recommendations")
                            .font(.subheadline)
                    }
                    
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "2.circle.fill")
                            .foregroundColor(.accentColor)
                        Text("Use AI to craft winning proposals")
                            .font(.subheadline)
                    }
                    
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "3.circle.fill")
                            .foregroundColor(.accentColor)
                        Text("Submit with confidence using our compliance checker")
                            .font(.subheadline)
                    }
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.tertiarySystemBackground))
            )
            
            Spacer()
            
            // Progress indicator - all filled
            HStack(spacing: 8) {
                ForEach(0..<4) { index in
                    Circle()
                        .fill(Color.accentColor)
                        .frame(width: 8, height: 8)
                }
            }
            
            Button(action: onComplete) {
                Text("Get Started")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(
                            colors: [.accentColor, .blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .shadow(color: .accentColor.opacity(0.3), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(.plain)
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
                    .foregroundColor(isSelected ? .white : .accentColor)
                
                Text(category.rawValue)
                    .font(.caption)
                    .fontWeight(isSelected ? .semibold : .medium)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .foregroundColor(isSelected ? .white : .primary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 80)
            .padding(.horizontal, 8)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? 
                        LinearGradient(
                            colors: [.accentColor, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) : 
                        LinearGradient(
                            colors: [Color(.tertiarySystemBackground), Color(.tertiarySystemBackground)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                isSelected ? Color.clear : Color(.systemGray4),
                                lineWidth: 1
                            )
                    )
                    .shadow(
                        color: isSelected ? .accentColor.opacity(0.3) : .clear,
                        radius: isSelected ? 4 : 0,
                        x: 0,
                        y: isSelected ? 2 : 0
                    )
            )
        }
        .buttonStyle(.plain)
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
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

// MARK: - Extensions
extension NumberFormatter {
    static let currency: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 0
        return formatter
    }()
}