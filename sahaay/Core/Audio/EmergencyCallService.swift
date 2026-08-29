//
//  EmergencyCallService.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import UIKit

public struct EmergencyNumber: Identifiable, Hashable {
    public var id: String
    public var title: String
    public var number: String
    public var description: String
    public var icon: String
    
    public init(id: String = UUID().uuidString, title: String, number: String, description: String, icon: String = "phone.fill") {
        self.id = id
        self.title = title
        self.number = number
        self.description = description
        self.icon = icon
    }
}

public enum EmergencyRegion: String, CaseIterable, Identifiable {
    case india = "India"
    case usa = "United States / Canada"
    case uk = "United Kingdom"
    case europe = "European Union"
    case international = "International Default"
    
    public var id: String { rawValue }
    
    public var primaryNumber: String {
        switch self {
        case .india: return "112"
        case .usa: return "911"
        case .uk: return "999"
        case .europe, .international: return "112"
        }
    }
    
    public var numbers: [EmergencyNumber] {
        switch self {
        case .india:
            return [
                EmergencyNumber(title: "National Emergency", number: "112", description: "All-in-one Emergency Helpline (Police, Medical, Fire)", icon: "staroflife.fill"),
                EmergencyNumber(title: "Ambulance / Medical", number: "108", description: "Emergency Medical & Trauma Response", icon: "cross.fill"),
                EmergencyNumber(title: "Fire & Rescue", number: "101", description: "Fire Department Control Room", icon: "flame.fill"),
                EmergencyNumber(title: "Police Control", number: "100", description: "Immediate Police Assistance", icon: "shield.fill"),
                EmergencyNumber(title: "Maternity / Child Care", number: "102", description: "Maternal & Child Health Ambulance", icon: "heart.fill")
            ]
        case .usa:
            return [
                EmergencyNumber(title: "Emergency Services", number: "911", description: "Police, Fire, and Paramedics", icon: "staroflife.fill"),
                EmergencyNumber(title: "Poison Control", number: "18002221222", description: "National Poison Helpline", icon: "cross.case.fill"),
                EmergencyNumber(title: "Suicide & Crisis Lifeline", number: "988", description: "Mental Health Crisis Line", icon: "heart.fill")
            ]
        case .uk:
            return [
                EmergencyNumber(title: "Emergency Services", number: "999", description: "Police, Ambulance, Fire, Coastguard", icon: "staroflife.fill"),
                EmergencyNumber(title: "NHS Non-Emergency", number: "111", description: "Urgent Medical Advice", icon: "cross.fill")
            ]
        case .europe, .international:
            return [
                EmergencyNumber(title: "European Emergency", number: "112", description: "Single European Emergency Number", icon: "staroflife.fill")
            ]
        }
    }
}

public final class EmergencyCallService {
    public static let shared = EmergencyCallService()
    
    private static let regionKey = "SAHAAY_USER_EMERGENCY_REGION"
    
    public var currentRegion: EmergencyRegion {
        get {
            if let saved = UserDefaults.standard.string(forKey: Self.regionKey),
               let reg = EmergencyRegion(rawValue: saved) {
                return reg
            }
            return .india // Default configured for India
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: Self.regionKey)
        }
    }
    
    /// Dials the emergency number using the iOS telephony system URL scheme
    public func dial(number: String) {
        let cleaned = number.filter("0123456789+".contains)
        guard let url = URL(string: "tel://\(cleaned)"),
              UIApplication.shared.canOpenURL(url) else {
            print("Telephony URL cannot be opened on simulator: tel://\(cleaned)")
            return
        }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }
    
    /// Generates the concise 6-point dispatcher script based on live context
    public func generateCallScript(
        address: String,
        coordinates: String,
        situation: String,
        victimCount: Int,
        isConscious: Bool,
        isBreathing: Bool,
        hasSevereBleeding: Bool
    ) -> String {
        return """
        DISPATCH SCRIPT:
        1. LOCATION: "\(address)" (\(coordinates))
        2. SITUATION: \(situation)
        3. PEOPLE INVOLVED: \(victimCount) \(victimCount == 1 ? "person" : "people")
        4. CONSCIOUSNESS: \(isConscious ? "Conscious" : "UNCONSCIOUS / UNRESPONSIVE")
        5. BREATHING: \(isBreathing ? "Breathing normally" : "NOT BREATHING / DIFFICULTY")
        6. BLEEDING: \(hasSevereBleeding ? "SEVERE ACTIVE BLEEDING" : "No catastrophic bleeding observed")
        """
    }
}
