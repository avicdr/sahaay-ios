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
            initialDescription: "Siri Emergency Intent Triggered"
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
        return .result(dialog: "Your safety update has been logged and sent to your trusted circle.")
    }
}

// MARK: - Start Safe Walk Intent
public struct StartSafeWalkIntent: AppIntent {
    public static var title: LocalizedStringResource = "Start Safe Walk"
    public static var description = IntentDescription("Starts a timed Safe Walk journey companion in Sahaay.")
    public static var openAppWhenRun: Bool = true
    
    @Parameter(title: "Destination", default: "Home")
    var destination: String
    
    @Parameter(title: "Duration in Minutes", default: 15)
    var durationMinutes: Int
    
    public init() {}
    
    @MainActor
    public func perform() async throws -> some IntentResult & ProvidesDialog {
        EmergencyManager.shared.startSafeWalk(destination: destination, minutes: durationMinutes)
        return .result(dialog: "Safe Walk started for \(destination). Sahaay will monitor your estimated arrival time.")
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
        
        AppShortcut(
            intent: StartSafeWalkIntent(),
            phrases: [
                "Start my \(.applicationName) safe walk",
                "Start \(.applicationName) walk"
            ],
            shortTitle: "Safe Walk",
            systemImageName: "figure.walk"
        )
    }
}
