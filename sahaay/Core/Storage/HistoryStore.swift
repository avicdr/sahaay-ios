//
//  HistoryStore.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation
import SwiftUI
import Combine

@MainActor
public final class HistoryStore: ObservableObject {
    public static let shared = HistoryStore()
    
    private let key = "SAHAAY_EMERGENCY_INCIDENTS_HISTORY"
    
    @Published public var incidents: [EmergencyIncident] = [] {
        didSet {
            save()
        }
    }
    
    public init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([EmergencyIncident].self, from: data) {
            self.incidents = decoded
        } else {
            // Seed a realistic sample record
            self.incidents = [
                EmergencyIncident(
                    date: Calendar.current.date(byAdding: .day, value: -12, to: Date()) ?? Date(),
                    emergencyType: .choking,
                    durationSeconds: 195,
                    actionsTaken: ["Delivered 5 back blows", "Performed Heimlich maneuver", "Cleared airway obstruction", "Contacted Mom"],
                    locationDescription: "Central Plaza Mall, Sector 29",
                    contactsNotified: ["Mom (Sunita)"],
                    severity: .critical,
                    resolvedSuccessfully: true
                )
            ]
            save()
        }
    }
    
    public func addIncident(_ incident: EmergencyIncident) {
        incidents.insert(incident, at: 0)
    }
    
    public func deleteIncident(at offsets: IndexSet) {
        incidents.remove(atOffsets: offsets)
    }
    
    public func deleteIncident(id: String) {
        incidents.removeAll(where: { $0.id == id })
    }
    
    public func clearAll() {
        incidents.removeAll()
    }
    
    private func save() {
        if let data = try? JSONEncoder().encode(incidents) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
