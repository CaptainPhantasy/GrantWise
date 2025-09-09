//
//  OpenAIService.swift
//  GrantWise
//
//  Secure API wrapper for OpenAI integration
//

import Foundation

// MARK: - OpenAI Service
@MainActor
class OpenAIService: ObservableObject {
    static let shared = OpenAIService()
    
    private let apiKey: String
    private let model: String
    private let baseURL = "https://api.openai.com/v1/chat/completions"
    
    private init() {
        var tempApiKey = ""
        var tempModel = "gpt-4o-mini"
        
        // Load from environment or plist
        if let path = Bundle.main.path(forResource: ".env", ofType: nil),
           let contents = try? String(contentsOfFile: path) {
            let lines = contents.components(separatedBy: .newlines)
            for line in lines {
                if line.starts(with: "OPENAI_API_KEY=") {
                    tempApiKey = String(line.dropFirst(15))
                } else if line.starts(with: "OPENAI_MODEL=") {
                    tempModel = String(line.dropFirst(13))
                }
            }
        }
        
        // Use environment variables as fallback
        if tempApiKey.isEmpty {
            tempApiKey = ProcessInfo.processInfo.environment["OPENAI_API_KEY"] ?? ""
        }
        if tempModel.isEmpty {
            tempModel = ProcessInfo.processInfo.environment["OPENAI_MODEL"] ?? "gpt-4o-mini"
        }
        
        self.apiKey = tempApiKey
        self.model = tempModel
    }
    
    // Generate grant section
    func generateSection(
        type: SectionType,
        userInput: String,
        grantDetails: Grant
    ) async throws -> String {
        
        let prompt = PromptLibrary.shared.getPrompt(for: type)
        let systemMessage = """
        You are a professional grant writer helping community advocates secure funding.
        Write in a clear, compelling, professional tone that maintains the user's authentic voice.
        Follow standard grant writing best practices.
        """
        
        let userMessage = """
        Grant Details:
        - Funder: \(grantDetails.funder)
        - Amount: \(grantDetails.fundingAmountRange)
        - Focus: \(grantDetails.summary)
        
        User Input: \(userInput)
        
        Section to Write: \(type.rawValue)
        """
        
        let requestBody: [String: Any] = [
            "model": model,
            "messages": [
                ["role": "system", "content": systemMessage],
                ["role": "user", "content": prompt + "\n\n" + userMessage]
            ],
            "max_tokens": 2000,
            "temperature": 0.7
        ]
        
        var request = URLRequest(url: URL(string: baseURL)!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw OpenAIError.requestFailed
        }
        
        let result = try JSONDecoder().decode(OpenAIResponse.self, from: data)
        return result.choices.first?.message.content ?? ""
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

enum OpenAIError: Error {
    case requestFailed
    case invalidResponse
    case noContent
}

// MARK: - Security Note
/*
 ⚠️ IMPORTANT SECURITY NOTES:
 
 1. The API key in .env is exposed in this conversation
 2. Before production:
    - Regenerate the API key
    - Store in Keychain or secure backend
    - Never commit keys to git
    - Use environment-specific keys
 
 3. For App Store submission:
    - Keys must not be in the binary
    - Use a proxy backend service
    - Implement rate limiting
    - Add usage monitoring
 */