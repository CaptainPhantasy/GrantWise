import SwiftUI
import SwiftData

/// Welcoming onboarding flow designed for tired teachers like Maria
/// Simple, encouraging, and immediately rewarding with first grant matches
struct WelcomeFlowView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var currentStep = 1
    @State private var userName = ""
    @State private var userRole = "Teacher"
    @State private var userSubject = ""
    @State private var showCelebration = false
    @State private var matchedGrants: [Grant] = []
    
    let totalSteps = 3
    let userRoles = ["Teacher", "Nonprofit Staff", "Researcher", "Community Leader"]
    
    var body: some View {
        NavigationView {
            ZStack {
                // Warm, welcoming background gradient
                LinearGradient(
                    colors: [Color("WarmBlue"), Color("SoftPurple")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 32) {
                        // Progress indicator - gentle and encouraging
                        HStack(spacing: 8) {
                            ForEach(1...totalSteps, id: \.self) { step in
                                Circle()
                                    .fill(step <= currentStep ? Color.white : Color.white.opacity(0.3))
                                    .frame(width: 10, height: 10)
                                    .scaleEffect(step == currentStep ? 1.2 : 1.0)
                                    .animation(.spring(response: 0.5), value: currentStep)
                            }
                        }
                        .padding(.top)
                        
                        // Step content with warm transitions
                        Group {
                            switch currentStep {
                            case 1:
                                WelcomeStepOne()
                            case 2:
                                WelcomeStepTwo(
                                    userName: $userName,
                                    userRole: $userRole,
                                    userSubject: $userSubject
                                )
                            case 3:
                                WelcomeStepThree(grants: matchedGrants)
                            default:
                                EmptyView()
                            }
                        }
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                    }
                    .padding(.horizontal, 24)
                }
                
                // Celebration overlay for first grant matches
                if showCelebration {
                    CelebrationOverlayView(
                        message: "Look what we found for you!",
                        subtitle: "\\(matchedGrants.count) perfect matches to get you started",
                        onDismiss: { showCelebration = false }
                    )
                }
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Welcome Step One
struct WelcomeStepOne: View {
    var body: some View {
        VStack(spacing: 24) {
            // Warm welcome illustration
            Image(systemName: "heart.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.white)
                .opacity(0.9)
                .scaleEffect(1.0)
                .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: true)
            
            VStack(spacing: 16) {
                Text("Welcome to GrantWise!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("We're here to help you find grants that fit your amazing work. No stress, just support.")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
            }
            
            VStack(spacing: 12) {
                FeatureHighlight(
                    icon: "magnifyingglass.circle",
                    title: "Smart Matching",
                    description: "We find grants that actually fit your work"
                )
                
                FeatureHighlight(
                    icon: "heart.circle",
                    title: "Encouraging Support",
                    description: "Gentle reminders and celebrations, never pressure"
                )
                
                FeatureHighlight(
                    icon: "star.circle",
                    title: "Success Stories",
                    description: "Learn from educators who've won grants just like you"
                )
            }
            .padding(.top, 16)
        }
    }
}

// MARK: - Welcome Step Two
struct WelcomeStepTwo: View {
    @Binding var userName: String
    @Binding var userRole: String
    @Binding var userSubject: String
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 16) {
                Text("Tell us about your amazing work")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Just a few quick details so we can find the perfect grants for you")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
            }
            
            VStack(spacing: 20) {
                // Name field with encouraging placeholder
                VStack(alignment: .leading, spacing: 8) {
                    Text("What should we call you?")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    TextField("Maria", text: $userName)
                        .textFieldStyle(WarmTextFieldStyle())
                }
                
                // Role picker with inclusive options
                VStack(alignment: .leading, spacing: 8) {
                    Text("What's your role?")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Picker("Role", selection: $userRole) {
                        ForEach(["Teacher", "Nonprofit Staff", "Researcher", "Community Leader"], id: \.self) { role in
                            Text(role).tag(role)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
                }
                
                // Subject/focus area
                VStack(alignment: .leading, spacing: 8) {
                    Text("What's your focus area?")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    TextField("Science, Art, Community Health...", text: $userSubject)
                        .textFieldStyle(WarmTextFieldStyle())
                }
            }
        }
    }
}

// MARK: - Welcome Step Three
struct WelcomeStepThree: View {
    let grants: [Grant]
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 16) {
                Text("Amazing!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("We found \\(grants.count) grants that look perfect for your work. This is just the beginning!")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
            }
            
            // Preview of matched grants
            LazyVStack(spacing: 16) {
                ForEach(grants.prefix(3)) { grant in
                    GrantPreviewCard(grant: grant)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.6, dampingFraction: 0.8), value: grants)
            
            VStack(spacing: 12) {
                Text("✨ Every grant you explore brings you closer to funding your dreams")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                
                Text("Ready to start your journey?")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            .padding(.top)
        }
    }
}

// MARK: - Supporting Components

struct FeatureHighlight: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.white)
                .frame(width: 32, height: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
            }
            
            Spacer()
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}

struct WarmTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(Color.white.opacity(0.15))
            .cornerRadius(12)
            .foregroundColor(.white)
            .font(.body)
    }
}

struct GrantPreviewCard: View {
    let grant: Grant
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(grant.title)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(2)
                    
                    Text("$\\(grant.amount.formatted(.currency(code: "USD")))")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    Text("\\(grant.daysUntilDeadline)")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                    
                    Text("days left")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            Text(grant.description)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(3)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Celebration Overlay
struct CelebrationOverlayView: View {
    let message: String
    let subtitle: String
    let onDismiss: () -> Void
    
    @State private var showConfetti = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Celebration icon with animation
                Image(systemName: "party.popper.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.yellow)
                    .scaleEffect(showConfetti ? 1.2 : 1.0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.6), value: showConfetti)
                
                VStack(spacing: 12) {
                    Text(message)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    Text(subtitle)
                        .font(.body)
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                }
                
                Button("Let's explore them!") {
                    onDismiss()
                }
                .buttonStyle(CelebrationButtonStyle())
            }
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(20)
            .padding(.horizontal, 24)
        }
        .onAppear {
            withAnimation(.delay(0.3)) {
                showConfetti = true
            }
        }
    }
}

struct CelebrationButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundColor(.white)
            .padding(.horizontal, 32)
            .padding(.vertical, 16)
            .background(Color.green.gradient)
            .cornerRadius(25)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
    }
}

// MARK: - Color Extensions
extension Color {
    static let warmBlue = Color("WarmBlue")
    static let softPurple = Color("SoftPurple")
}

#Preview {
    WelcomeFlowView()
}