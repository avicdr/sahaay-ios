//
//  EmergencyModels.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation
import SwiftUI

// MARK: - Emergency Session Lifecycle

/// The explicit lifecycle for an emergency session. Terminal states remain
/// observable until the next SOS so duplicate resolve/cancel actions are safe.
public enum EmergencySessionState: String, Codable, CaseIterable {
    case idle
    case arming
    case active
    case paused
    case resolved
    case cancelled

    public var isEmergencyInProgress: Bool {
        switch self {
        case .arming, .active, .paused:
            return true
        case .idle, .resolved, .cancelled:
            return false
        }
    }

    public var canAcceptGuidance: Bool {
        self == .arming || self == .active
    }
}

/// Identifies how the current session began without requiring UI text to be
/// parsed during restoration or incident review.
public enum EmergencyActivationSource: String, Codable {
    case sosHold
    case helperMode
    case scenarioPicker
    case watch
    case siri
    case demo
    case app
}

public struct EmergencySessionMetadata: Codable, Equatable {
    public var id: String
    public var startedAt: Date
    public var lastUpdatedAt: Date
    public var activationSource: EmergencyActivationSource

    public init(
        id: String = UUID().uuidString,
        startedAt: Date = Date(),
        lastUpdatedAt: Date = Date(),
        activationSource: EmergencyActivationSource = .app
    ) {
        self.id = id
        self.startedAt = startedAt
        self.lastUpdatedAt = lastUpdatedAt
        self.activationSource = activationSource
    }
}

public enum EmergencyLocationStatus: String, Codable {
    case unavailable
    case acquiring
    case current
    case stale
    case permissionDenied
}

public struct EmergencyLocationSnapshot: Codable, Equatable {
    public var status: EmergencyLocationStatus
    public var address: String
    public var latitude: Double?
    public var longitude: Double?
    public var accuracyMeters: Double?
    public var lastUpdatedAt: Date?

    public init(
        status: EmergencyLocationStatus = .unavailable,
        address: String = "Location unavailable — describe your location to emergency services.",
        latitude: Double? = nil,
        longitude: Double? = nil,
        accuracyMeters: Double? = nil,
        lastUpdatedAt: Date? = nil
    ) {
        self.status = status
        self.address = address
        self.latitude = latitude
        self.longitude = longitude
        self.accuracyMeters = accuracyMeters
        self.lastUpdatedAt = lastUpdatedAt
    }
}

public enum EmergencyCommunicationState: String, Codable {
    case ready
    case missingTrustedContact
    case unavailable
}

public enum EmergencyGuidanceState: String, Codable {
    case idle
    case loading
    case available
    case fallback
    case failed
}

/// Identifies the source of the guidance currently shown to the person using
/// the app. This is deliberately separate from request state: local guidance
/// remains useful while an optional enhancement is being requested.
public enum GuidanceSource: String, Codable, Equatable {
    case local
    case ai
    case hybrid
    case unavailable

    public var displayName: String {
        switch self {
        case .local: return "Local emergency guidance"
        case .ai: return "AI-enhanced guidance"
        case .hybrid: return "Local guidance with AI enhancement"
        case .unavailable: return "Guidance unavailable"
        }
    }

    public var iconName: String {
        switch self {
        case .local: return "cross.case.fill"
        case .ai, .hybrid: return "sparkles"
        case .unavailable: return "exclamationmark.triangle"
        }
    }
}

/// The latest outcome of an optional AI enhancement attempt. It deliberately
/// carries no provider error text so emergency UI never exposes raw network,
/// credential, or model details to a person under stress.
public enum AIRequestState: String, Codable, Equatable {
    case idle
    case requesting
    case success
    case fallback
    case failed
    case timedOut
    case invalidResponse
    case unsafeResponse
    case rateLimited

    public var userVisibleMessage: String? {
        switch self {
        case .idle, .success:
            return nil
        case .requesting:
            return "Checking optional AI enhancement. Local emergency guidance remains active."
        case .fallback:
            return "Using local emergency guidance."
        case .failed, .timedOut, .invalidResponse, .unsafeResponse, .rateLimited:
            return "AI enhancement is unavailable. Continuing with local emergency guidance."
        }
    }
}

public struct EmergencyWatchSyncState: Codable, Equatable {
    public var isPaired: Bool
    public var isAppInstalled: Bool
    public var isReachable: Bool
    public var lastSyncedAt: Date?

    public init(isPaired: Bool = false, isAppInstalled: Bool = false, isReachable: Bool = false, lastSyncedAt: Date? = nil) {
        self.isPaired = isPaired
        self.isAppInstalled = isAppInstalled
        self.isReachable = isReachable
        self.lastSyncedAt = lastSyncedAt
    }
}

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

/// The deterministic, offline-safe definition for one emergency scenario.
/// `EmergencyResponse` remains the rendering format used by the existing UI
/// and optional AI service; this adds the protocol context needed for safe
/// local-first operation without changing the established step content.
public struct EmergencyProtocol: Codable, Equatable {
    public let scenario: EmergencyType
    public let title: String
    public let severity: Severity
    public let initialAction: String
    public let steps: [EmergencyStep]
    public let warnings: [String]
    public let completionCriteria: [String]
    public let escalationGuidance: String
    public let recommendsEmergencyServices: Bool
    public let supportsCantSpeak: Bool
    public let response: EmergencyResponse

    public init(
        scenario: EmergencyType,
        title: String,
        response: EmergencyResponse,
        warnings: [String],
        completionCriteria: [String],
        escalationGuidance: String,
        supportsCantSpeak: Bool
    ) {
        self.scenario = scenario
        self.title = title
        self.severity = response.severity
        self.initialAction = response.immediateAction
        self.steps = response.steps
        self.warnings = warnings
        self.completionCriteria = completionCriteria
        self.escalationGuidance = escalationGuidance
        self.recommendsEmergencyServices = response.shouldCallEmergencyServices
        self.supportsCantSpeak = supportsCantSpeak
        self.response = response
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
