//
//  SettingsView.swift
//  GrantWise
//
//  Settings and account management
//

import SwiftUI
import RevenueCat
import MessageUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var purchaseManager = PurchaseManager.shared
    @State private var showingSettings = false
    @State private var showingSubscription = false
    
    var body: some View {
        NavigationStack {
            List {
                // User Profile Section
                Section {
                    ProfileHeaderView(
                        user: appState.currentUser,
                        currentTier: purchaseManager.currentTier,
                        isSubscribed: purchaseManager.isSubscribed
                    )
                }
                
                // Quick Stats
                Section {
                    ProfileStatsGrid(
                        activeProposals: appState.activeProposalsCount,
                        grantsApplied: 12,
                        successRate: 67,
                        totalFunding: 450000
                    )
                } header: {
                    Label("Your Impact", systemImage: "chart.bar.fill")
                        .font(.headline)
                        .foregroundColor(.primary)
                }
                
                // Subscription
                Section {
                    SubscriptionCard(
                        isSubscribed: purchaseManager.isSubscribed,
                        currentTier: purchaseManager.currentTier,
                        onManageSubscription: { showingSubscription = true },
                        onUpgrade: { showingSubscription = true }
                    )
                } header: {
                    Label("Subscription", systemImage: "crown.fill")
                        .font(.headline)
                        .foregroundColor(.primary)
                }
                
                // App Settings
                Section("Settings") {
                    NavigationLink(destination: SettingsView()) {
                        Label("App Settings", systemImage: "gear")
                    }
                    
                    NavigationLink(destination: NotificationSettingsView()) {
                        Label("Notifications", systemImage: "bell")
                    }
                    
                    NavigationLink(destination: DataManagementView()) {
                        Label("Data & Privacy", systemImage: "lock")
                    }
                }
                
                // Support
                Section("Support") {
                    Link(destination: URL(string: "mailto:\(AppConfig.supportEmail)")!) {
                        Label("Contact Support", systemImage: "envelope")
                    }
                    
                    Link(destination: URL(string: AppConfig.websiteURL)!) {
                        Label("Help Center", systemImage: "questionmark.circle")
                    }
                    
                    Button(action: requestReview) {
                        Label("Rate GrantWise", systemImage: "star")
                    }
                }
                
                // Legal
                Section("Legal") {
                    Link(destination: URL(string: AppConfig.privacyPolicyURL)!) {
                        Label("Privacy Policy", systemImage: "hand.raised")
                    }
                    
                    Link(destination: URL(string: AppConfig.termsOfServiceURL)!) {
                        Label("Terms of Service", systemImage: "doc.text")
                    }
                }
                
                // Version Info
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("\(AppConfig.appVersion) (\(AppConfig.buildNumber))")
                            .foregroundColor(.secondary)
                    }
                    
                    if AppConfig.isTestFlight {
                        HStack {
                            Text("Environment")
                            Spacer()
                            Text("TestFlight")
                                .foregroundColor(.orange)
                        }
                    }
                }
                
                // Sign Out
                Section {
                    Button(action: signOut) {
                        HStack {
                            Spacer()
                            Text("Sign Out")
                                .foregroundColor(.red)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingSubscription) {
                SubscriptionView()
            }
            .refreshable {
                // Refresh user data and stats
                await refreshUserData()
            }
        }
    }
    
    private func requestReview() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
    
    private func signOut() {
        appState.signOut()
    }
    
    private func refreshUserData() async {
        // Simulate refresh
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        // In real app, refresh user data from server
    }
}

struct SettingsView: View {
    @StateObject private var apiConfig = APIConfiguration.shared
    @AppStorage("enableAutoSave") private var enableAutoSave = true
    @AppStorage("enableOfflineMode") private var enableOfflineMode = true
    @AppStorage("enableAnalytics") private var enableAnalytics = true
    @AppStorage("aiModel") private var aiModel = "gpt-4o-mini"
    
    var body: some View {
        List {
            Section("General") {
                Toggle("Auto-save Proposals", isOn: $enableAutoSave)
                Toggle("Offline Mode", isOn: $enableOfflineMode)
                Toggle("Analytics", isOn: $enableAnalytics)
            }
            
            Section {
                NavigationLink(destination: APIConfigurationView()) {
                    Label("API Configuration", systemImage: "key.fill")
                }
            } header: {
                Text("Configuration")
            } footer: {
                Text("Configure API keys for AI features and subscriptions")
            }
            
            Section("AI Settings") {
                Picker("AI Model", selection: $aiModel) {
                    Text("GPT-4o Mini").tag("gpt-4o-mini")
                    Text("GPT-4o").tag("gpt-4o")
                    Text("GPT-4 Turbo").tag("gpt-4-turbo")
                }
                .disabled(!apiConfig.hasValidOpenAIKey)
                
                if !apiConfig.hasValidOpenAIKey {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                        Text("Configure OpenAI API key to enable AI features")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
            }
            
            Section("Export Defaults") {
                HStack {
                    Text("Default Format")
                    Spacer()
                    Menu {
                        Button("PDF") { }
                        Button("Word") { }
                        Button("Plain Text") { }
                    } label: {
                        HStack {
                            Text("PDF")
                                .foregroundColor(.secondary)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            apiConfig.refreshConfiguration()
        }
    }
}

struct APIConfigurationView: View {
    @StateObject private var apiConfig = APIConfiguration.shared
    @StateObject private var openAIService = OpenAIService.shared
    @StateObject private var purchaseManager = PurchaseManager.shared
    @State private var showingAPIKeyHelp = false
    
    var body: some View {
        List {
            Section {
                APIStatusRow(
                    title: "OpenAI API",
                    description: "Powers AI grant writing assistance",
                    status: apiConfig.openAIKeyStatus,
                    isEnabled: apiConfig.hasValidOpenAIKey
                )
                
                APIStatusRow(
                    title: "RevenueCat",
                    description: "Manages subscription features",
                    status: apiConfig.revenueCatKeyStatus,
                    isEnabled: apiConfig.hasValidRevenueCatKey
                )
                
                APIStatusRow(
                    title: "Firebase",
                    description: "Provides authentication and data sync",
                    status: apiConfig.firebaseKeyStatus,
                    isEnabled: apiConfig.hasValidFirebaseKey
                )
                
            } header: {
                Text("API Services")
            } footer: {
                Text("These services power GrantWise's core features. Green status indicates the service is properly configured.")
            }
            
            Section("Service Details") {
                ServiceDetailRow(
                    title: "AI Generation",
                    isAvailable: openAIService.isAvailable,
                    reason: openAIService.checkServiceAvailability().reason
                )
                
                AsyncServiceDetailRow(
                    title: "Subscription Management",
                    checkAvailability: { await purchaseManager.checkServiceAvailability() }
                )
                
                ServiceDetailRow(
                    title: "Offline Mode",
                    isAvailable: true,
                    reason: nil
                )
            }
            
            if apiConfig.isOfflineMode {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "wifi.slash")
                                .foregroundColor(.orange)
                            Text("Offline Mode Active")
                                .fontWeight(.medium)
                        }
                        
                        Text("Some features are limited when API services are unavailable. Configure your API keys to access all features.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Status")
                }
            }
            
            Section {
                Button("Refresh Configuration") {
                    refreshAllServices()
                }
                
                Button("Get API Keys") {
                    showingAPIKeyHelp = true
                }
            } header: {
                Text("Actions")
            }
        }
        .navigationTitle("API Configuration")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAPIKeyHelp) {
            APIKeyHelpView()
        }
        .onAppear {
            refreshAllServices()
        }
    }
    
    private func refreshAllServices() {
        apiConfig.refreshConfiguration()
        openAIService.refreshAPIConfiguration()
    }
}

struct APIStatusRow: View {
    let title: String
    let description: String
    let status: APIKeyStatus
    let isEnabled: Bool
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .fontWeight(.medium)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Image(systemName: status.icon)
                    .foregroundColor(status.color)
                
                Text(status.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(status.color)
            }
        }
        .padding(.vertical, 2)
    }
}

struct ServiceDetailRow: View {
    let title: String
    let isAvailable: Bool
    let reason: String?
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .fontWeight(.medium)
                
                if let reason = reason {
                    Text(reason)
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
            
            Spacer()
            
            Image(systemName: isAvailable ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundColor(isAvailable ? .green : .red)
        }
        .padding(.vertical, 2)
    }
}

struct APIKeyHelpView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Getting API Keys")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("GrantWise uses external services to provide AI-powered features. You'll need to obtain API keys from these services:")
                            .foregroundColor(.secondary)
                    }
                    
                    ServiceHelpCard(
                        title: "OpenAI API Key",
                        description: "Required for AI-powered grant writing assistance",
                        steps: [
                            "Visit platform.openai.com",
                            "Create an account or sign in",
                            "Navigate to API Keys section",
                            "Click 'Create new secret key'",
                            "Copy the key (starts with 'sk-')",
                            "Add to your .env file as OPENAI_API_KEY"
                        ],
                        url: "https://platform.openai.com/account/api-keys"
                    )
                    
                    ServiceHelpCard(
                        title: "RevenueCat API Key",
                        description: "Manages subscription and payment features",
                        steps: [
                            "Visit app.revenuecat.com",
                            "Create a project",
                            "Configure your iOS app",
                            "Get the public SDK key",
                            "Add to your .env file as REVENUECAT_API_KEY"
                        ],
                        url: "https://app.revenuecat.com"
                    )
                    
                    ServiceHelpCard(
                        title: "Firebase Configuration",
                        description: "Provides authentication and data synchronization",
                        steps: [
                            "Visit console.firebase.google.com",
                            "Create or select a project",
                            "Add an iOS app",
                            "Download GoogleService-Info.plist",
                            "Add the plist file to your project"
                        ],
                        url: "https://console.firebase.google.com"
                    )
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Security Note")
                            .font(.headline)
                            .foregroundColor(.orange)
                        
                        Text("Never share your API keys publicly. Store them securely and regenerate them if compromised.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding()
                            .background(Color.orange.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
                .padding()
            }
            .navigationTitle("API Setup Guide")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct ServiceHelpCard: View {
    let title: String
    let description: String
    let steps: [String]
    let url: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                    
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Link(destination: URL(string: url)!) {
                    Image(systemName: "arrow.up.right.square")
                        .foregroundColor(.accentColor)
                }
            }
            
            VStack(alignment: .leading, spacing: 6) {
                ForEach(steps.indices, id: \.self) { index in
                    HStack(alignment: .top, spacing: 8) {
                        Text("\(index + 1).")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .frame(width: 20, alignment: .leading)
                        
                        Text(steps[index])
                            .font(.caption)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct NotificationSettingsView: View {
    @AppStorage("deadlineReminders") private var deadlineReminders = true
    @AppStorage("proposalUpdates") private var proposalUpdates = true
    @AppStorage("newGrants") private var newGrants = true
    @AppStorage("teamActivity") private var teamActivity = true
    
    var body: some View {
        List {
            Section("Reminders") {
                Toggle("Deadline Reminders", isOn: $deadlineReminders)
                Toggle("Proposal Updates", isOn: $proposalUpdates)
            }
            
            Section("Alerts") {
                Toggle("New Grant Matches", isOn: $newGrants)
                Toggle("Team Activity", isOn: $teamActivity)
            }
            
            Section {
                Button("Manage in Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
            }
        }
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DataManagementView: View {
    @State private var showingDeleteConfirmation = false
    @State private var showingExportData = false
    
    var body: some View {
        List {
            Section("Data Management") {
                Button("Export My Data") {
                    showingExportData = true
                }
                
                Button("Clear Cache") {
                    clearCache()
                }
                
                Button("Delete All Data") {
                    showingDeleteConfirmation = true
                }
                .foregroundColor(.red)
            }
            
            Section("Privacy") {
                Link("Privacy Policy", destination: URL(string: AppConfig.privacyPolicyURL)!)
                
                HStack {
                    Text("Data Collection")
                    Spacer()
                    Text("Minimal")
                        .foregroundColor(.green)
                }
                
                HStack {
                    Text("Data Sharing")
                    Spacer()
                    Text("Never")
                        .foregroundColor(.green)
                }
            }
        }
        .navigationTitle("Data & Privacy")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Delete All Data?", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                deleteAllData()
            }
        } message: {
            Text("This will permanently delete all your proposals and saved grants. This action cannot be undone.")
        }
        .sheet(isPresented: $showingExportData) {
            DataExportView()
        }
    }
    
    private func clearCache() {
        URLCache.shared.removeAllCachedResponses()
    }
    
    private func deleteAllData() {
        // Clear Core Data
        // Clear UserDefaults
        // Sign out user
    }
}

struct DataExportView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var exportProgress = 0.0
    @State private var isExporting = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "arrow.down.doc")
                    .font(.system(size: 60))
                    .foregroundColor(.accentColor)
                
                Text("Export Your Data")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Your data will be exported as a ZIP file containing all proposals, grants, and settings.")
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
                
                if isExporting {
                    ProgressView(value: exportProgress)
                        .padding(.horizontal, 40)
                    
                    Text("Exporting... \(Int(exportProgress * 100))%")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    Button(action: startExport) {
                        Label("Start Export", systemImage: "arrow.down.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .padding(.horizontal, 40)
                }
                
                Spacer()
            }
            .padding(.top, 40)
            .navigationTitle("Export Data")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func startExport() {
        isExporting = true
        // Implement data export
    }
}

struct SubscriptionView: View {
    @StateObject private var purchaseManager = PurchaseManager.shared
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Current Status
                    if purchaseManager.isSubscribed {
                        CurrentSubscriptionCard()
                    }
                    
                    // Available Plans
                    VStack(spacing: 16) {
                        Text("Choose Your Plan")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        if let offering = purchaseManager.currentOffering {
                            ForEach(offering.availablePackages) { package in
                                PackageSubscriptionCard(package: package)
                            }
                        } else {
                            ProgressView()
                                .padding()
                        }
                    }
                    .padding()
                    
                    // Restore Purchases
                    Button("Restore Purchases") {
                        Task {
                            try await purchaseManager.restorePurchases()
                        }
                    }
                    .foregroundColor(.accentColor)
                    
                    // Legal Links
                    HStack {
                        Link("Privacy", destination: URL(string: AppConfig.privacyPolicyURL)!)
                        Text("•")
                        Link("Terms", destination: URL(string: AppConfig.termsOfServiceURL)!)
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.bottom)
                }
            }
            .navigationTitle("Premium")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct CurrentSubscriptionCard: View {
    @StateObject private var purchaseManager = PurchaseManager.shared
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "crown.fill")
                .font(.system(size: 40))
                .foregroundColor(.yellow)
            
            Text("Premium Active")
                .font(.title3)
                .fontWeight(.semibold)
            
            if let expirationDate = purchaseManager.customerInfo?.entitlements[Configuration.Entitlements.premium]?.expirationDate {
                Text("Renews \(expirationDate.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.accentColor.opacity(0.1))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}


// MARK: - Enhanced Profile Components

struct ProfileHeaderView: View {
    let user: User?
    let currentTier: SubscriptionTier
    let isSubscribed: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            // Enhanced avatar
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.accentColor, Color.accentColor.opacity(0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 72, height: 72)
                
                if let user = user, let initials = user.initials {
                    Text(initials)
                        .font(.title)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                } else {
                    Image(systemName: "person.fill")
                        .font(.title)
                        .foregroundColor(.white)
                }
                
                if isSubscribed {
                    Circle()
                        .fill(Color.yellow)
                        .frame(width: 24, height: 24)
                        .overlay(
                            Image(systemName: "crown.fill")
                                .font(.caption)
                                .foregroundColor(.white)
                        )
                        .offset(x: 26, y: -26)
                }
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(user?.fullName ?? "Grant Writer")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text(user?.email ?? "user@example.com")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 8) {
                    Image(systemName: isSubscribed ? "crown.fill" : "person.fill")
                        .font(.caption)
                        .foregroundColor(isSubscribed ? .yellow : .secondary)
                    
                    Text(currentTier.displayName)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(isSubscribed ? Color.yellow.opacity(0.2) : Color(.systemGray5))
                        .foregroundColor(isSubscribed ? .yellow : .secondary)
                        .cornerRadius(8)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 12)
    }
}

struct ProfileStatsGrid: View {
    let activeProposals: Int
    let grantsApplied: Int
    let successRate: Int
    let totalFunding: Int
    
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
            StatCard(
                title: "Active Proposals",
                value: "\(activeProposals)",
                icon: "doc.text.fill",
                color: .blue
            )
            
            StatCard(
                title: "Grants Applied",
                value: "\(grantsApplied)",
                icon: "checkmark.circle.fill",
                color: .green
            )
            
            StatCard(
                title: "Success Rate",
                value: "\(successRate)%",
                icon: "chart.line.uptrend.xyaxis",
                color: .orange
            )
            
            StatCard(
                title: "Total Funding",
                value: formatCurrency(totalFunding),
                icon: "dollarsign.circle.fill",
                color: .purple
            )
        }
        .padding(.vertical, 8)
    }
    
    private func formatCurrency(_ amount: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "$0"
    }
}


struct SubscriptionCard: View {
    let isSubscribed: Bool
    let currentTier: SubscriptionTier
    let onManageSubscription: () -> Void
    let onUpgrade: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            if isSubscribed {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Image(systemName: "crown.fill")
                                .foregroundColor(.yellow)
                            Text("Premium Active")
                                .font(.headline)
                                .fontWeight(.semibold)
                        }
                        
                        Text("You have access to all premium features")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Button(action: onManageSubscription) {
                        Text("Manage")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
                .padding(12)
                .background(Color.yellow.opacity(0.1))
                .cornerRadius(12)
            } else {
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Unlock Premium Features")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            Text("Get unlimited AI assistance and advanced features")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    
                    Button(action: onUpgrade) {
                        Label("Upgrade Now", systemImage: "star.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
                .padding(12)
                .background(Color.accentColor.opacity(0.1))
                .cornerRadius(12)
            }
        }
    }
}

struct PackageSubscriptionCard: View {
    let package: Package
    @StateObject private var purchaseManager = PurchaseManager.shared
    @State private var isPurchasing = false
    
    var body: some View {
        VStack(spacing: 12) {
            Text(package.storeProduct.localizedTitle)
                .font(.headline)
            
            Text(package.storeProduct.localizedPriceString)
                .font(.title2)
                .fontWeight(.bold)
            
            let subtitle = package.storeProduct.localizedDescription
            if !subtitle.isEmpty {
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: purchase) {
                if isPurchasing {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                } else {
                    Text("Subscribe")
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(isPurchasing)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.accentColor.opacity(0.3), lineWidth: 1)
        )
        .padding(.horizontal)
    }
    
    private func purchase() {
        isPurchasing = true
        Task {
            do {
                _ = try await purchaseManager.purchase(package: package)
                isPurchasing = false
            } catch {
                isPurchasing = false
                ErrorHandler.shared.handle(error)
            }
        }
    }
}

// Extensions
extension User {
    var initials: String? {
        let components = fullName.components(separatedBy: " ")
        return components.compactMap { $0.first }.map(String.init).joined()
    }
}

// SubscriptionTier already has displayName in the model, no extension needed

// Import for StoreKit
import StoreKit

struct AsyncServiceDetailRow: View {
    let title: String
    let checkAvailability: () async -> (available: Bool, reason: String?)
    
    @State private var isAvailable = false
    @State private var reason: String?
    @State private var isLoading = true
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .fontWeight(.medium)
                
                if let reason = reason {
                    Text(reason)
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
            
            Spacer()
            
            if isLoading {
                ProgressView()
                    .scaleEffect(0.8)
            } else {
                Image(systemName: isAvailable ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundColor(isAvailable ? .green : .red)
            }
        }
        .padding(.vertical, 2)
        .task {
            let result = await checkAvailability()
            isAvailable = result.available
            reason = result.reason
            isLoading = false
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
    }
}