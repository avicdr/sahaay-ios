//
//  EmergencyModels.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation
import SwiftUI

// MARK: - Severity
public enum Severity: String, Codable, CaseIterable, Comparable {
    case critical = "CRITICAL"
    case high = "HIGH"
    case medium = "MEDIUM"
    case low = "LOW"
    
    private var sortOrder: Int {
        switch self {
        case .critical: return 4
        case .high: return 3
        case .medium: return 2
        case .low: return 1
        }
    }
    
    public static func < (lhs: Severity, rhs: Severity) -> Bool {
        lhs.sortOrder < rhs.sortOrder
    }
    
    public var label: String {
        switch self {
        case .critical: return "Critical Emergency"
        case .high: return "High Priority"
        case .medium: return "Moderate Concern"
        case .low: return "Standard Guidance"
        }
    }
    
    public var color: Color {
        switch self {
        case .critical: return Color.red
        case .high: return Color.orange
        case .medium: return Color.yellow
        case .low: return Color.green
        }
    }
    
    public var iconName: String {
        switch self {
        case .critical: return "exclamationmark.octagon.fill"
        case .high: return "exclamationmark.triangle.fill"
        case .medium: return "info.circle.fill"
        case .low: return "checkmark.circle.fill"
        }
    }
}

// MARK: - Emergency Category
public enum EmergencyType: String, Codable, CaseIterable, Identifiable {
    case unconscious = "unconscious"
    case choking = "choking"
    case severeBleeding = "severe_bleeding"
    case breathingDifficulty = "breathing_difficulty"
    case injured = "injured"
    case burn = "burn"
    case accident = "accident"
    case fire = "fire"
    case seizure = "seizure"
    case allergicReaction = "allergic_reaction"
    case heatStroke = "heat_stroke"
    case unsafeSituation = "unsafe_situation"
    case other = "other"
    
    public var id: String { rawValue }
    
    public var title: String {
        switch self {
        case .unconscious: return "Someone is Unconscious"
        case .choking: return "Someone is Choking"
        case .severeBleeding: return "Severe Bleeding"
        case .breathingDifficulty: return "Breathing Difficulty"
        case .injured: return "Someone is Injured"
        case .burn: return "Severe Burn"
        case .accident: return "Accident / Crash"
        case .fire: return "Fire Emergency"
        case .seizure: return "Seizure / Convulsion"
        case .allergicReaction: return "Severe Allergic Reaction"
        case .heatStroke: return "Heat Stroke / Exhaustion"
        case .unsafeSituation: return "Unsafe Situation"
        case .other: return "Other Emergency"
        }
    }
    
    public var shortTitle: String {
        switch self {
        case .unconscious: return "Unconscious"
        case .choking: return "Choking"
        case .severeBleeding: return "Bleeding"
        case .breathingDifficulty: return "Breathing"
        case .injured: return "Injured"
        case .burn: return "Burn"
        case .accident: return "Accident"
        case .fire: return "Fire"
        case .seizure: return "Seizure"
        case .allergicReaction: return "Allergy"
        case .heatStroke: return "Heat Illness"
        case .unsafeSituation: return "Unsafe"
        case .other: return "Other"
        }
    }
    
    public var icon: String {
        switch self {
        case .unconscious: return "bed.double.fill"
        case .choking: return "waveform.path.ecg"
        case .severeBleeding: return "drop.fill"
        case .breathingDifficulty: return "wind"
        case .injured: return "cross.case.fill"
        case .burn: return "flame.fill"
        case .accident: return "car.side.fill"
        case .fire: return "flame.circle.fill"
        case .seizure: return "bolt.heart.fill"
        case .allergicReaction: return "allergens"
        case .heatStroke: return "sun.max.fill"
        case .unsafeSituation: return "shield.lefthalf.filled.trianglebadge.exclamationmark"
        case .other: return "sos"
        }
    }
    
    public var isLifeThreatening: Bool {
        switch self {
        case .unconscious, .choking, .severeBleeding, .breathingDifficulty, .fire, .allergicReaction:
            return true
        default:
            return false
        }
    }
}

// MARK: - Emergency Step
public struct EmergencyStep: Identifiable, Codable, Hashable {
    public var id: String
    public var order: Int
    public var title: String
    public var action: String
    public var rationale: String?
    public var warning: String?
    public var audioPrompt: String?
    public var isCompleted: Bool
    
    public init(
        id: String = UUID().uuidString,
        order: Int,
        title: String,
        action: String,
        rationale: String? = nil,
        warning: String? = nil,
        audioPrompt: String? = nil,
        isCompleted: Bool = false
    ) {
        self.id = id
        self.order = order
        self.title = title
        self.action = action
        self.rationale = rationale
        self.warning = warning
        self.audioPrompt = audioPrompt
        self.isCompleted = isCompleted
    }
}

// MARK: - Emergency Question
public struct EmergencyQuestion: Identifiable, Codable, Hashable {
    public var id: String
    public var question: String
    public var options: [String]
    public var selectedAnswer: String?
    
    public init(
        id: String = UUID().uuidString,
        question: String,
        options: [String],
        selectedAnswer: String? = nil
    ) {
        self.id = id
        self.question = question
        self.options = options
        self.selectedAnswer = selectedAnswer
    }
}

// MARK: - Emergency Response (Structured AI Output)
public struct EmergencyResponse: Codable, Equatable {
    public let severity: Severity
    public let immediateAction: String
    public let steps: [EmergencyStep]
    public let questions: [EmergencyQuestion]
    public let shouldCallEmergencyServices: Bool
    public let shouldNotifyTrustedContacts: Bool
    public let reassurance: String
    
    public init(
        severity: Severity,
        immediateAction: String,
        steps: [EmergencyStep],
        questions: [EmergencyQuestion] = [],
        shouldCallEmergencyServices: Bool,
        shouldNotifyTrustedContacts: Bool,
        reassurance: String
    ) {
        self.severity = severity
        self.immediateAction = immediateAction
        self.steps = steps
        self.questions = questions
        self.shouldCallEmergencyServices = shouldCallEmergencyServices
        self.shouldNotifyTrustedContacts = shouldNotifyTrustedContacts
        self.reassurance = reassurance
    }
}

// MARK: - Chat Message for Live Conversation
public struct ChatMessage: Identifiable, Codable, Hashable {
    public var id: String
    public var role: MessageRole
    public var content: String
    public var timestamp: Date
    
    public enum MessageRole: String, Codable {
        case user = "user"
        case assistant = "assistant"
        case system = "system"
    }
    
    public init(id: String = UUID().uuidString, role: MessageRole, content: String, timestamp: Date = Date()) {
        self.id = id
        self.role = role
        self.content = content
        self.timestamp = timestamp
    }
}

// MARK: - Multi-person Triage Item
public struct TriagePerson: Identifiable, Codable, Hashable {
    public var id: String
    public var label: String
    public var condition: String
    public var isConscious: Bool
    public var isBreathing: Bool
    public var hasSevereBleeding: Bool
    public var notes: String
    
    public init(
        id: String = UUID().uuidString,
        label: String,
        condition: String,
        isConscious: Bool = true,
        isBreathing: Bool = true,
        hasSevereBleeding: Bool = false,
        notes: String = ""
    ) {
        self.id = id
        self.label = label
        self.condition = condition
        self.isConscious = isConscious
        self.isBreathing = isBreathing
        self.hasSevereBleeding = hasSevereBleeding
        self.notes = notes
    }
}

// MARK: - Emergency Timeline Item
public struct EmergencyTimelineItem: Identifiable, Codable, Hashable {
    public var id: String
    public var timestamp: Date
    public var title: String
    public var detail: String
    public var icon: String
    public var isAlert: Bool
    
    public init(
        id: String = UUID().uuidString,
        timestamp: Date = Date(),
        title: String,
        detail: String,
        icon: String = "circle.fill",
        isAlert: Bool = false
    ) {
        self.id = id
        self.timestamp = timestamp
        self.title = title
        self.detail = detail
        self.icon = icon
        self.isAlert = isAlert
    }
}

// MARK: - Emergency Incident Log
public struct EmergencyIncident: Identifiable, Codable {
    public var id: String
    public var date: Date
    public var emergencyType: EmergencyType
    public var durationSeconds: TimeInterval
    public var actionsTaken: [String]
    public var locationDescription: String?
    public var contactsNotified: [String]
    public var severity: Severity
    public var resolvedSuccessfully: Bool
    
    public init(
        id: String = UUID().uuidString,
        date: Date = Date(),
        emergencyType: EmergencyType,
        durationSeconds: TimeInterval,
        actionsTaken: [String],
        locationDescription: String? = nil,
        contactsNotified: [String] = [],
        severity: Severity = .high,
        resolvedSuccessfully: Bool = true
    ) {
        self.id = id
        self.date = date
        self.emergencyType = emergencyType
        self.durationSeconds = durationSeconds
        self.actionsTaken = actionsTaken
        self.locationDescription = locationDescription
        self.contactsNotified = contactsNotified
        self.severity = severity
        self.resolvedSuccessfully = resolvedSuccessfully
    }
}
