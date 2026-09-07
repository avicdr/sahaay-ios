//
//  GroqAIService.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation

public final class GroqAIService: AIService {
    
    private let client: GroqClient
    
    public init(client: GroqClient = .shared) {
        self.client = client
    }
    
    public func analyzeEmergency(
        userMessage: String,
        context: EmergencyContext
    ) async throws -> EmergencyResponse {
        guard Secrets.isGroqConfigured else {
            throw AIEnhancementError.missingAPIKey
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
            return try parseAndValidateResponse(jsonString: jsonString)
        } catch {
            throw mappedEnhancementError(error)
        }
    }
    
    public func continueEmergency(
        userMessage: String,
        context: EmergencyContext,
        conversation: [ChatMessage]
    ) async throws -> EmergencyResponse {
        guard Secrets.isGroqConfigured else {
            throw AIEnhancementError.missingAPIKey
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
            return try parseAndValidateResponse(jsonString: jsonString)
        } catch {
            throw mappedEnhancementError(error)
        }
    }
    
    // MARK: - Validation & Decoding
    private func parseAndValidateResponse(jsonString: String) throws -> EmergencyResponse {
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
        try validateExpectedJSONShape(data)
        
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
              let rawSteps = raw.steps, !rawSteps.isEmpty,
              rawSteps.allSatisfy({
                  guard let title = $0.title, let action = $0.action else { return false }
                  return !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
                      !action.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
              }),
              raw.shouldCallEmergencyServices == true,
              raw.shouldNotifyTrustedContacts != nil,
              let reassurance = raw.reassurance,
              !reassurance.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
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
        
        let response = EmergencyResponse(
            severity: severity,
            immediateAction: action,
            steps: steps,
            questions: questions,
            shouldCallEmergencyServices: true,
            shouldNotifyTrustedContacts: raw.shouldNotifyTrustedContacts ?? true,
            reassurance: reassurance
        )
        do {
            try EmergencyAIResponseValidator.validate(response)
            return response
        } catch AIResponseValidationError.unsafe {
            throw AIEnhancementError.unsafeResponse
        } catch {
            throw AIEnhancementError.malformedResponse
        }
    }

    private func mappedEnhancementError(_ error: Error) -> AIEnhancementError {
        if let enhancementError = error as? AIEnhancementError {
            return enhancementError
        }
        if error is CancellationError {
            return .unavailable
        }
        if let urlError = error as? URLError {
            return urlError.code == .timedOut ? .timedOut : .networkFailure
        }
        guard let groqError = error as? GroqError else {
            return .unavailable
        }
        switch groqError {
        case .missingAPIKey:
            return .missingAPIKey
        case .networkError(let underlyingError):
            if let urlError = underlyingError as? URLError, urlError.code == .timedOut {
                return .timedOut
            }
            return .networkFailure
        case .httpError(let statusCode, _):
            switch statusCode {
            case 401, 403: return .invalidAPIKey
            case 408, 504: return .timedOut
            case 429: return .rateLimited
            default: return .unavailable
            }
        case .invalidResponseData, .decodingError, .emptyResponse, .invalidURL:
            return .malformedResponse
        }
    }

    /// Reject unexpected top-level and nested JSON fields. The emergency
    /// schema is intentionally narrow so a model cannot smuggle unreviewed
    /// instructions into a seemingly structured response.
    private func validateExpectedJSONShape(_ data: Data) throws {
        guard let object = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw GroqError.invalidResponseData
        }
        let allowedResponseFields: Set<String> = [
            "severity", "immediateAction", "steps", "questions",
            "shouldCallEmergencyServices", "shouldNotifyTrustedContacts", "reassurance"
        ]
        guard Set(object.keys).isSubset(of: allowedResponseFields) else {
            throw GroqError.invalidResponseData
        }

        if let steps = object["steps"] as? [[String: Any]] {
            let allowedStepFields: Set<String> = ["order", "title", "action", "rationale", "warning", "audioPrompt"]
            guard steps.allSatisfy({ Set($0.keys).isSubset(of: allowedStepFields) }) else {
                throw GroqError.invalidResponseData
            }
        }
        if let questions = object["questions"] as? [[String: Any]] {
            let allowedQuestionFields: Set<String> = ["question", "options"]
            guard questions.allSatisfy({ Set($0.keys).isSubset(of: allowedQuestionFields) }) else {
                throw GroqError.invalidResponseData
            }
        }
    }
}
