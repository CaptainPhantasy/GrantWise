# WARP Agent Instructions - GrantWise iOS App

## 🎯 Mission Brief
Complete the GrantWise iOS app cleanup, resolve Xcode build issues, and launch in iPhone 16 Pro simulator for testing.

## 📱 Project Overview
- **App Name**: GrantWise
- **Type**: iOS SwiftUI App (Grant Writing SaaS)
- **Bundle ID**: `com.legacyai.grantwise`
- **Target**: iOS 17+
- **Status**: Code complete, needs Xcode configuration fixes

## 🚨 Current Issues to Fix

### 1. Xcode Build Errors
```
Invalid Exclude '/Volumes/Storage/Development/GrantWise/*.sh': File not found
Invalid Exclude '/Volumes/Storage/Development/GrantWise/*.md': File not found
```

### 2. Package Loading
- Package 'grantwise' succeeded but has warnings
- Need to ensure proper Swift Package Manager configuration

### 3. Missing Xcode Project File
- Need to generate proper .xcodeproj or use SPM directly

## 📂 Project Structure
```
/Volumes/Storage/Development/GrantWise/
├── Package.swift              # Swift Package Manager config
├── GrantWiseApp.swift         # Main app entry
├── GoogleService-Info.plist   # Firebase config (needs Xcode import)
├── .env                       # API keys configured
├── Core/
│   ├── Models/               # Data models
│   ├── Services/             # API services
│   └── Extensions/
├── Features/
│   ├── Authentication/       # Login/Signup
│   ├── GrantDiscovery/      # Browse grants
│   ├── ProposalWorkspace/   # AI writing
│   ├── ComplianceChecker/   # 47-point validation
│   ├── Paywall/             # RevenueCat
│   └── [other features]
└── Resources/
    └── AppIcon.appiconset/

```

## 🔧 Required Fixes

### 1. Clean Package.swift
Remove problematic excludes and ensure proper structure:
```swift
// Current excludes causing issues - need specific files not wildcards
exclude: [
    "AgentOutputs",
    "agents", 
    "Shared",
    // List specific .sh and .md files instead of wildcards
]
```

### 2. Add iOS App Target
The current Package.swift creates a library. Need iOS app target:
```swift
products: [
    .library(name: "GrantWise", targets: ["GrantWise"])
    // Should be: .iOSApplication(name: "GrantWise", targets: ["GrantWise"])
]
```

### 3. Configure Info.plist
Ensure Info.plist is properly referenced:
- Location: `/Volumes/Storage/Development/GrantWise/SupportingFiles/Info.plist`
- Add to target resources

### 4. Missing Model Files Check
Verify all referenced types exist:
- `User` model
- `Proposal` model  
- `ProposalSection` model
- `SubscriptionTier` enum

## 🚀 Steps to Complete

### Step 1: Fix Package.swift
1. Remove wildcard excludes
2. Add proper product type for iOS app
3. Ensure resources are correctly specified

### Step 2: Add Missing Files
Create any missing model files referenced in the code:
- Check for undefined types in GrantWiseApp.swift
- Ensure all ViewModels have their models

### Step 3: Xcode Configuration
1. Open with: `open Package.swift`
2. Clean build folder: `Cmd + Shift + K`
3. Reset package caches: File → Packages → Reset Package Caches
4. Add GoogleService-Info.plist to project (drag into Xcode)

### Step 4: Build & Run
1. Select scheme: GrantWise
2. Select destination: iPhone 16 Pro
3. Build: `Cmd + B`
4. Run: `Cmd + R`

## 🔑 API Keys Status
✅ All configured in .env and code:
- OpenAI API Key: Configured
- RevenueCat API Key: Configured
- Firebase: GoogleService-Info.plist ready
- Apple Team ID: 48333NVTJ6

## 📱 Testing Checklist

### Launch Tests
- [ ] App launches without crash
- [ ] Shows authentication screen
- [ ] No missing asset errors

### Authentication Flow
- [ ] Sign up with email works
- [ ] Sign in works
- [ ] Error messages display correctly
- [ ] Password reset flow

### Core Features
- [ ] Grant discovery loads (mock data fine)
- [ ] Can create new proposal
- [ ] AI generation triggers paywall
- [ ] RevenueCat paywall displays

### UI/UX
- [ ] Tab navigation works
- [ ] All screens accessible
- [ ] No layout issues on iPhone 16 Pro
- [ ] Dark mode support

## 🛠 Debug Commands

### Check Swift Package
```bash
cd /Volumes/Storage/Development/GrantWise
swift package describe
swift package show-dependencies
```

### Build from Terminal
```bash
xcodebuild -scheme GrantWise -destination 'platform=iOS Simulator,name=iPhone 16 Pro' build
```

### List Available Simulators
```bash
xcrun simctl list devices
```

## 🎯 Success Criteria
1. App builds without errors
2. Launches in iPhone 16 Pro simulator
3. Authentication screen displays
4. Can navigate through basic flows
5. No crashes or major UI issues

## 💡 Tips for WARP Agent
- Focus on Package.swift fixes first
- Use `swift package` commands to validate
- Check for missing imports in Swift files
- Ensure all referenced types are defined
- Test incrementally - get build working before features

## 🔗 MCP Tool Reference
If using the iOS Migration MCP tool:
```
https://server.smithery.ai/@chenyeju295/ios_migration_mcp/mcp
```

Key capabilities:
- Swift code analysis
- Xcode project management  
- iOS-specific migrations
- SwiftUI optimization

## 📞 Support Context
- Project initiated by multi-agent system (8 Claude agents)
- Phase 1: Core implementation (complete)
- Phase 2: Production setup (current)
- Target: $6k MRR in 6 months with 300 users

---

**WARP Agent Action Items**:
1. Fix Package.swift configuration
2. Resolve all build errors
3. Launch app in iPhone 16 Pro simulator
4. Document any remaining issues
5. Prepare for TestFlight submission

Good luck! The app is 95% complete - just needs the final Xcode configuration polish. 🚀