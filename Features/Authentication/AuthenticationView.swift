//
//  AuthenticationView.swift
//  GrantWise
//
//  Sign in and sign up interface
//

import SwiftUI

struct AuthenticationView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = AuthenticationViewModel()
    @State private var isSignUp = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 30) {
                    // Logo and tagline
                    headerSection
                    
                    // Form fields
                    formSection
                    
                    // Action button
                    actionButton
                    
                    // Toggle sign in/up
                    toggleAuthMode
                    
                    // Social sign in options
                    socialSignInSection
                }
                .padding()
            }
            .navigationBarHidden(true)
            .alert("Authentication Error", isPresented: $viewModel.showError) {
                Button("OK") { }
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }
    
    // MARK: - Components
    private var headerSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("GrantWise")
                .font(.largeTitle.bold())
            
            Text("Transform 28-hour proposals into 34-minute reviews")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 40)
    }
    
    private var formSection: some View {
        VStack(spacing: 20) {
            // Email field
            TextField("Email", text: $viewModel.email)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
                .autocorrectionDisabled()
            
            // Password field
            SecureField("Password", text: $viewModel.password)
                .textFieldStyle(.roundedBorder)
            
            // Organization name for sign up
            if isSignUp {
                TextField("Organization Name", text: $viewModel.organizationName)
                    .textFieldStyle(.roundedBorder)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
            
            // Forgot password
            if !isSignUp {
                HStack {
                    Spacer()
                    Button("Forgot Password?") {
                        viewModel.forgotPassword()
                    }
                    .font(.caption)
                    .foregroundColor(.accentColor)
                }
            }
        }
        .animation(.easeInOut, value: isSignUp)
    }
    
    private var actionButton: some View {
        Button {
            Task {
                if isSignUp {
                    await viewModel.signUp()
                } else {
                    await viewModel.signIn()
                }
                
                if viewModel.isAuthenticated {
                    appState.signIn(user: viewModel.currentUser!)
                }
            }
        } label: {
            HStack {
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                } else {
                    Text(isSignUp ? "Create Account" : "Sign In")
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.accentColor)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
        .disabled(viewModel.isLoading || !viewModel.isFormValid)
    }
    
    private var toggleAuthMode: some View {
        HStack {
            Text(isSignUp ? "Already have an account?" : "New to GrantWise?")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Button(isSignUp ? "Sign In" : "Sign Up") {
                withAnimation {
                    isSignUp.toggle()
                }
            }
            .font(.subheadline.weight(.semibold))
        }
    }
    
    private var socialSignInSection: some View {
        VStack(spacing: 16) {
            HStack {
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(.gray.opacity(0.3))
                
                Text("or")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(.gray.opacity(0.3))
            }
            
            // Sign in with Apple
            Button {
                viewModel.signInWithApple()
            } label: {
                HStack {
                    Image(systemName: "apple.logo")
                    Text("Continue with Apple")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.black)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
        }
        .padding(.top, 20)
    }
}