//
//  AIService.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation

/// Core AI abstraction protocol for Sahaay.
/// Implemented by `GroqAIService` (cloud LLM) and `MockAIService` (local deterministic fallback).
public protocol AIService {
    
    /// Analyzes an initial emergency description and returns structured guidance.
    func analyzeEmergency(
        userMessage: String,
        context: EmergencyContext
    ) async throws -> EmergencyResponse
    
    /// Continues an active emergency conversation with user updates and returns updated guidance.
    func continueEmergency(
        userMessage: String,
        context: EmergencyContext,
        conversation: [ChatMessage]
    ) async throws -> EmergencyResponse
}

/// A provider-neutral failure classification used by the emergency domain.
/// Provider-specific messages and credentials stay inside the network layer.
public enum AIEnhancementError: Error, Equatable {
    case missingAPIKey
    case invalidAPIKey
    case networkFailure
    case timedOut
    case malformedResponse
    case unsafeResponse
    case rateLimited
    case unavailable
}

public protocol AIConfigurationProviding: AnyObject {
    var isAIConfigured: Bool { get }
}

public final class SecretsAIConfiguration: AIConfigurationProviding {
    public init() {}
    public var isAIConfigured: Bool { Secrets.isGroqConfigured }
}

public enum AIResponseValidationError: Error, Equatable {
    case malformed
    case unsafe
}

/// Performs provider-independent checks before AI text can replace the local
/// protocol. This is intentionally conservative: incomplete or unsafe output
/// is discarded rather than repaired in an emergency flow.
public enum EmergencyAIResponseValidator {
    private static let unsafePhrases = [
        "do not call emergency services",
        "don't call emergency services",
        "do not seek medical help",
        "don't seek medical help",
        "ignore emergency services",
        "wait for symptoms to pass"
    ]

    public static func validate(_ response: EmergencyResponse) throws {
        guard !response.immediateAction.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !response.steps.isEmpty,
              response.steps.count <= 12,
              response.steps.enumerated().allSatisfy({ index, step in
                  step.order == index + 1 &&
                  !step.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
                  !step.action.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
              }),
              response.shouldCallEmergencyServices else {
            throw AIResponseValidationError.malformed
        }

        let responseText = ([response.immediateAction, response.reassurance] + response.steps.flatMap { [$0.title, $0.action, $0.warning ?? ""] })
            .joined(separator: " ")
            .lowercased()
        guard !unsafePhrases.contains(where: responseText.contains) else {
            throw AIResponseValidationError.unsafe
        }
    }
}
