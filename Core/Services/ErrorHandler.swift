//
//  ErrorHandler.swift
//  GrantWise
//
//  Centralized error handling and user feedback
//

import SwiftUI
import Combine

// MARK: - Error Handler
@MainActor
class ErrorHandler: ObservableObject {
    static let shared = ErrorHandler()
    
    @Published var currentError: GrantWiseError?
    @Published var showError = false
    @Published var isLoading = false
    
    private var errorQueue: [GrantWiseError] = []
    private var cancellables = Set<AnyCancellable>()
    
    private init() {}
    
    func handle(_ error: Error) {
        let grantWiseError: GrantWiseError
        
        if let gwError = error as? GrantWiseError {
            grantWiseError = gwError
        } else {
            grantWiseError = .genericError
        }
        
        errorQueue.append(grantWiseError)
        
        if currentError == nil {
            showNextError()
        }
        
        // Log error for analytics
        logError(grantWiseError)
    }
    
    func showNextError() {
        guard !errorQueue.isEmpty else {
            currentError = nil
            showError = false
            return
        }
        
        currentError = errorQueue.removeFirst()
        showError = true
    }
    
    func dismissError() {
        showError = false
        
        // Show next error after a brief delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.showNextError()
        }
    }
    
    private func logError(_ error: GrantWiseError) {
        #if DEBUG
        print("🔴 Error: \(error.localizedDescription)")
        #endif
        
        // In production, log to analytics service
        // Analytics.logEvent("error_occurred", parameters: [
        //     "error_type": String(describing: error),
        //     "error_message": error.localizedDescription
        // ])
    }
}

// MARK: - Error Alert Modifier
struct HandleErrorsModifier: ViewModifier {
    @ObservedObject var errorHandler = ErrorHandler.shared
    
    func body(content: Content) -> some View {
        content
            .alert("Error", isPresented: $errorHandler.showError, presenting: errorHandler.currentError) { _ in
                Button("OK") {
                    errorHandler.dismissError()
                }
            } message: { error in
                Text(error.localizedDescription)
            }
    }
}

extension View {
    func handleErrors() -> some View {
        modifier(HandleErrorsModifier())
    }
}