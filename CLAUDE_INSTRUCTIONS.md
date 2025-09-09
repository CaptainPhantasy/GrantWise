# 🤖 Claude Implementation Instructions
*Comprehensive guide for Claude to successfully complete GrantWise development tasks*

## 📋 **OVERVIEW**
You are implementing improvements to the GrantWise iOS app - a grant writing SaaS product. The app currently builds successfully and displays a functional UI with TabView navigation, but needs missing components and enhancements to be complete.

**CRITICAL:** The app is already working! Your job is to enhance it without breaking existing functionality.

---

## 🎯 **YOUR MISSION**

### **Primary Objective**
Complete Phase 1 of the development plan to stabilize the core app functionality by adding missing types, views, and sample data.

### **Success Criteria**
- ✅ App continues to build successfully
- ✅ All tab views render without type errors  
- ✅ Navigation works throughout the app
- ✅ Rich sample data displays in UI
- ✅ Zero build warnings

---

## 📚 **REQUIRED READING**
Before starting, you MUST read these files in the codebase:
1. `DEVELOPMENT_LOG.md` - Learn what has already been fixed and how
2. `DEVELOPMENT_PLAN.md` - Understand the complete roadmap
3. `SAFE_DEVELOPMENT_PROTOCOL.md` - Critical safety procedures to follow
4. Current app structure by examining existing files

---

## 🔍 **CODEBASE ANALYSIS TASKS**

### **Step 1: Audit Missing Types**
Search the codebase for undefined types that cause compilation or runtime issues:

```bash
# Find files referencing potentially missing types
grep -r "Collaborator" --include="*.swift" .
grep -r "CollaboratorRole" --include="*.swift" .
grep -r "Permission" --include="*.swift" .
grep -r "GrantDetailView" --include="*.swift" .
grep -r "AIAssistantView" --include="*.swift" .
```

### **Step 2: Identify Current Architecture**
Study the existing structure:
- `Core/Models/` - See how existing models are structured
- `Core/Services/` - Understand service patterns
- `Features/` - Learn the feature organization
- Existing sample data patterns in `Grant.swift`

### **Step 3: Test Current State**
Before making any changes:
- Build the project: `xcodebuild -workspace GrantWise.xcworkspace -scheme GrantWise build`
- Launch in simulator and test each tab
- Document any errors or issues you observe

---

## 🛠️ **PHASE 1 IMPLEMENTATION GUIDE**

### **Task 1.1: Add Missing Data Models** 

#### **1.1.1 Create Collaborator Model**
**File to Create:** `Core/Models/Collaborator.swift`

**Requirements:**
- Follow the existing pattern from `User.swift` and `Grant.swift`
- Include these properties: id, name, email, role, lastActive
- Add `sampleTeam` static property for test data
- Make it conform to `Identifiable`, `Codable`

**Example Structure:**
```swift
import Foundation

struct Collaborator: Identifiable, Codable {
    let id: UUID
    var name: String
    var email: String
    var role: CollaboratorRole
    var lastActive: Date?
    
    init(id: UUID = UUID(), name: String, email: String, role: CollaboratorRole, lastActive: Date? = Date()) {
        self.id = id
        self.name = name
        self.email = email
        self.role = role
        self.lastActive = lastActive
    }
    
    static var sampleTeam: [Collaborator] {
        [
            // Add 3-5 sample collaborators with different roles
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

**After Creating:** Build and test immediately!

#### **1.1.2 Enhance Grant Sample Data**
**File to Modify:** `Core/Models/Grant.swift`

**Action:** Expand `Grant.sampleGrants` to include more realistic data (10-15 grants with varied categories, amounts, deadlines)

### **Task 1.2: Add Missing Views**

#### **1.2.1 Create GrantDetailView**
**File to Create:** `Features/GrantDiscovery/GrantDetailView.swift`

**Requirements:**
- Display comprehensive grant information
- Include Apply button, Favorite toggle
- Show eligibility requirements
- Display deadline countdown
- Follow existing UI patterns from other views

**Example Structure:**
```swift
import SwiftUI

struct GrantDetailView: View {
    let grant: Grant
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Grant header
                    // Amount and deadline
                    // Description
                    // Eligibility requirements
                    // Application button
                }
                .padding()
            }
            .navigationTitle("Grant Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
```

#### **1.2.2 Create AIAssistantView**
**File to Create:** `Features/ProposalWorkspace/AIAssistantView.swift`

**Requirements:**
- Placeholder for AI writing assistance
- Accept section parameter
- Include generate and close buttons
- Show loading states

### **Task 1.3: Fix Sample Data Issues**

#### **1.3.1 Verify Deadline Sample Data**
**File to Check:** `Features/Timeline/TimelineView.swift`
- Ensure `Deadline.sampleDeadlines` has sufficient test data
- Add more variety in deadline types and dates

#### **1.3.2 Test Data Display**
- Launch app and navigate to each tab
- Verify sample data displays properly
- Check for empty states and loading indicators

### **Task 1.4: Address Build Warnings**

#### **1.4.1 Scan for Warnings**
```bash
xcodebuild -workspace GrantWise.xcworkspace -scheme GrantWise build 2>&1 | grep "warning:"
```

#### **1.4.2 Fix Common Issues**
- Unused imports
- Deprecated API usage
- Force unwrapping that should be optional binding
- Missing case handling in switch statements

---

## ⚠️ **CRITICAL SAFETY REMINDERS**

### **MANDATORY Before Every Change:**
1. Create git checkpoint: `git add -A && git commit -m "CHECKPOINT: Before [change description]"`
2. Verify current build works
3. Make minimal change only
4. Test immediately after change
5. Document the change in DEVELOPMENT_LOG.md

### **If Anything Breaks:**
```bash
# IMMEDIATE ROLLBACK:
git reset --hard HEAD~1

# Then analyze what went wrong and try smaller change
```

### **Testing Checklist After Each Change:**
- [ ] Build succeeds without errors
- [ ] App launches in simulator
- [ ] All tabs are accessible
- [ ] No new crashes or console errors
- [ ] Previously working features still work

---

## 📝 **DOCUMENTATION REQUIREMENTS**

### **Update DEVELOPMENT_LOG.md After Each Fix:**
Add entry with this format:

```markdown
#### N. **[Issue Type] - [Brief Description]**
**Symptoms:** [What was broken/missing]
**Root Cause:** [Why it was broken]
**Solution Applied:** [What you changed]
```swift
[Code changes if applicable]
```
**Files Modified:** [List of files changed]
**Status:** ✅ Fixed - [Brief verification description]
```

### **Git Commit Messages:**
Use this format:
```
✅ [TASK X.X]: Brief description

- Added: [what was added]
- Fixed: [what was fixed]
- Files: [main files changed]
- Tested: [how you verified it works]
```

---

## 🎯 **PHASE 1 COMPLETION CRITERIA**

You have successfully completed Phase 1 when:

### **Build Quality:**
- [ ] `xcodebuild` completes with "BUILD SUCCEEDED"
- [ ] Zero compiler errors
- [ ] Minimal compiler warnings (document any that remain)

### **App Functionality:**
- [ ] App launches without crashes
- [ ] All 5 tabs render correctly (Discover, Proposals, Timeline, Team, Profile)
- [ ] Sample data displays in all views
- [ ] Navigation between views works
- [ ] No console crash messages

### **Code Quality:**
- [ ] All new types follow existing patterns
- [ ] Proper error handling maintained
- [ ] Sample data is realistic and comprehensive
- [ ] Code is well-documented with comments

### **Documentation:**
- [ ] DEVELOPMENT_LOG.md updated with all changes
- [ ] Git history shows clear, focused commits
- [ ] All fixes are documented for future reference

---

## 🚀 **GETTING STARTED CHECKLIST**

1. [ ] Read all documentation files (DEVELOPMENT_LOG.md, DEVELOPMENT_PLAN.md, SAFE_DEVELOPMENT_PROTOCOL.md)
2. [ ] Build current project to establish baseline
3. [ ] Test app in simulator to understand current functionality
4. [ ] Audit codebase for missing types using grep commands
5. [ ] Create initial git checkpoint
6. [ ] Start with Task 1.1.1 (Collaborator model) as it's the most critical
7. [ ] Follow the safe development protocol religiously
8. [ ] Document every change immediately

---

## 🆘 **WHEN TO ASK FOR HELP**

**Stop and request assistance if:**
- Build fails more than twice in a row
- App crashes on launch after your changes
- You're unsure about architectural decisions
- Complex type dependencies seem overwhelming
- Git rollback doesn't restore working state

**Remember:** It's better to ask for help early than to break the working app!

---

**Success Mantra: "One small change, test immediately, document everything."**

*Ready to begin? Start with reading the existing documentation, then proceed with Task 1.1.1!*

*Last Updated: 2025-09-09*
