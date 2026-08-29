//
//  GroqClient.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation

public enum GroqError: LocalizedError {
    case missingAPIKey
    case invalidURL
    case networkError(Error)
    case httpError(statusCode: Int, message: String)
    case invalidResponseData
    case decodingError(Error)
    case emptyResponse
    
    public var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "Groq API Key is missing. Using local offline emergency engine."
        case .invalidURL:
            return "Invalid Groq API endpoint URL."
        case .networkError(let error):
            return "Network connection issue: \(error.localizedDescription)"
        case .httpError(let code, let msg):
            return "Groq API error (\(code)): \(msg)"
        case .invalidResponseData:
            return "Unable to parse Groq response data."
        case .decodingError(let error):
            return "Failed to parse emergency JSON structure: \(error.localizedDescription)"
        case .emptyResponse:
            return "Groq returned an empty response."
        }
    }
}

public actor GroqClient {
    public static let shared = GroqClient()
    
    private let baseURL = URL(string: "https://api.groq.com/openai/v1/chat/completions")!
    private let session: URLSession
    
    public init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 14.0
        configuration.timeoutIntervalForResource = 20.0
        self.session = URLSession(configuration: configuration)
    }
    
    public struct ChatCompletionPayload: Encodable {
        let model: String
        let messages: [MessagePayload]
        let temperature: Double
        let max_completion_tokens: Int
        let response_format: ResponseFormat?
        
        struct MessagePayload: Encodable {
            let role: String
            let content: String
        }
        
        struct ResponseFormat: Encodable {
            let type: String
        }
    }
    
    public struct ChatCompletionResponse: Decodable {
        public struct Choice: Decodable {
            public struct Message: Decodable {
                public let role: String
                public let content: String?
            }
            public let message: Message
            public let finish_reason: String?
        }
        public let id: String
        public let choices: [Choice]
    }
    
    /// Executes a chat completion request to the Groq API
    public func sendChatCompletion(
        messages: [(role: String, content: String)],
        temperature: Double = 0.2,
        maxTokens: Int = 1000,
        enforceJSON: Bool = true
    ) async throws -> String {
        guard Secrets.isGroqConfigured else {
            throw GroqError.missingAPIKey
        }
        
        let apiKey = Secrets.groqAPIKey
        var request = URLRequest(url: baseURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        let payloadMessages = messages.map {
            ChatCompletionPayload.MessagePayload(role: $0.role, content: $0.content)
        }
        
        let responseFormat = enforceJSON ? ChatCompletionPayload.ResponseFormat(type: "json_object") : nil
        let payload = ChatCompletionPayload(
            model: Secrets.groqModel,
            messages: payloadMessages,
            temperature: temperature,
            max_completion_tokens: maxTokens,
            response_format: responseFormat
        )
        
        request.httpBody = try JSONEncoder().encode(payload)
        
        // Execute with 1 retry on transient network failures
        var lastError: Error?
        for attempt in 1...2 {
            do {
                let (data, response) = try await session.data(for: request)
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw GroqError.invalidResponseData
                }
                
                guard (200...299).contains(httpResponse.statusCode) else {
                    let errMessage = String(data: data, encoding: .utf8) ?? "Unknown HTTP \(httpResponse.statusCode)"
                    throw GroqError.httpError(statusCode: httpResponse.statusCode, message: errMessage)
                }
                
                let completion = try JSONDecoder().decode(ChatCompletionResponse.self, from: data)
                guard let firstChoice = completion.choices.first,
                      let content = firstChoice.message.content,
                      !content.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines).isEmpty else {
                    throw GroqError.emptyResponse
                }
                
                return content
            } catch {
                lastError = error
                if attempt == 1 {
                    try? await Task.sleep(nanoseconds: 500_000_000) // 0.5s backoff
                }
            }
        }
        
        throw lastError ?? GroqError.networkError(NSError(domain: "GroqClient", code: -1))
    }
}
