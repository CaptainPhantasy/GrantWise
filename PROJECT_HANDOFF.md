# GrantWise Project Handoff Documentation
## Complete Context for Next Chat Session

### Project Overview
**App Name**: GrantWise  
**Type**: iOS SaaS Application (SwiftUI)  
**Purpose**: AI-powered grant writing app that transforms 28-hour proposals into 34-minute reviews  
**Target Users**: Community advocates (teachers, veterans, local organizers)  
**Revenue Model**: $19.99/month or $199/year subscription  
**Current Status**: Phase 1 Complete (87% - Core app built by 8 agents)

### Project Location
```bash
/Volumes/Storage/Development/GrantWise/
```

### Architecture Overview
- **Platform**: iOS 17+ (SwiftUI)
- **Architecture**: MVVM with @Observable
- **Backend**: Firebase + OpenAI API
- **Monetization**: RevenueCat
- **Language**: Swift 6.0+

### Completed Components (Phase 1)
1. ✅ Market Analysis (286 lines)
2. ✅ Data Models (490 lines)
3. ✅ AI Prompt Library (140 lines)
4. ✅ SwiftUI App Structure (Complete)
5. ✅ Paywall Implementation (574 lines)
6. ✅ 47-Point Compliance Engine (792 lines)
7. ✅ Community Features (374 lines)
8. ✅ Launch Strategy (463 lines)

**Total**: 9,017 lines of Swift code across 24 files

### Directory Structure
```
GrantWise/
├── Core/
│   ├── Models/          # Grant, Proposal, User models
│   ├── ViewModels/      # MVVM view models
│   ├── Services/        # OpenAIService, PurchaseManager
│   └── Extensions/
├── Features/
│   ├── GrantDiscovery/  # Grant search & filtering
│   ├── ProposalWorkspace/ # AI-powered writing
│   ├── ComplianceChecker/ # 47-point validation
│   ├── Timeline/        # Deadline management
│   ├── TeamHub/         # Collaboration
│   ├── Paywall/         # Monetization
│   ├── Onboarding/      # User onboarding
│   ├── Profile/         # User settings
│   └── Settings/
├── Resources/           # Assets, animations
├── Shared/              # Agent communication files
├── AgentOutputs/        # Individual agent deliverables
├── agents/              # Agent scripts
├── .env                 # Environment variables (NEEDS NEW API KEY)
└── GrantWiseApp.swift   # Main app file
```

### Critical Files
- `GrantWiseApp.swift` - App entry point with tab navigation
- `Core/Services/OpenAIService.swift` - AI integration
- `Core/Services/PurchaseManager.swift` - RevenueCat setup
- `Features/ProposalWorkspace/ProposalWorkspaceView.swift` - Main workspace
- `Features/ComplianceChecker/ComplianceCheckView.swift` - Validation system
- `AgentOutputs/Agent5/paywall-flow.swift` - Monetization with A/B testing

### Dependencies (Package.swift needed)
```swift
dependencies: [
    .package(url: "https://github.com/RevenueCat/purchases-ios.git", from: "5.0.0"),
    .package(url: "https://github.com/firebase/firebase-ios-sdk.git", from: "11.0.0"),
    .package(url: "https://github.com/kean/Nuke.git", from: "12.0.0"),
]
```

### Installed MCPs
- **XcodeBuildMCP**: Installed via `npx @smithery/cli@latest`
  - Key: cfc8deb6-86e3-49f9-9452-66a8d2b49f74
  - Used for building and running in Xcode simulator

### Environment Variables (.env)
```
OPENAI_API_KEY=sk-svcacct-[EXPOSED - NEEDS REGENERATION]
OPENAI_MODEL=gpt-4o-mini
REVENUECAT_API_KEY=[NEEDS REAL KEY]
FIREBASE_API_KEY=[NEEDS CONFIGURATION]
```

### Phase 2 Requirements (Current)
1. **Add real grant data sources** (Grants.gov API integration)
2. **Complete empty function implementations**
3. **Add error handling for network failures**
4. **Configure RevenueCat with real API key**
5. **Add Privacy Policy and Terms of Service URLs**
6. **Create Xcode project file** (.xcodeproj)

### Key Market Findings
- **Blue ocean opportunity**: First true iOS grant writing app
- **Competitors**: All web-based or enterprise-focused
- **Pricing**: $9.99-19.99/month sweet spot
- **Target**: Individual advocates, not professional grant writers

### User Personas
1. **Maria** - Elementary teacher seeking literacy funding
2. **Darnell** - Urban farmer expanding community garden
3. **Tasha** - Single mother advocating for financial literacy
4. **James** - Veteran creating mental health support groups
5. **Sophia** - Recent grad launching STEM programs

### Magic Moment
When users see their first AI-generated grant section that sounds professional - this triggers the paywall at the perfect psychological moment.

### Multi-Agent System
8 specialized Claude agents built this in parallel:
1. Market Validator
2. Data Architect
3. AI Prompt Engineer
4. SwiftUI Developer
5. Paywall Optimizer
6. Compliance Engine Builder
7. Community Builder
8. Launch Strategist

Communication via `Shared/status.log` and handoff files.

### Monitoring Tools
- `./orchestrator.sh` - Dashboard showing agent progress
- `./monitor.sh` - Real-time status monitoring
- `Shared/workflow.md` - Complete project plan

### Next Steps for New Chat
1. Generate new OpenAI API key (current one exposed)
2. Create Xcode project file
3. Implement Grants.gov API integration
4. Complete empty function stubs
5. Add comprehensive error handling
6. Configure RevenueCat with production keys
7. Host privacy policy and terms
8. Prepare for TestFlight submission

### Success Metrics
- Target: 300 users @ $19.99/mo = $6k MRR in 6 months
- Conversion: 30% trial-to-paid
- Retention: <5% monthly churn
- App Store rating: >4.7 stars

### Commands to Continue
```bash
cd /Volumes/Storage/Development/GrantWise
./orchestrator.sh  # View progress
open .  # Open in Finder
```

### CRITICAL SECURITY NOTE
The OpenAI API key in .env is exposed and must be regenerated before any further development.

---
*This handoff document contains everything needed to continue the GrantWise project in a new chat session.*