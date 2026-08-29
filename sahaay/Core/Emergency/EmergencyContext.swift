//
//  EmergencyContext.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation

/// Minimal, privacy-first context payload prepared for Groq AI inference.
/// Strict rule: No personally identifiable information, no phone numbers, no private contact names.
public struct EmergencyContext: Codable {
    public var situation: String
    public var emergencyType: String
    public var userIsVictim: Bool
    public var userCanSpeak: Bool
    public var locationAvailable: Bool
    public var batteryLevel: Int
    public var relevantAllergies: String?
    public var relevantMedicalNotes: String?
    public var victimCount: Int
    public var language: String
    
    public init(
        situation: String,
        emergencyType: String = "general",
        userIsVictim: Bool = true,
        userCanSpeak: Bool = true,
        locationAvailable: Bool = false,
        batteryLevel: Int = 100,
        relevantAllergies: String? = nil,
        relevantMedicalNotes: String? = nil,
        victimCount: Int = 1,
        language: String = "English"
    ) {
        self.situation = situation
        self.emergencyType = emergencyType
        self.userIsVictim = userIsVictim
        self.userCanSpeak = userCanSpeak
        self.locationAvailable = locationAvailable
        self.batteryLevel = batteryLevel
        self.relevantAllergies = relevantAllergies
        self.relevantMedicalNotes = relevantMedicalNotes
        self.victimCount = victimCount
        self.language = language
    }
}
