//
//  EmergencyProtocolEngine.swift
//  sahaay
//

import Foundation

/// Provides deterministic emergency guidance without requiring connectivity,
/// location, an API key, or a running AI request.
public protocol EmergencyProtocolProviding: AnyObject {
    func makeProtocol(for emergencyType: EmergencyType, helperMode: Bool) -> EmergencyProtocol
}

public final class OfflineProtocolEngine: EmergencyProtocolProviding {
    public static let shared = OfflineProtocolEngine()

    public init() {}

    public func makeProtocol(for emergencyType: EmergencyType, helperMode: Bool = false) -> EmergencyProtocol {
        let response = OfflineProtocols.responseFor(emergencyType: emergencyType, helperMode: helperMode)
        let metadata = metadata(for: emergencyType)
        let stepWarnings = response.steps.compactMap(\.warning)
        let warnings = stepWarnings.isEmpty
            ? ["Follow these steps only when it is safe to do so. Call local emergency services if the situation becomes more dangerous or symptoms worsen."]
            : stepWarnings

        return EmergencyProtocol(
            scenario: emergencyType,
            title: emergencyType.title,
            response: response,
            warnings: warnings,
            completionCriteria: metadata.completionCriteria,
            escalationGuidance: metadata.escalationGuidance,
            supportsCantSpeak: metadata.supportsCantSpeak
        )
    }

    private func metadata(for type: EmergencyType) -> (
        completionCriteria: [String],
        escalationGuidance: String,
        supportsCantSpeak: Bool
    ) {
        switch type {
        case .unconscious:
            return (
                ["Emergency responders take over, or the person is awake and breathing normally while you continue to monitor them."],
                "Call emergency services now for unconsciousness, gasping, or abnormal breathing.",
                true
            )
        case .choking:
            return (
                ["The person can breathe and speak normally again, and you continue to monitor them."],
                "Call emergency services if the blockage does not clear, the person becomes unconscious, or breathing remains difficult.",
                true
            )
        case .severeBleeding:
            return (
                ["Pressure is maintained and help has taken over; do not remove a dressing that is controlling bleeding."],
                "Call emergency services for heavy, uncontrolled, or spurting bleeding.",
                true
            )
        case .breathingDifficulty:
            return (
                ["The person is breathing comfortably and has appropriate medical help or follow-up."],
                "Call emergency services for severe, worsening, or sudden breathing difficulty.",
                true
            )
        case .injured:
            return (
                ["The person is protected from further harm and is being monitored until appropriate care is available."],
                "Call emergency services for suspected head, neck, spine, severe injury, or worsening symptoms.",
                true
            )
        case .burn:
            return (
                ["The heat source is removed, the burn is protected, and appropriate medical care is arranged."],
                "Call emergency services for large, deep, electrical, chemical, facial, hand, genital, or airway burns.",
                true
            )
        case .accident:
            return (
                ["The scene is safe and everyone needing care is receiving appropriate help."],
                "Call emergency services for injuries, fire, fuel leaks, traffic danger, or anyone who may be trapped.",
                true
            )
        case .fire:
            return (
                ["Everyone is outside in a safer area and emergency responders have been contacted."],
                "Call emergency services immediately. Do not re-enter a burning or smoke-filled building.",
                true
            )
        case .seizure:
            return (
                ["The seizure has stopped, the person is breathing, and they are monitored in a safe position."],
                "Call emergency services if the seizure lasts five minutes or more, repeats, breathing is difficult, injury occurred, or it is a first seizure.",
                true
            )
        case .allergicReaction:
            return (
                ["The person is breathing normally and has emergency care or medical follow-up after a severe reaction."],
                "Call emergency services immediately for trouble breathing, swelling of the face or throat, fainting, or use of prescribed emergency allergy medication.",
                true
            )
        case .heatStroke:
            return (
                ["The person is in a cooler place, monitored, and receiving appropriate medical assessment."],
                "Call emergency services for confusion, fainting, seizures, very hot skin, or suspected heat stroke.",
                true
            )
        case .unsafeSituation:
            return (
                ["You have reached a safer location and contacted an appropriate trusted person or emergency service."],
                "Call local emergency services when there is immediate danger. Do not confront someone or return to an unsafe area.",
                true
            )
        case .other:
            return (
                ["Immediate danger has passed and appropriate professional or trusted support is in place."],
                "Call local emergency services if anyone is in immediate danger, seriously ill, or you are unsure what to do.",
                true
            )
        }
    }
}
