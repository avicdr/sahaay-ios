//
//  GroqAIService.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation

public final class GroqAIService: AIService {
    
    private let client: GroqClient
    private let fallbackService: MockAIService
    
    public init(client: GroqClient = .shared, fallbackService: MockAIService = MockAIService()) {
        self.client = client
        self.fallbackService = fallbackService
    }
    
    public func analyzeEmergency(
        userMessage: String,
        context: EmergencyContext
    ) async throws -> EmergencyResponse {
        // If Groq is not configured, fall back to offline deterministic AI immediately
        guard Secrets.isGroqConfigured else {
            return try await fallbackService.analyzeEmergency(userMessage: userMessage, context: context)
        }
        
        let contextJSON = (try? String(data: JSONEncoder().encode(context), encoding: .utf8)) ?? "{}"
        let userPrompt = """
        EMERGENCY CONTEXT:
        \(contextJSON)
        
        USER SITUATION DESCRIPTION:
        \(userMessage)
        
        Provide the structured emergency action plan in JSON format.
        """
        
        let messages: [(role: String, content: String)] = [
            (role: "system", content: EmergencySystemPrompt.systemPrompt),
            (role: "user", content: userPrompt)
        ]
        
        do {
            let jsonString = try await client.sendChatCompletion(messages: messages, temperature: 0.2)
            let response = try parseAndValidateResponse(jsonString: jsonString, fallbackContext: context)
            return response
        } catch {
            print("GroqAIService error: \(error.localizedDescription). Gracefully falling back to deterministic protocol.")
            return try await fallbackService.analyzeEmergency(userMessage: userMessage, context: context)
        }
    }
    
    public func continueEmergency(
        userMessage: String,
        context: EmergencyContext,
        conversation: [ChatMessage]
    ) async throws -> EmergencyResponse {
        guard Secrets.isGroqConfigured else {
            return try await fallbackService.continueEmergency(userMessage: userMessage, context: context, conversation: conversation)
        }
        
        let contextJSON = (try? String(data: JSONEncoder().encode(context), encoding: .utf8)) ?? "{}"
        var messages: [(role: String, content: String)] = [
            (role: "system", content: EmergencySystemPrompt.systemPrompt),
            (role: "system", content: "Current Emergency Context: \(contextJSON)")
        ]
        
        // Add up to last 6 messages to keep context concise and fast
        let recentConversation = conversation.suffix(6)
        for msg in recentConversation {
            messages.append((role: msg.role.rawValue, content: msg.content))
        }
        
        messages.append((role: "user", content: "LATEST SITUATION UPDATE: \(userMessage)\nPlease update the emergency plan in JSON format."))
        
        do {
            let jsonString = try await client.sendChatCompletion(messages: messages, temperature: 0.2)
            return try parseAndValidateResponse(jsonString: jsonString, fallbackContext: context)
        } catch {
            print("GroqAIService continuation error: \(error.localizedDescription). Falling back.")
            return try await fallbackService.continueEmergency(userMessage: userMessage, context: context, conversation: conversation)
        }
    }
    
    // MARK: - Validation & Decoding
    private func parseAndValidateResponse(jsonString: String, fallbackContext: EmergencyContext) throws -> EmergencyResponse {
        // Clean any stray backticks or markdown fences
        var cleaned = jsonString.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
        if cleaned.hasPrefix("```json") {
            cleaned = String(cleaned.dropFirst(7))
        }
        if cleaned.hasPrefix("```") {
            cleaned = String(cleaned.dropFirst(3))
        }
        if cleaned.hasSuffix("```") {
            cleaned = String(cleaned.dropLast(3))
        }
        cleaned = cleaned.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
        
        guard let data = cleaned.data(using: .utf8) else {
            throw GroqError.invalidResponseData
        }
        
        struct RawStep: Decodable {
            let order: Int?
            let title: String?
            let action: String?
            let rationale: String?
            let warning: String?
            let audioPrompt: String?
        }
        
        struct RawQuestion: Decodable {
            let question: String?
            let options: [String]?
        }
        
        struct RawResponse: Decodable {
            let severity: String?
            let immediateAction: String?
            let steps: [RawStep]?
            let questions: [RawQuestion]?
            let shouldCallEmergencyServices: Bool?
            let shouldNotifyTrustedContacts: Bool?
            let reassurance: String?
        }
        
        let raw = try JSONDecoder().decode(RawResponse.self, from: data)
        
        // Validate required fields
        guard let action = raw.immediateAction, !action.isEmpty,
              let rawSteps = raw.steps, !rawSteps.isEmpty else {
            throw GroqError.invalidResponseData
        }
        
        let severity = Severity(rawValue: raw.severity ?? "HIGH") ?? .high
        let steps: [EmergencyStep] = rawSteps.enumerated().map { index, s in
            EmergencyStep(
                order: s.order ?? (index + 1),
                title: s.title ?? "Step \(index + 1)",
                action: s.action ?? "Follow precautions.",
                rationale: s.rationale,
                warning: s.warning,
                audioPrompt: s.audioPrompt ?? s.action
            )
        }
        
        let questions: [EmergencyQuestion] = (raw.questions ?? []).compactMap { (q: RawQuestion) in
            guard let questionText = q.question, !questionText.isEmpty,
                  let opts = q.options, !opts.isEmpty else { return nil }
            return EmergencyQuestion(question: questionText, options: opts)
        }
        
        return EmergencyResponse(
            severity: severity,
            immediateAction: action,
            steps: steps,
            questions: questions,
            shouldCallEmergencyServices: raw.shouldCallEmergencyServices ?? true,
            shouldNotifyTrustedContacts: raw.shouldNotifyTrustedContacts ?? true,
            reassurance: raw.reassurance ?? "Take a slow, deep breath. Sahaay is with you."
        )
    }
}
