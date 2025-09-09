//
//  AuthenticationViewModel.swift
//  GrantWise
//
//  Authentication business logic
//

import SwiftUI
import Combine

@MainActor
class AuthenticationViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var organizationName = ""
    @Published var isLoading = false
    @Published var showError = false
    @Published var errorMessage = ""
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    
    private let firebaseService = FirebaseService.shared
    
    var isFormValid: Bool {
        !email.isEmpty && !password.isEmpty && email.contains("@")
    }
    
    func signIn() async {
        isLoading = true
        showError = false
        
        do {
            try await firebaseService.signIn(email: email, password: password)
            
            // Create local user object
            currentUser = User(
                email: email,
                fullName: "User", // Default name for sign in
                organizationName: "Unknown Organization",
                organizationType: .other,
                subscriptionTier: .free
            )
            
            isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
        
        isLoading = false
    }
    
    func signUp() async {
        guard !organizationName.isEmpty else {
            errorMessage = "Please enter your organization name"
            showError = true
            return
        }
        
        isLoading = true
        showError = false
        
        do {
            try await firebaseService.signUp(
                email: email,
                password: password,
                organizationName: organizationName
            )
            
            // Create local user object
            currentUser = User(
                email: email,
                fullName: "User", // Default name for sign up - can be updated later
                organizationName: organizationName,
                organizationType: .other, // Default to other, user can update in profile
                subscriptionTier: .free
            )
            
            isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
        
        isLoading = false
    }
    
    func forgotPassword() {
        Task {
            do {
                try await firebaseService.resetPassword(email: email)
                errorMessage = "Password reset email sent to \(email)"
                showError = true
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
        }
    }
    
    func signInWithApple() {
        // TODO: Implement Sign in with Apple
        errorMessage = "Sign in with Apple coming soon"
        showError = true
    }
}