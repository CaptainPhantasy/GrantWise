import SwiftUI
import SwiftData

/// Celebration system designed to delight users like Maria with gentle, encouraging animations
/// Respects accessibility preferences and focuses on positive reinforcement
struct CelebrationManager {
    enum MilestoneType {
        case firstGrantFound
        case applicationSubmitted
        case grantWon(amount: Double)
        case weeklyStreak(days: Int)
        case monthlyGoal
        case firstBookmark
        case tenthGrant
        
        var celebrationData: CelebrationData {
            switch self {
            case .firstGrantFound:
                return CelebrationData(
                    icon: "magnifyingglass.circle.fill",
                    color: .blue,
                    message: "Your first match!",
                    subtitle: "This is exciting! We found a grant that fits your work perfectly.",
                    animationType: .gentle,
                    soundEffect: "achievement_gentle"
                )
                
            case .applicationSubmitted:
                return CelebrationData(
                    icon: "paperplane.circle.fill",
                    color: .green,
                    message: "Application submitted!",
                    subtitle: "You did it! Your application is on its way. Every submission is a step forward.",
                    animationType: .fireworks,
                    soundEffect: "achievement_success"
                )
                
            case .grantWon(let amount):
                return CelebrationData(
                    icon: "trophy.circle.fill",
                    color: .gold,
                    message: "You won a grant!",
                    subtitle: "$\\(Int(amount).formatted()) is heading your way! Your hard work paid off.",
                    animationType: .fullScreen,
                    soundEffect: "achievement_victory"
                )
                
            case .weeklyStreak(let days):
                return CelebrationData(
                    icon: "flame.circle.fill",
                    color: .orange,
                    message: "\\(days) day streak!",
                    subtitle: "You're building something amazing with consistent effort. Keep it up!",
                    animationType: .gentle,
                    soundEffect: "achievement_streak"
                )
                
            case .monthlyGoal:
                return CelebrationData(
                    icon: "calendar.circle.fill",
                    color: .purple,
                    message: "Monthly goal achieved!",
                    subtitle: "Look at all the progress you've made this month. You're unstoppable!",
                    animationType: .confetti,
                    soundEffect: "achievement_monthly"
                )
                
            case .firstBookmark:
                return CelebrationData(
                    icon: "bookmark.circle.fill",
                    color: .pink,
                    message: "First grant bookmarked!",
                    subtitle: "Great choice! Bookmarking helps you stay organized and focused.",
                    animationType: .gentle,
                    soundEffect: "achievement_gentle"
                )
                
            case .tenthGrant:
                return CelebrationData(
                    icon: "10.circle.fill",
                    color: .indigo,
                    message: "10 grants explored!",
                    subtitle: "You're becoming a grant-hunting pro! Each search teaches you something new.",
                    animationType: .confetti,
                    soundEffect: "achievement_milestone"
                )
            }
        }
    }
}

struct CelebrationData {
    let icon: String
    let color: Color
    let message: String
    let subtitle: String
    let animationType: AnimationType
    let soundEffect: String
    
    enum AnimationType {
        case gentle
        case confetti
        case fireworks
        case fullScreen
    }
}

// MARK: - Main Celebration View
struct CelebrationView: View {
    let celebration: CelebrationData
    let onDismiss: () -> Void
    
    @State private var showAnimation = false
    @State private var showContent = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        ZStack {
            // Background overlay
            Color.black.opacity(0.8)
                .ignoresSafeArea()
                .opacity(showContent ? 1 : 0)
                .animation(.easeInOut(duration: 0.3), value: showContent)
            
            // Animation layer
            animationLayer
            
            // Content layer
            VStack(spacing: 24) {
                celebrationIcon
                celebrationText
                continueButton
            }
            .padding()
            .background(celebrationBackground)
            .cornerRadius(20)
            .padding(.horizontal, 24)
            .scaleEffect(showContent ? 1 : 0.8)
            .opacity(showContent ? 1 : 0)
            .animation(.spring(response: 0.6, dampingFraction: 0.8), value: showContent)
        }
        .onAppear {
            startCelebration()
        }
        .accessibilityAnnouncement(celebration.message + ". " + celebration.subtitle)
    }
    
    @ViewBuilder
    private var animationLayer: some View {
        switch celebration.animationType {
        case .gentle:
            GentleSparkleAnimation(isActive: showAnimation)
        case .confetti:
            ConfettiAnimation(isActive: showAnimation)
        case .fireworks:
            FireworksAnimation(isActive: showAnimation)
        case .fullScreen:
            FullScreenCelebrationAnimation(isActive: showAnimation)
        }
    }
    
    private var celebrationIcon: some View {
        Image(systemName: celebration.icon)
            .font(.system(size: 80))
            .foregroundColor(celebration.color)
            .scaleEffect(showAnimation ? 1.2 : 1.0)
            .animation(
                reduceMotion ? .none : .spring(response: 0.5, dampingFraction: 0.6),
                value: showAnimation
            )
    }
    
    private var celebrationText: some View {
        VStack(spacing: 12) {
            Text(celebration.message)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            Text(celebration.subtitle)
                .font(.body)
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.center)
                .lineLimit(nil)
        }
    }
    
    private var continueButton: some View {
        Button("Continue") {
            onDismiss()
        }
        .buttonStyle(CelebrationButtonStyle(color: celebration.color))
    }
    
    private var celebrationBackground: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(.ultraThinMaterial)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(celebration.color.opacity(0.3), lineWidth: 1)
            )
    }
    
    private func startCelebration() {
        // Start content animation immediately for reduced motion
        if reduceMotion {
            showContent = true
            showAnimation = true
        } else {
            // Staggered animations for full experience
            withAnimation(.delay(0.1)) {
                showContent = true
            }
            
            withAnimation(.delay(0.3)) {
                showAnimation = true
            }
        }
        
        // Play sound effect (implement with AVAudioPlayer)
        // AudioManager.shared.playSound(celebration.soundEffect)
    }
}

// MARK: - Animation Components

struct GentleSparkleAnimation: View {
    let isActive: Bool
    @State private var sparkles: [SparkleParticle] = []
    
    var body: some View {
        ZStack {
            ForEach(sparkles) { sparkle in
                Image(systemName: "sparkle")
                    .font(.system(size: sparkle.size))
                    .foregroundColor(sparkle.color)
                    .position(sparkle.position)
                    .opacity(sparkle.opacity)
                    .animation(.easeInOut(duration: sparkle.duration), value: sparkle.opacity)
            }
        }
        .onChange(of: isActive) { _, newValue in
            if newValue {
                generateSparkles()
            }
        }
    }
    
    private func generateSparkles() {
        sparkles = (0..<8).map { _ in
            SparkleParticle(
                position: CGPoint(
                    x: Double.random(in: 50...350),
                    y: Double.random(in: 100...600)
                ),
                size: Double.random(in: 12...24),
                color: [.yellow, .orange, .pink, .blue].randomElement()!.opacity(0.8),
                duration: Double.random(in: 1...2)
            )
        }
        
        // Fade out sparkles
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            sparkles = sparkles.map { sparkle in
                var updated = sparkle
                updated.opacity = 0
                return updated
            }
        }
    }
}

struct ConfettiAnimation: View {
    let isActive: Bool
    @State private var confetti: [ConfettiPiece] = []
    
    var body: some View {
        ZStack {
            ForEach(confetti) { piece in
                Rectangle()
                    .fill(piece.color)
                    .frame(width: piece.size.width, height: piece.size.height)
                    .rotationEffect(.degrees(piece.rotation))
                    .position(piece.position)
                    .animation(.easeIn(duration: piece.duration), value: piece.position)
            }
        }
        .onChange(of: isActive) { _, newValue in
            if newValue {
                generateConfetti()
            }
        }
    }
    
    private func generateConfetti() {
        let colors: [Color] = [.red, .blue, .green, .yellow, .purple, .orange]
        
        confetti = (0..<30).map { _ in
            ConfettiPiece(
                color: colors.randomElement()!,
                size: CGSize(
                    width: Double.random(in: 4...8),
                    height: Double.random(in: 8...16)
                ),
                position: CGPoint(
                    x: Double.random(in: 0...400),
                    y: -50
                ),
                rotation: Double.random(in: 0...360),
                duration: Double.random(in: 2...4)
            )
        }
        
        // Animate confetti falling
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            confetti = confetti.map { piece in
                var updated = piece
                updated.position.y = 900
                updated.rotation += 180
                return updated
            }
        }
    }
}

struct FireworksAnimation: View {
    let isActive: Bool
    @State private var fireworks: [FireworkParticle] = []
    
    var body: some View {
        ZStack {
            ForEach(fireworks) { firework in
                Circle()
                    .fill(firework.color)
                    .frame(width: firework.size, height: firework.size)
                    .position(firework.position)
                    .opacity(firework.opacity)
                    .scaleEffect(firework.scale)
                    .animation(.easeOut(duration: firework.duration), value: firework.scale)
            }
        }
        .onChange(of: isActive) { _, newValue in
            if newValue {
                generateFireworks()
            }
        }
    }
    
    private func generateFireworks() {
        let colors: [Color] = [.red, .blue, .green, .yellow, .purple]
        let centers = [
            CGPoint(x: 150, y: 300),
            CGPoint(x: 250, y: 200),
            CGPoint(x: 300, y: 400)
        ]
        
        for center in centers {
            let particles = (0..<12).map { i in
                let angle = Double(i) * (2 * .pi / 12)
                let distance = Double.random(in: 30...80)
                
                return FireworkParticle(
                    color: colors.randomElement()!,
                    position: CGPoint(
                        x: center.x + cos(angle) * distance,
                        y: center.y + sin(angle) * distance
                    ),
                    size: Double.random(in: 4...12),
                    scale: 0,
                    opacity: 1,
                    duration: Double.random(in: 0.8...1.5)
                )
            }
            
            fireworks.append(contentsOf: particles)
        }
        
        // Animate fireworks explosion
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            fireworks = fireworks.map { particle in
                var updated = particle
                updated.scale = 1
                return updated
            }
        }
        
        // Fade out fireworks
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            fireworks = fireworks.map { particle in
                var updated = particle
                updated.opacity = 0
                updated.scale = 0.5
                return updated
            }
        }
    }
}

struct FullScreenCelebrationAnimation: View {
    let isActive: Bool
    @State private var showRays = false
    @State private var showStars = false
    
    var body: some View {
        ZStack {
            // Radial rays
            ForEach(0..<12, id: \.self) { i in
                Rectangle()
                    .fill(LinearGradient(
                        colors: [.yellow.opacity(0.3), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    ))
                    .frame(width: 300, height: 4)
                    .rotationEffect(.degrees(Double(i) * 30))
                    .scaleEffect(showRays ? 1 : 0, anchor: .leading)
                    .animation(.easeOut(duration: 0.8), value: showRays)
            }
            
            // Twinkling stars
            ForEach(0..<20, id: \.self) { i in
                Image(systemName: "star.fill")
                    .font(.system(size: Double.random(in: 12...24)))
                    .foregroundColor(.yellow.opacity(0.8))
                    .position(
                        x: Double.random(in: 50...350),
                        y: Double.random(in: 100...700)
                    )
                    .opacity(showStars ? 1 : 0)
                    .animation(.easeInOut(duration: 0.5).delay(Double(i) * 0.1), value: showStars)
            }
        }
        .onChange(of: isActive) { _, newValue in
            if newValue {
                withAnimation(.delay(0.2)) {
                    showRays = true
                }
                withAnimation(.delay(0.5)) {
                    showStars = true
                }
            }
        }
    }
}

// MARK: - Data Models

struct SparkleParticle: Identifiable {
    let id = UUID()
    let position: CGPoint
    let size: Double
    let color: Color
    let duration: Double
    var opacity: Double = 1
}

struct ConfettiPiece: Identifiable {
    let id = UUID()
    let color: Color
    let size: CGSize
    var position: CGPoint
    var rotation: Double
    let duration: Double
}

struct FireworkParticle: Identifiable {
    let id = UUID()
    let color: Color
    let position: CGPoint
    let size: Double
    var scale: Double
    var opacity: Double
    let duration: Double
}

// MARK: - Button Style

struct CelebrationButtonStyle: ButtonStyle {
    let color: Color
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundColor(.white)
            .padding(.horizontal, 32)
            .padding(.vertical, 16)
            .background(color.gradient)
            .cornerRadius(25)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
    }
}

// MARK: - Color Extensions

extension Color {
    static let gold = Color(red: 1.0, green: 0.84, blue: 0.0)
}

// MARK: - Preview

#Preview {
    CelebrationView(
        celebration: CelebrationManager.MilestoneType.firstGrantFound.celebrationData,
        onDismiss: {}
    )
}