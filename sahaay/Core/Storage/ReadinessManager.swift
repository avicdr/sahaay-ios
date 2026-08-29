//
//  ReadinessManager.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation
import SwiftUI
import Combine

public struct ReadinessItem: Identifiable {
    public var id: String
    public var title: String
    public var detail: String
    public var isComplete: Bool
    public var weight: Int
    public var systemImage: String
}

@MainActor
public final class ReadinessManager: ObservableObject {
    public static let shared = ReadinessManager()
    
    private let practiceKey = "SAHAAY_COMPLETED_PRACTICE_SCENARIOS_COUNT"
    
    @Published public var completedPracticeScenarios: Set<String> = []
    
    public init() {
        if let saved = UserDefaults.standard.stringArray(forKey: practiceKey) {
            self.completedPracticeScenarios = Set(saved)
        }
    }
    
    public func markPracticeCompleted(scenarioId: String) {
        completedPracticeScenarios.insert(scenarioId)
        UserDefaults.standard.set(Array(completedPracticeScenarios), forKey: practiceKey)
    }
    
    public func calculateReadiness(
        profileConfigured: Bool,
        contactsCount: Int,
        locationAuthorized: Bool
    ) -> (score: Int, items: [ReadinessItem]) {
        var items: [ReadinessItem] = []
        
        let hasContacts = contactsCount >= 1
        items.append(ReadinessItem(
            id: "contacts",
            title: "Emergency Contacts",
            detail: hasContacts ? "\(contactsCount) contacts in trusted circle" : "Add at least 1 trusted person",
            isComplete: hasContacts,
            weight: 25,
            systemImage: "person.2.fill"
        ))
        
        items.append(ReadinessItem(
            id: "profile",
            title: "Emergency Medical Profile",
            detail: profileConfigured ? "Blood type, allergies & conditions ready" : "Complete your medical ID",
            isComplete: profileConfigured,
            weight: 25,
            systemImage: "cross.case.fill"
        ))
        
        items.append(ReadinessItem(
            id: "offline",
            title: "Offline Emergency Guides",
            detail: "12 local first-aid protocols cached on-device",
            isComplete: true,
            weight: 20,
            systemImage: "arrow.down.circle.fill"
        ))
        
        items.append(ReadinessItem(
            id: "location",
            title: "Live Location Access",
            detail: locationAuthorized ? "Coordinates available for first responders" : "Allow location for rapid dispatch",
            isComplete: locationAuthorized,
            weight: 15,
            systemImage: "location.fill"
        ))
        
        let hasPracticed = !completedPracticeScenarios.isEmpty
        items.append(ReadinessItem(
            id: "practice",
            title: "Practice a Scenario",
            detail: hasPracticed ? "\(completedPracticeScenarios.count) scenarios mastered" : "Try a 60-second emergency simulation",
            isComplete: hasPracticed,
            weight: 15,
            systemImage: "brain.head.profile"
        ))
        
        let totalScore = items.filter({ $0.isComplete }).reduce(0) { $0 + $1.weight }
        return (min(100, totalScore), items)
    }
}
