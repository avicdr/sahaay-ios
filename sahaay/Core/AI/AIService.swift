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
