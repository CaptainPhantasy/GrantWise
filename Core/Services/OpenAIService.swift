//
//  OpenAIService.swift
//  GrantWise
//
//  Secure API wrapper for OpenAI integration with comprehensive error handling
//

import Foundation
import SwiftUI

// MARK: - OpenAI Service
@MainActor
class OpenAIService: ObservableObject {
    static let shared = OpenAIService()
    
    @Published var isAvailable = false
    @Published var isOfflineMode = false
    
    private let baseURL = "https://api.openai.com/v1/chat/completions"
    private var currentConfiguration: OpenAIConfiguration?
    
    private init() {
        refreshConfiguration()
    }
    
    private func refreshConfiguration() {
        currentConfiguration = APIConfiguration.shared.getOpenAIConfiguration()
        isAvailable = currentConfiguration != nil
        isOfflineMode = !isAvailable
        
        if !isAvailable {
            print("⚠️ OpenAI service not available - API key status: \(APIConfiguration.shared.validateOpenAIKey())")
        } else {
            print("✅ OpenAI service configured and available")
        }
    }
    
    // Generate grant section
    func generateSection(
        type: SectionType,
        userInput: String,
        grantDetails: Grant
    ) async throws -> String {
        
        // Check if service is available
        guard let config = currentConfiguration else {
            throw GrantWiseError.apiKeyInvalid
        }
        
        // Check subscription requirements
        if !PurchaseManager.shared.checkFeatureAccess(.aiProposalGeneration) {
            throw GrantWiseError.subscriptionRequired
        }
        
        let prompt = PromptLibrary.shared.getPrompt(for: type)
        let systemMessage = """
        You are a professional grant writer helping community advocates secure funding.
        Write in a clear, compelling, professional tone that maintains the user's authentic voice.
        Follow standard grant writing best practices.
        """
        
        let userMessage = """
        Grant Details:
        - Funder: \(grantDetails.funder ?? "Unknown")
        - Amount: \(grantDetails.fundingAmountRange ?? "Not specified")
        - Focus: \(grantDetails.summary ?? "Not specified")
        
        User Input: \(userInput)
        
        Section to Write: \(type.rawValue)
        """
        
        let requestBody: [String: Any] = [
            "model": config.model,
            "messages": [
                ["role": "system", "content": systemMessage],
                ["role": "user", "content": prompt + "\n\n" + userMessage]
            ],
            "max_tokens": 2000,
            "temperature": 0.7
        ]
        
        do {
            var request = URLRequest(url: URL(string: baseURL)!)
            request.httpMethod = "POST"
            request.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "Authorization")
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.setValue("GrantWise/\(AppConfig.appVersion)", forHTTPHeaderField: "User-Agent")
            request.timeoutInterval = AppConfig.API.timeoutInterval
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw GrantWiseError.networkError(0)
            }
            
            // Handle different HTTP status codes
            switch httpResponse.statusCode {
            case 200:
                let result = try JSONDecoder().decode(OpenAIResponse.self, from: data)
                guard let content = result.choices.first?.message.content, !content.isEmpty else {
                    throw GrantWiseError.aiGenerationFailed("Empty response from AI service")
                }
                return content
                
            case 401:
                throw GrantWiseError.apiKeyInvalid
                
            case 429:
                throw GrantWiseError.quotaExceeded
                
            case 400..<500:
                throw GrantWiseError.invalidRequest
                
            case 500..<600:
                throw GrantWiseError.networkError(httpResponse.statusCode)
                
            default:
                throw GrantWiseError.networkError(httpResponse.statusCode)
            }
            
        } catch let error as GrantWiseError {
            throw error
        } catch {
            if (error as NSError).code == NSURLErrorNotConnectedToInternet {
                throw GrantWiseError.networkUnavailable
            }
            throw GrantWiseError.aiGenerationFailed(error.localizedDescription)
        }
    }
    
    // Generate demo content for offline mode
    func generateDemoContent(for type: SectionType) -> String {
        switch type {
        case .projectDescription:
            return "This is a demo project description. In offline mode, AI generation is not available. Please connect to the internet and ensure your OpenAI API key is configured to generate custom content."
            
        case .needsStatement:
            return "This is a demo needs statement. To generate personalized content based on your grant requirements, please configure your API settings and connect to the internet."
            
        case .goals:
            return "This is a demo goals section. AI-powered generation requires an active internet connection and valid API configuration."
            
        case .methodology:
            return "This is a demo methodology section. Custom AI generation is available with a premium subscription and valid API setup."
            
        case .evaluation:
            return "This is a demo evaluation section. Connect to the internet and upgrade to premium for AI-powered grant writing assistance."
            
        case .budget:
            return "This is a demo budget narrative. Professional AI assistance requires internet connectivity and API configuration."
            
        case .timeline:
            return "This is a demo timeline section. Upgrade to premium and ensure internet connectivity for AI-generated content."
            
        case .sustainability:
            return "This is a demo sustainability section. AI features are available with premium subscription and valid API setup."
        
        @unknown default:
            return "This is demo content for the selected section. AI features require internet connectivity and valid API configuration."
        }
    }
    
    // Public method to check service availability
    func checkServiceAvailability() -> (available: Bool, reason: String?) {
        if !isAvailable {
            let keyStatus = APIConfiguration.shared.validateOpenAIKey()
            switch keyStatus {
            case .missing:
                return (false, "OpenAI API key is not configured")
            case .invalid:
                return (false, "OpenAI API key is invalid")
            case .valid:
                return (false, "OpenAI service is temporarily unavailable")
            case .partial:
                return (false, "OpenAI configuration is incomplete")
            }
        }
        
        if !PurchaseManager.shared.checkFeatureAccess(.aiProposalGeneration) {
            return (false, "AI features require a premium subscription")
        }
        
        return (true, nil)
    }
    
    // Refresh configuration when API keys are updated
    func refreshAPIConfiguration() {
        refreshConfiguration()
    }
}

// MARK: - Models
struct OpenAIResponse: Codable {
    let choices: [Choice]
    
    struct Choice: Codable {
        let message: Message
        
        struct Message: Codable {
            let content: String
        }
    }
}


// MARK: - Security Note
/*
 ⚠️ IMPORTANT SECURITY NOTES:
 
 1. API keys are now managed through APIConfiguration class
 2. Keys are validated before use
 3. Proper error handling for missing/invalid keys
 4. Graceful degradation to offline mode
 5. User-friendly error messages
 
 For production deployment:
 - Store keys securely (Keychain, secure backend)
 - Implement rate limiting
 - Add usage monitoring
 - Use environment-specific keys
 */