//
//  ProfileStore.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation
import SwiftUI
import Combine

public struct EmergencyProfile: Codable, Equatable {
    public var fullName: String
    public var age: String
    public var bloodType: String
    public var allergies: String
    public var medications: String
    public var medicalConditions: String
    public var accessibilityNeeds: String
    public var preferredLanguage: String
    public var emergencyNotes: String
    public var organDonor: Bool
    
    public init(
        fullName: String = "Aditya Shukla",
        age: String = "24",
        bloodType: String = "O+",
        allergies: String = "Penicillin (Moderate)",
        medications: String = "Asthma Inhaler (Albuterol as needed)",
        medicalConditions: String = "Mild Exercise-induced Asthma",
        accessibilityNeeds: String = "None",
        preferredLanguage: String = "English",
        emergencyNotes: String = "Wears contact lenses. Inhaler kept in front backpack pocket.",
        organDonor: Bool = true
    ) {
        self.fullName = fullName
        self.age = age
        self.bloodType = bloodType
        self.allergies = allergies
        self.medications = medications
        self.medicalConditions = medicalConditions
        self.accessibilityNeeds = accessibilityNeeds
        self.preferredLanguage = preferredLanguage
        self.emergencyNotes = emergencyNotes
        self.organDonor = organDonor
    }
}

@MainActor
public final class ProfileStore: ObservableObject {
    public static let shared = ProfileStore()
    
    private let key = "SAHAAY_EMERGENCY_PROFILE_STORAGE"
    
    @Published public var profile: EmergencyProfile {
        didSet {
            save()
        }
    }
    
    public init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode(EmergencyProfile.self, from: data) {
            self.profile = decoded
        } else {
            self.profile = EmergencyProfile()
        }
    }
    
    private func save() {
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
    
    public var isConfigured: Bool {
        !profile.fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
