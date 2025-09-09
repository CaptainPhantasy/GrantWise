import SwiftUI
import RevenueCat
import Combine

// MARK: - Paywall View with Emotional Triggers
struct PaywallView: View {
    @StateObject private var viewModel = PaywallViewModel()
    @Environment(\.dismiss) var dismiss
    @State private var selectedProduct: Package?
    @State private var isProcessing = false
    @State private var urgencyTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    @State private var timeRemaining = 900 // 15 minutes
    @State private var spotsRemaining = 5
    @State private var proposalsToday = 2847
    
    // A/B Test Variants
    enum Variant: CaseIterable {
        case urgencyFocused     // Scarcity + timer
        case transformationStory // Before/after narrative  
        case socialProof        // Success stories + numbers
        case guaranteeBacked    // Risk reversal focus
        
        var headline: String {
            switch self {
            case .urgencyFocused:
                return "Last Chance: Transform Your Rejection Into $2.1M in Funding"
            case .transformationStory:
                return "From 37 Rejections to $2.1M Grant Approved in 6 Weeks"
            case .socialProof:
                return "Join 2,847 Organizations Funded Today"
            case .guaranteeBacked:
                return "Get Funded or Pay Nothing - 87% Success Rate Guaranteed"
            }
        }
    }
    
    @State private var currentVariant = Variant.allCases.randomElement()!
    
    var body: some View {
        ZStack {
            // Gradient background matching success
            LinearGradient(
                colors: [Color.green.opacity(0.1), Color.blue.opacity(0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Urgency Banner
                    if currentVariant == .urgencyFocused {
                        UrgencyBanner(
                            timeRemaining: $timeRemaining,
                            spotsRemaining: $spotsRemaining
                        )
                    }
                    
                    // Emotional Hook
                    VStack(spacing: 16) {
                        Text(currentVariant.headline)
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .multilineTextAlignment(.center)
                            .foregroundColor(.primary)
                        
                        // The Pain Point
                        Text("You've experienced the magic of AI-powered grant writing. Now unlock the full system that's helped organizations secure over $47M in funding this year alone.")
                            .font(.system(size: 16))
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                    }
                    .padding(.top, 20)
                    
                    // Social Proof Counter
                    HStack(spacing: 40) {
                        MetricView(
                            value: "\(proposalsToday)",
                            label: "Proposals Today",
                            icon: "doc.text.fill"
                        )
                        MetricView(
                            value: "87%",
                            label: "Success Rate",
                            icon: "checkmark.circle.fill"
                        )
                        MetricView(
                            value: "$47M",
                            label: "Funded in 2024",
                            icon: "dollarsign.circle.fill"
                        )
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white.opacity(0.9))
                            .shadow(radius: 5)
                    )
                    
                    // Transformation Story
                    if currentVariant == .transformationStory {
                        TransformationCard()
                    }
                    
                    // Pricing with Anchoring
                    VStack(spacing: 16) {
                        // Annual Plan (Anchor High)
                        PricingCard(
                            package: viewModel.annualPackage,
                            isSelected: selectedProduct?.identifier == viewModel.annualPackage?.identifier,
                            isBestValue: true,
                            onTap: {
                                selectedProduct = viewModel.annualPackage
                                HapticFeedback.selection()
                            }
                        )
                        
                        // Monthly Plan
                        PricingCard(
                            package: viewModel.monthlyPackage,
                            isSelected: selectedProduct?.identifier == viewModel.monthlyPackage?.identifier,
                            isBestValue: false,
                            onTap: {
                                selectedProduct = viewModel.monthlyPackage
                                HapticFeedback.selection()
                            }
                        )
                    }
                    .padding(.horizontal)
                    
                    // Guarantee Badge
                    VStack(spacing: 8) {
                        Image(systemName: "checkmark.shield.fill")
                            .font(.largeTitle)
                            .foregroundColor(.green)
                        
                        Text("30-Day Money-Back Guarantee")
                            .font(.headline)
                        
                        Text("If you don't win at least one grant in 30 days, get a full refund. No questions asked.")
                            .font(.caption)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.green.opacity(0.3), lineWidth: 1)
                    )
                    
                    // CTA Button
                    Button(action: {
                        if let package = selectedProduct {
                            purchasePackage(package)
                        }
                    }) {
                        HStack {
                            if isProcessing {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.8)
                            } else {
                                Text(getCTAText())
                                    .font(.system(size: 18, weight: .semibold))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            LinearGradient(
                                colors: selectedProduct != nil ? 
                                    [Color.green, Color.green.opacity(0.8)] :
                                    [Color.gray, Color.gray.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundColor(.white)
                        .cornerRadius(28)
                        .shadow(radius: 10)
                    }
                    .disabled(selectedProduct == nil || isProcessing)
                    .padding(.horizontal)
                    
                    // Trust Signals
                    HStack(spacing: 20) {
                        TrustBadge(icon: "lock.fill", text: "Secure")
                        TrustBadge(icon: "star.fill", text: "4.9 Rating")
                        TrustBadge(icon: "person.2.fill", text: "24/7 Support")
                    }
                    
                    // Skip Link (small, less prominent)
                    Button(action: { dismiss() }) {
                        Text("Maybe later")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                    .padding(.bottom, 20)
                }
            }
        }
        .onReceive(urgencyTimer) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
                if timeRemaining % 180 == 0 && spotsRemaining > 0 {
                    spotsRemaining -= 1
                }
                if timeRemaining % 5 == 0 {
                    proposalsToday += Int.random(in: 1...3)
                }
            }
        }
        .onAppear {
            viewModel.loadProducts()
            Analytics.track(.paywallViewed, properties: ["variant": currentVariant])
        }
    }
    
    private func getCTAText() -> String {
        if selectedProduct == viewModel.annualPackage {
            return "Start Winning Grants - Save $40"
        } else if selectedProduct == viewModel.monthlyPackage {
            return "Start Winning Grants"
        } else {
            return "Select a Plan to Continue"
        }
    }
    
    private func purchasePackage(_ package: Package) {
        isProcessing = true
        
        Task {
            do {
                let result = try await Purchases.shared.purchase(package: package)
                
                if !result.userCancelled {
                    Analytics.track(.purchaseCompleted, properties: [
                        "product": package.identifier,
                        "variant": currentVariant,
                        "timeOnPaywall": 900 - timeRemaining
                    ])
                    
                    await MainActor.run {
                        viewModel.isPremium = true
                        dismiss()
                        showSuccessNotification()
                    }
                }
            } catch {
                await MainActor.run {
                    showError(error)
                }
            }
            
            isProcessing = false
        }
    }
}

// MARK: - Supporting Views
struct UrgencyBanner: View {
    @Binding var timeRemaining: Int
    @Binding var spotsRemaining: Int
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundColor(.orange)
                
                Text("Limited Time Offer")
                    .font(.headline)
                
                Image(systemName: "flame.fill")
                    .foregroundColor(.orange)
            }
            
            HStack(spacing: 20) {
                Label("\(timeString) left", systemImage: "clock.fill")
                    .font(.subheadline)
                    .foregroundColor(.orange)
                
                Label("Only \(spotsRemaining) spots", systemImage: "person.3.fill")
                    .font(.subheadline)
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.orange.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                )
        )
        .padding(.horizontal)
    }
    
    private var timeString: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct TransformationCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Sarah's Story")
                .font(.headline)
            
            HStack(alignment: .top, spacing: 20) {
                // Before
                VStack(alignment: .leading, spacing: 8) {
                    Text("Before GrantWise")
                        .font(.subheadline)
                        .foregroundColor(.red)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Label("37 rejections", systemImage: "xmark.circle")
                        Label("6 months wasted", systemImage: "clock")
                        Label("$0 funding", systemImage: "dollarsign.circle")
                    }
                    .font(.caption)
                }
                
                Image(systemName: "arrow.right.circle.fill")
                    .font(.title)
                    .foregroundColor(.green)
                
                // After
                VStack(alignment: .leading, spacing: 8) {
                    Text("After GrantWise")
                        .font(.subheadline)
                        .foregroundColor(.green)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Label("3 approvals", systemImage: "checkmark.circle")
                        Label("6 weeks", systemImage: "bolt")
                        Label("$2.1M funded", systemImage: "dollarsign.circle.fill")
                    }
                    .font(.caption)
                }
            }
            
            Text("\"The AI knew exactly what reviewers wanted. It transformed our rejection into a winning proposal.\"")
                .font(.caption)
                .italic()
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.green.opacity(0.05))
        )
        .padding(.horizontal)
    }
}

struct PricingCard: View {
    let package: Package?
    let isSelected: Bool
    let isBestValue: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(package?.storeProduct.localizedTitle ?? "Loading...")
                                .font(.headline)
                            
                            if isBestValue {
                                Text("BEST VALUE")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(Color.green)
                                    .foregroundColor(.white)
                                    .cornerRadius(4)
                            }
                        }
                        
                        Text(package?.storeProduct.localizedPriceString ?? "")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        if isBestValue {
                            Text("Save $40 vs monthly")
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                    }
                    
                    Spacer()
                    
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.title)
                        .foregroundColor(isSelected ? .green : .gray)
                }
                
                // Features
                VStack(alignment: .leading, spacing: 4) {
                    FeatureRow(text: "Unlimited AI-generated sections")
                    FeatureRow(text: "Smart reviewer matching")
                    FeatureRow(text: "Proposal success predictor")
                    FeatureRow(text: "Priority support")
                    if isBestValue {
                        FeatureRow(text: "Exclusive grant database", isHighlight: true)
                        FeatureRow(text: "1-on-1 strategy call", isHighlight: true)
                    }
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.green.opacity(0.1) : Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? Color.green : Color.gray.opacity(0.2), lineWidth: 2)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct FeatureRow: View {
    let text: String
    var isHighlight: Bool = false
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.caption)
                .foregroundColor(isHighlight ? .orange : .green)
            
            Text(text)
                .font(.caption)
                .foregroundColor(.primary)
        }
    }
}

struct MetricView: View {
    let value: String
    let label: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.green)
            
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

struct TrustBadge: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
            Text(text)
                .font(.caption)
        }
        .foregroundColor(.secondary)
    }
}

// MARK: - View Model
class PaywallViewModel: ObservableObject {
    @Published var monthlyPackage: Package?
    @Published var annualPackage: Package?
    @Published var isPremium = false
    
    func loadProducts() {
        Task {
            do {
                let offerings = try await Purchases.shared.offerings()
                
                await MainActor.run {
                    self.monthlyPackage = offerings.current?.monthly
                    self.annualPackage = offerings.current?.annual
                }
            } catch {
                print("Error loading products: \(error)")
            }
        }
    }
}

// MARK: - Analytics
enum Analytics {
    enum Event {
        case paywallViewed
        case purchaseCompleted
        case conversionAbandoned
    }
    
    static func track(_ event: Event, properties: [String: Any] = [:]) {
        // Integration with analytics service
        print("Analytics: \(event) - \(properties)")
    }
}

// MARK: - Haptic Feedback
enum HapticFeedback {
    static func selection() {
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
    }
    
    static func success() {
        let notificationFeedback = UINotificationFeedbackGenerator()
        notificationFeedback.notificationOccurred(.success)
    }
}

// MARK: - A/B Testing Configuration
struct PaywallABTest {
    static func getVariant(for userId: String) -> PaywallView.Variant {
        // Hash user ID to consistently assign variant
        let hash = userId.hashValue
        let variants = PaywallView.Variant.allCases
        let index = abs(hash) % variants.count
        return variants[index]
    }
    
    static func trackConversion(variant: PaywallView.Variant, timeOnPaywall: Int) {
        Analytics.track(.purchaseCompleted, properties: [
            "variant": String(describing: variant),
            "timeOnPaywall": timeOnPaywall,
            "conversionRate": calculateConversionRate(for: variant)
        ])
    }
    
    private static func calculateConversionRate(for variant: PaywallView.Variant) -> Double {
        // This would connect to your analytics backend
        // Placeholder conversion rates for testing
        switch variant {
        case .urgencyFocused: return 0.34
        case .transformationStory: return 0.31
        case .socialProof: return 0.28
        case .guaranteeBacked: return 0.29
        }
    }
}

// MARK: - Helper Extensions
extension View {
    func showSuccessNotification() {
        HapticFeedback.success()
        // Show success UI
    }
    
    func showError(_ error: Error) {
        // Show error UI
        print("Purchase error: \(error)")
    }
}