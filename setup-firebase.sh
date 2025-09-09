#!/bin/bash

# Firebase Setup Script for GrantWise
# This script helps configure Firebase for the project

echo "🔥 GrantWise Firebase Setup"
echo "=========================="
echo ""

# Check if Firebase CLI is installed
if ! command -v firebase &> /dev/null; then
    echo "❌ Firebase CLI not found. Installing..."
    npm install -g firebase-tools
else
    echo "✅ Firebase CLI is installed"
fi

echo ""
echo "📋 Follow these steps to complete Firebase setup:"
echo ""
echo "1. Go to https://console.firebase.google.com"
echo "2. Create a new project called 'grantwise-app'"
echo "3. Enable the following services:"
echo "   - Authentication (Email/Password + Sign in with Apple)"
echo "   - Cloud Firestore"
echo "   - Cloud Messaging (for push notifications)"
echo "   - Analytics"
echo ""
echo "4. Add an iOS app with bundle ID: com.legacyai.grantwise"
echo "5. Download GoogleService-Info.plist"
echo "6. Replace GoogleService-Info-Template.plist with your downloaded file"
echo ""
echo "7. Configure Firestore Security Rules (copy from FirebaseService.swift comments)"
echo ""
echo "8. Update .env file with Firebase configuration:"
echo "   FIREBASE_API_KEY=your_api_key"
echo "   FIREBASE_PROJECT_ID=grantwise-app"
echo ""

read -p "Press Enter when you've completed these steps..."

echo ""
echo "🔐 Setting up Firebase project locally..."
firebase login

echo ""
echo "🎯 Initializing Firebase in this directory..."
firebase init

echo ""
echo "✨ Firebase setup complete!"
echo ""
echo "Next steps:"
echo "1. Open Package.swift in Xcode"
echo "2. Add GoogleService-Info.plist to the Xcode project"
echo "3. Build and run the app"
echo ""