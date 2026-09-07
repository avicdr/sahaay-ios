//
//  AppIntents.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import AppIntents
import SwiftUI

// MARK: - Start Emergency Intent
public struct StartEmergencyIntent: AppIntent {
    public static var title: LocalizedStringResource = "Start Sahaay Emergency"
    public static var description = IntentDescription("Immediately triggers emergency companion mode in Sahaay.")
    public static var openAppWhenRun: Bool = true
    
    public init() {}
    
    @MainActor
    public func perform() async throws -> some IntentResult & ProvidesDialog {
        EmergencyManager.shared.startEmergency(
            type: .unconscious,
            helperMode: false,
            initialDescription: "Siri Emergency Intent Triggered",
            source: .siri
        )
        return .result(dialog: "Sahaay emergency mode is now active. You are not alone.")
    }
}

// MARK: - Safety Check-In Intent
public struct SafetyCheckInIntent: AppIntent {
    public static var title: LocalizedStringResource = "Sahaay Safety Check-In"
    public static var description = IntentDescription("Sends a quick 'I'm Safe' notification to your trusted circle.")
    
    public init() {}
    
    @MainActor
    public func perform() async throws -> some IntentResult & ProvidesDialog {
        let name = ProfileStore.shared.profile.fullName
        let address = LocationManager.shared.currentAddress
        _ = ContactsStore.shared.composeSafetyCheckInMessage(userName: name, location: address)
        HapticManager.shared.confirmation()
        return .result(dialog: "Your safety update is ready. Open Sahaay to review and send it through Messages.")
    }
}

// MARK: - App Shortcuts Provider
public struct SahaayShortcutsProvider: AppShortcutsProvider {
    public static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartEmergencyIntent(),
            phrases: [
                "Start a \(.applicationName) emergency",
                "\(.applicationName) I need help",
                "\(.applicationName) emergency"
            ],
            shortTitle: "Emergency SOS",
            systemImageName: "exclamationmark.octagon.fill"
        )
        
        AppShortcut(
            intent: SafetyCheckInIntent(),
            phrases: [
                "Tell \(.applicationName) I'm safe",
                "\(.applicationName) safety check in",
                "\(.applicationName) I am safe"
            ],
            shortTitle: "Safety Check-In",
            systemImageName: "checkmark.shield.fill"
        )
        
    }
}
