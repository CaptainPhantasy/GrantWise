//
//  GrantsGovService.swift
//  GrantWise
//
//  Production API integration for Grants.gov
//

import Foundation

// MARK: - Grants.gov API Service
actor GrantsGovAPI {
    static let shared = GrantsGovAPI()
    
    private let session: URLSession
    private let cache: URLCache
    private let baseURL = "https://www.grants.gov/grantsws/rest/opportunities/search"
    private var lastRequestTime: Date?
    private let requestInterval: TimeInterval = 36 // 100 requests per hour = 1 request per 36 seconds
    
    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.requestCachePolicy = .returnCacheDataElseLoad
        configuration.urlCache = URLCache(
            memoryCapacity: 50 * 1024 * 1024, // 50 MB
            diskCapacity: 200 * 1024 * 1024,  // 200 MB
            diskPath: "grants_cache"
        )
        self.cache = configuration.urlCache!
        self.session = URLSession(configuration: configuration)
    }
    
    // MARK: - Public Methods
    func searchGrants(query: GrantSearchQuery) async throws -> [Grant] {
        // Rate limiting
        await enforceRateLimit()
        
        // Check cache first
        let request = try buildRequest(for: query)
        if let cachedResponse = cache.cachedResponse(for: request),
           let cachedDate = cachedResponse.userInfo?["date"] as? Date,
           Date().timeIntervalSince(cachedDate) < 3600 { // Cache for 1 hour
            let grants = try parseGrantsResponse(cachedResponse.data)
            return grants
        }
        
        // Make API call with retry logic
        let (data, response) = try await session.dataWithRetry(for: request)
        
        // Cache the response
        if let httpResponse = response as? HTTPURLResponse,
           httpResponse.statusCode == 200 {
            let cachedResponse = CachedURLResponse(
                response: response,
                data: data,
                userInfo: ["date": Date()],
                storagePolicy: .allowed
            )
            cache.storeCachedResponse(cachedResponse, for: request)
        }
        
        return try parseGrantsResponse(data)
    }
    
    func fetchGrantDetails(opportunityId: String) async throws -> Grant {
        await enforceRateLimit()
        
        let url = URL(string: "\(baseURL)/\(opportunityId)")!
        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        let (data, _) = try await session.dataWithRetry(for: request)
        return try parseGrantDetail(data)
    }
    
    // MARK: - Private Methods
    private func enforceRateLimit() async {
        if let lastTime = lastRequestTime {
            let elapsed = Date().timeIntervalSince(lastTime)
            if elapsed < requestInterval {
                let waitTime = requestInterval - elapsed
                try? await Task.sleep(nanoseconds: UInt64(waitTime * 1_000_000_000))
            }
        }
        lastRequestTime = Date()
    }
    
    private func buildRequest(for query: GrantSearchQuery) throws -> URLRequest {
        var components = URLComponents(string: baseURL)!
        
        var queryItems: [URLQueryItem] = []
        
        if let keyword = query.keyword {
            queryItems.append(URLQueryItem(name: "keyword", value: keyword))
        }
        
        if let category = query.category {
            queryItems.append(URLQueryItem(name: "category", value: category.apiValue))
        }
        
        if let minAmount = query.minAmount {
            queryItems.append(URLQueryItem(name: "fundingFloor", value: String(minAmount)))
        }
        
        if let maxAmount = query.maxAmount {
            queryItems.append(URLQueryItem(name: "fundingCeiling", value: String(maxAmount)))
        }
        
        queryItems.append(URLQueryItem(name: "sortBy", value: "openDate"))
        queryItems.append(URLQueryItem(name: "rows", value: "100"))
        
        components.queryItems = queryItems
        
        guard let url = components.url else {
            throw GrantWiseError.invalidRequest
        }
        
        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 30
        
        return request
    }
    
    private func parseGrantsResponse(_ data: Data) throws -> [Grant] {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        let response = try decoder.decode(GrantsGovResponse.self, from: data)
        
        return response.opportunities.compactMap { opportunity in
            do {
                return try Grant.from(apiResponse: opportunity)
            } catch {
                print("Failed to parse grant: \(error)")
                return nil
            }
        }
    }
    
    private func parseGrantDetail(_ data: Data) throws -> Grant {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        let opportunity = try decoder.decode(GrantsGovOpportunity.self, from: data)
        return try Grant.from(apiResponse: opportunity)
    }
}

// MARK: - Models
struct GrantSearchQuery {
    let keyword: String?
    let category: GrantCategory?
    let minAmount: Int?
    let maxAmount: Int?
    let deadline: Date?
    
    init(
        keyword: String? = nil,
        category: GrantCategory? = nil,
        minAmount: Int? = nil,
        maxAmount: Int? = nil,
        deadline: Date? = nil
    ) {
        self.keyword = keyword
        self.category = category
        self.minAmount = minAmount
        self.maxAmount = maxAmount
        self.deadline = deadline
    }
}

struct GrantsGovResponse: Codable {
    let opportunities: [GrantsGovOpportunity]
    let totalRecords: Int
    
    enum CodingKeys: String, CodingKey {
        case opportunities = "oppHits"
        case totalRecords
    }
}

struct GrantsGovOpportunity: Codable {
    let id: String
    let title: String
    let number: String
    let description: String?
    let agency: String
    let awardFloor: String?
    let awardCeiling: String?
    let closeDate: String
    let openDate: String
    let oppStatus: String
    let docType: String?
    let eligibleApplicants: [String]?
    let additionalInfo: String?
    let cfdaNumbers: [String]?
    
    enum CodingKeys: String, CodingKey {
        case id = "oppId"
        case title = "oppTitle"
        case number = "oppNumber"
        case description = "synopsisDesc"
        case agency = "agencyName"
        case awardFloor
        case awardCeiling
        case closeDate
        case openDate
        case oppStatus
        case docType
        case eligibleApplicants
        case additionalInfo
        case cfdaNumbers
    }
}

// MARK: - Grant Extension
extension Grant {
    static func from(apiResponse: GrantsGovOpportunity) throws -> Grant {
        // Validate required fields
        guard !apiResponse.title.isEmpty,
              let closeDate = ISO8601DateFormatter().date(from: apiResponse.closeDate),
              closeDate > Date() else {
            throw GrantWiseError.grantDataCorrupted
        }
        
        // Parse funding amounts
        let minAmount = Int(apiResponse.awardFloor ?? "0") ?? 0
        let maxAmount = Int(apiResponse.awardCeiling ?? "0") ?? 0
        
        let fundingAmount = GrantAmount(
            min: Double(minAmount),
            max: Double(maxAmount > 0 ? maxAmount : minAmount),
            average: nil
        )
        
        // Determine category based on agency and description
        let category = determineCategory(
            agency: apiResponse.agency,
            description: apiResponse.description ?? "",
            cfdaNumbers: apiResponse.cfdaNumbers ?? []
        )
        
        // Parse eligibility
        let eligibility = apiResponse.eligibleApplicants ?? []
        
        // Create application URL
        let applicationURL = "https://www.grants.gov/search-results-detail/\(apiResponse.id)"
        
        return Grant(
            id: UUID(),
            title: apiResponse.title,
            organization: apiResponse.agency,
            amount: fundingAmount,
            deadline: closeDate,
            category: category,
            eligibility: eligibility,
            description: apiResponse.description ?? "No description available",
            applicationURL: applicationURL,
            requirements: extractRequirements(from: apiResponse),
            matchScore: nil,
            funder: apiResponse.agency,
            fundingAmountRange: fundingAmount.displayString,
            summary: apiResponse.description ?? ""
        )
    }
    
    private static func determineCategory(agency: String, description: String, cfdaNumbers: [String]) -> GrantCategory {
        let text = "\(agency) \(description) \(cfdaNumbers.joined())".lowercased()
        
        if text.contains("education") || text.contains("school") || text.contains("student") {
            return .education
        } else if text.contains("health") || text.contains("medical") || text.contains("wellness") {
            return .health
        } else if text.contains("environment") || text.contains("climate") || text.contains("conservation") {
            return .environment
        } else if text.contains("arts") || text.contains("culture") || text.contains("creative") {
            return .arts
        } else if text.contains("technology") || text.contains("stem") || text.contains("innovation") {
            return .technology
        } else if text.contains("community") || text.contains("social") || text.contains("development") {
            return .community
        } else if text.contains("youth") || text.contains("children") || text.contains("teens") {
            return .youth
        } else {
            return .other
        }
    }
    
    private static func extractRequirements(from opportunity: GrantsGovOpportunity) -> [String] {
        var requirements: [String] = []
        
        if opportunity.docType?.contains("Grant") == true {
            requirements.append("Full grant proposal required")
        }
        
        if let additionalInfo = opportunity.additionalInfo, !additionalInfo.isEmpty {
            requirements.append(additionalInfo)
        }
        
        if opportunity.eligibleApplicants?.contains("Nonprofits") == true {
            requirements.append("501(c)(3) status required")
        }
        
        return requirements
    }
}

// MARK: - Category API Mapping
extension GrantCategory {
    var apiValue: String {
        switch self {
        case .education: return "ED"
        case .health: return "HL"
        case .environment: return "EN"
        case .arts: return "AR"
        case .technology: return "ST"
        case .community: return "CD"
        case .socialServices: return "SS"
        case .youthPrograms, .youth: return "YD"
        case .seniorServices: return "SR"
        case .veterans: return "VT"
        case .housing: return "HO"
        case .other: return "O"
        }
    }
}

// MARK: - Network Extensions
extension URLSession {
    func dataWithRetry(for request: URLRequest, maxAttempts: Int = 3) async throws -> (Data, URLResponse) {
        var lastError: Error?
        
        for attempt in 1...maxAttempts {
            do {
                let (data, response) = try await data(for: request)
                
                if let httpResponse = response as? HTTPURLResponse {
                    switch httpResponse.statusCode {
                    case 200...299:
                        return (data, response)
                    case 429: // Rate limited
                        let retryAfter = httpResponse.value(forHTTPHeaderField: "Retry-After") ?? "60"
                        let waitTime = Double(retryAfter) ?? 60
                        try await Task.sleep(nanoseconds: UInt64(waitTime * 1_000_000_000))
                        continue
                    case 500...599: // Server error, retry
                        if attempt < maxAttempts {
                            try await Task.sleep(nanoseconds: UInt64(pow(2.0, Double(attempt)) * 1_000_000_000))
                            continue
                        }
                    default:
                        throw GrantWiseError.networkError(httpResponse.statusCode)
                    }
                }
                
                return (data, response)
            } catch {
                lastError = error
                if attempt < maxAttempts {
                    try await Task.sleep(nanoseconds: UInt64(pow(2.0, Double(attempt)) * 1_000_000_000))
                }
            }
        }
        
        throw lastError ?? GrantWiseError.networkUnavailable
    }
}

// MARK: - Offline Queue
class OfflineQueue {
    static let shared = OfflineQueue()
    private var pendingRequests: [GrantSearchQuery] = []
    
    func enqueue(_ query: GrantSearchQuery) {
        pendingRequests.append(query)
        saveQueue()
    }
    
    func processPendingRequests() async {
        let requests = pendingRequests
        pendingRequests.removeAll()
        
        for query in requests {
            do {
                _ = try await GrantsGovAPI.shared.searchGrants(query: query)
            } catch {
                // Re-queue if still offline
                if case GrantWiseError.networkUnavailable = error {
                    pendingRequests.append(query)
                }
            }
        }
        
        if !pendingRequests.isEmpty {
            saveQueue()
        }
    }
    
    private func saveQueue() {
        // Save to UserDefaults or Core Data
    }
}