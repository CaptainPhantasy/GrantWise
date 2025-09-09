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
            
            Section("AI Settings") {
                Picker("AI Model", selection: $aiModel) {
                    Text("GPT-4o Mini").tag("gpt-4o-mini")
                    Text("GPT-4o").tag("gpt-4o")
                    Text("GPT-4 Turbo").tag("gpt-4-turbo")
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