# GrantWise - Xcode Setup Instructions

## ✅ API Keys Already Configured

- **OpenAI API Key**: ✓ Added to .env
- **RevenueCat API Key**: ✓ Updated in PurchaseManager.swift
- **Firebase Config**: ✓ GoogleService-Info.plist created
- **Apple Team ID**: 4N9QL57XD2

## 🚀 Steps to Build & Run in Xcode

### 1. Open the Project
```bash
cd /Volumes/Storage/Development/GrantWise
open Package.swift
```

### 2. Wait for Package Resolution
- Xcode will automatically download:
  - Firebase SDK
  - RevenueCat SDK
  - Nuke (image loading)
- This may take 2-5 minutes on first open

### 3. Add GoogleService-Info.plist to Xcode
1. In Xcode's left sidebar, right-click on the "GrantWise" folder
2. Select "Add Files to GrantWise..."
3. Navigate to `/Volumes/Storage/Development/GrantWise/GoogleService-Info.plist`
4. Make sure:
   - ✅ "Copy items if needed" is checked
   - ✅ "Add to targets: GrantWise" is checked
5. Click "Add"

### 4. Configure Signing & Capabilities
1. Click on the project name (top of left sidebar)
2. Select "GrantWise" target
3. Go to "Signing & Capabilities" tab
4. Configure:
   - Team: Select your team (4N9QL57XD2)
   - Bundle Identifier: `com.legacyai.grantwise`
   - ✅ Automatically manage signing

### 5. Add Required Capabilities
Still in "Signing & Capabilities", click "+ Capability" and add:
- ✅ Push Notifications
- ✅ Sign in with Apple
- ✅ In-App Purchase
- ✅ Background Modes (check: Remote notifications, Background fetch)

### 6. Select Target Device
- In the toolbar, select an iPhone simulator (e.g., iPhone 15 Pro)
- Or connect your physical iPhone for testing

### 7. Build and Run
- Press `Cmd + R` or click the Play button
- First build may take 3-5 minutes

## 📱 What You'll See

1. **Launch**: App opens with authentication screen
2. **Sign Up**: Create a test account with any email
3. **Grant Discovery**: Browse mock grants (Grants.gov integration ready)
4. **Create Proposal**: Test the AI generation (using your OpenAI key)
5. **Paywall**: Triggered when generating AI content

## 🔧 Common Issues & Fixes

### "No such module 'FirebaseCore'"
- Wait for package resolution to complete
- Product → Clean Build Folder (Cmd+Shift+K)
- Quit and restart Xcode

### "GoogleService-Info.plist not found"
- Make sure you added it to the Xcode project (not just the folder)
- It should appear in Xcode's file navigator

### "Signing for GrantWise requires a development team"
- Select your team in Signing & Capabilities
- May need to sign in with Apple ID in Xcode preferences

## 📝 Next Steps After Successful Build

### 1. Configure RevenueCat Products
1. Go to https://app.revenuecat.com
2. Create these products in App Store Connect first:
   - `grantwise_monthly` → $19.99/month
   - `grantwise_annual` → $199/year
   - `grantwise_lifetime` → $499 one-time
3. Link them in RevenueCat dashboard

### 2. Set Up TestFlight
1. Product → Archive
2. Distribute App → App Store Connect
3. Upload to TestFlight
4. Add internal testers

### 3. Create App Store Assets
- App Icon (1024x1024)
- Screenshots:
  - 6.7" (1290 × 2796)
  - 6.5" (1284 × 2778)
  - 5.5" (1242 × 2208)

## 🎯 Testing Checklist

- [ ] Authentication works (sign up/sign in)
- [ ] Grant discovery loads
- [ ] Can create a new proposal
- [ ] AI generation triggers paywall
- [ ] RevenueCat paywall appears
- [ ] Push notifications permission requested
- [ ] Sign in with Apple configured

## 💡 Development Tips

1. **Test on Real Device**: Subscriptions work better on physical devices
2. **Use Sandbox Account**: Create test account in App Store Connect
3. **Check Console**: View logs with Cmd+Shift+Y
4. **Clean Build**: If issues arise, clean with Cmd+Shift+K

---

**Ready to build!** Open Xcode and follow the steps above. The app is fully configured with your API keys and ready to run. 🚀