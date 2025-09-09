# 🚀 Claude Development Prompt
*Complete instructions for executing GrantWise iOS app improvements*

## 🎯 **MISSION BRIEF**

You are tasked with completing Phase 1 of the GrantWise iOS app development. This is a **grant writing SaaS product** that helps users discover grants, write proposals with AI assistance, and manage their grant application process.

**CURRENT STATUS:** ✅ App builds successfully and displays functional UI with TabView navigation
**YOUR GOAL:** Add missing components to make all features work properly

---

## 🔥 **IMMEDIATE ACTION REQUIRED**

### **READ THESE FILES FIRST (MANDATORY):**
1. **`DEVELOPMENT_LOG.md`** - Critical fixes already applied and solutions used
2. **`SAFE_DEVELOPMENT_PROTOCOL.md`** - Mandatory safety procedures to prevent breaking the app
3. **`DEVELOPMENT_PLAN.md`** - Complete roadmap and Phase 1 tasks  
4. **`CLAUDE_INSTRUCTIONS.md`** - Detailed implementation guide

### **UNDERSTAND THE ARCHITECTURE:**
- This is a Tuist-managed iOS project using SwiftUI
- Uses Firebase (currently in defensive offline mode)
- Uses RevenueCat for payments  
- Uses OpenAI for AI features
- Organized into Core (Models/Services) and Features

---

## 🛡️ **CRITICAL SAFETY RULES**

**⚠️ THE APP IS ALREADY WORKING - DO NOT BREAK IT!**

### **MANDATORY BEFORE EVERY CHANGE:**
```bash
# 1. Create checkpoint
git add -A && git commit -m "CHECKPOINT: Before [what you're changing]"

# 2. Verify build works
xcodebuild -workspace GrantWise.xcworkspace -scheme GrantWise build

# 3. Make ONE SMALL CHANGE only
# 4. Test immediately
# 5. Document in DEVELOPMENT_LOG.md
```

### **IF ANYTHING BREAKS:**
```bash
git reset --hard HEAD~1  # IMMEDIATE ROLLBACK
```

---

## 🎯 **PHASE 1 TASKS - EXECUTE IN ORDER**

### **Task 1.1: Add Missing Data Models**

#### **1.1.1 Create Collaborator Model** ⭐ START HERE
**File:** `Core/Models/Collaborator.swift`
**Problem:** TeamView references undefined `Collaborator` type
**Solution:** Create complete model with sample data

**Code Template:**
```swift
import Foundation

struct Collaborator: Identifiable, Codable {
    let id: UUID
    var name: String
    var email: String
    var role: CollaboratorRole
    var lastActive: Date?
    
    static var sampleTeam: [Collaborator] {
        [
            Collaborator(name: "Sarah Johnson", email: "sarah@nonprofit.org", role: .owner),
            Collaborator(name: "Mike Chen", email: "mike@nonprofit.org", role: .editor),
            Collaborator(name: "Lisa Davis", email: "lisa@consultant.com", role: .reviewer),
            // Add 2-3 more with variety
        ]
    }
}

enum CollaboratorRole: String, CaseIterable, Codable {
    case owner = "Owner"
    case editor = "Editor" 
    case reviewer = "Reviewer"
    case viewer = "Viewer"
}

enum Permission: String, CaseIterable {
    case read = "View proposals"
    case write = "Edit proposals"
    case delete = "Delete proposals"
    case share = "Share proposals"
    case export = "Export proposals"
}
```

**After Creating:** Build and test Team tab immediately!

#### **1.1.2 Enhance Grant Sample Data**
**File:** `Core/Models/Grant.swift`
**Problem:** Limited sample data in UI
**Solution:** Expand `Grant.sampleGrants` to 10-15 realistic entries

### **Task 1.2: Add Missing Views**

#### **1.2.1 Create GrantDetailView**
**File:** `Features/GrantDiscovery/GrantDetailView.swift`
**Problem:** GrantDiscoveryView references undefined view
**Solution:** Create detailed grant display view

#### **1.2.2 Create AIAssistantView**  
**File:** `Features/ProposalWorkspace/AIAssistantView.swift`
**Problem:** ProposalWorkspaceView references undefined view
**Solution:** Create placeholder AI assistant interface

### **Task 1.3: Fix Sample Data Issues**
- Verify all sample data displays properly
- Add more variety to test different UI states
- Test empty states and loading indicators

### **Task 1.4: Address Build Warnings**
- Scan for compiler warnings
- Fix unused imports, force unwrapping, deprecated APIs
- Achieve clean build output

---

## 🔍 **DEBUGGING METHODOLOGY**

### **Before Starting:**
```bash
# Audit missing types
grep -r "Collaborator" --include="*.swift" .
grep -r "CollaboratorRole" --include="*.swift" .
grep -r "GrantDetailView" --include="*.swift" .
grep -r "AIAssistantView" --include="*.swift" .
```

### **Test Each Tab:**
1. **Discover Tab** - Should show grants with search/filter
2. **Proposals Tab** - Shows "No Proposals Yet" empty state  
3. **Timeline Tab** - Shows deadline cards
4. **Team Tab** - Should show collaborators (will work after Task 1.1.1)
5. **Profile Tab** - Shows user profile with settings

### **Verify Success:**
- All tabs render without crashes
- Sample data displays properly
- Navigation between views works
- Console shows no critical errors

---

## 📝 **DOCUMENTATION REQUIREMENTS**

### **Update DEVELOPMENT_LOG.md After Each Fix:**
```markdown
#### [Task Number]. **[Component] - [Brief Description]**
**Symptoms:** [What was broken]
**Root Cause:** [Why it was broken] 
**Solution Applied:** [What you added/changed]
**Files Modified:** [List files]
**Status:** ✅ Fixed - [How you verified it works]
```

### **Git Commit Format:**
```
✅ [TASK 1.X]: Brief description

- Added: [new components]
- Fixed: [resolved issues]
- Files: [main files changed]
- Tested: [verification performed]
```

---

## 🎯 **SUCCESS CRITERIA**

**Phase 1 is complete when:**
- [ ] Build succeeds with zero errors
- [ ] All 5 tabs render correctly  
- [ ] Sample data displays in all views
- [ ] Navigation works throughout app
- [ ] Team tab shows collaborators
- [ ] Grant discovery shows detailed views
- [ ] Console shows minimal warnings
- [ ] DEVELOPMENT_LOG.md updated
- [ ] Git history shows focused commits

---

## 🚨 **ERROR RECOVERY PROCEDURES**

### **Common Issues & Solutions:**

**Build Fails:**
1. `git reset --hard HEAD~1` (rollback)
2. Check exact error message
3. Make smaller, more focused change
4. Build again

**App Crashes:**
1. `git reset --hard HEAD~1` (rollback)
2. Check console crash log
3. Fix specific crash cause
4. Test in smaller increments

**Type Not Found:**
1. Check import statements
2. Verify file is in correct directory
3. Ensure file is added to Xcode project
4. Build clean if necessary

---

## 🎮 **EXECUTION STRATEGY**

### **Start Simple, Build Confidence:**
1. **Read all documentation** (15 minutes)
2. **Test current app** (5 minutes)
3. **Create Collaborator model** (30 minutes)
4. **Test Team tab works** (5 minutes)
5. **Create GrantDetailView** (45 minutes)  
6. **Test Discovery navigation** (5 minutes)
7. **Continue with remaining tasks**

### **Maintain Momentum:**
- Commit after each successful task
- Document immediately
- Test frequently
- Ask for help if stuck

---

## 💡 **PRO TIPS FOR SUCCESS**

1. **Follow Existing Patterns** - Study how current models/views are structured
2. **Start with Minimal Implementation** - Get it working, then enhance
3. **Test Immediately** - Never batch multiple changes
4. **Use Sample Data Liberally** - Rich test data improves UI validation
5. **Keep Commits Focused** - One fix per commit for easy rollback

---

## 🎬 **YOUR FIRST ACTION**

**Right now, execute these commands:**

```bash
# 1. Read the documentation files
cat DEVELOPMENT_LOG.md
cat SAFE_DEVELOPMENT_PROTOCOL.md  
cat DEVELOPMENT_PLAN.md

# 2. Test current build
xcodebuild -workspace GrantWise.xcworkspace -scheme GrantWise build

# 3. Check for missing types
grep -r "Collaborator" --include="*.swift" .

# 4. Create checkpoint
git add -A && git commit -m "CHECKPOINT: Starting Phase 1 implementation"

# 5. Start with Task 1.1.1 - Create Core/Models/Collaborator.swift
```

---

**Remember: The app already works! Your job is to make it work even better. Take it one small step at a time, test everything, and document your progress.**

🚀 **Ready? Begin with Task 1.1.1 - Create the Collaborator model!**

*Success depends on following the safety protocol religiously. You've got this!*
