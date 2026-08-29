//
//  ContactsStore.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation
import MessageUI
import SwiftUI
import Combine

public struct TrustedContact: Identifiable, Codable, Hashable {
    public var id: String
    public var name: String
    public var relationship: String
    public var phoneNumber: String
    public var isPrimary: Bool
    
    public init(
        id: String = UUID().uuidString,
        name: String,
        relationship: String,
        phoneNumber: String,
        isPrimary: Bool = false
    ) {
        self.id = id
        self.name = name
        self.relationship = relationship
        self.phoneNumber = phoneNumber
        self.isPrimary = isPrimary
    }
}

@MainActor
public final class ContactsStore: ObservableObject {
    public static let shared = ContactsStore()
    
    private let key = "SAHAAY_TRUSTED_CONTACTS_STORAGE"
    
    @Published public var contacts: [TrustedContact] = [] {
        didSet {
            save()
        }
    }
    
    public init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([TrustedContact].self, from: data) {
            self.contacts = decoded
        } else {
            // Default pre-populated contacts for realistic presentation out of the box
            self.contacts = [
                TrustedContact(name: "Mom (Sunita)", relationship: "Mother", phoneNumber: "+91 98765 43210", isPrimary: true),
                TrustedContact(name: "Arjun Mehta", relationship: "Roommate", phoneNumber: "+91 98112 34567", isPrimary: false),
                TrustedContact(name: "Dr. Rajesh Verma", relationship: "Family Physician", phoneNumber: "+91 98223 45678", isPrimary: false)
            ]
            save()
        }
    }
    
    public func addContact(_ contact: TrustedContact) {
        contacts.append(contact)
    }
    
    public func deleteContact(at offsets: IndexSet) {
        contacts.remove(atOffsets: offsets)
    }
    
    public func deleteContact(id: String) {
        contacts.removeAll(where: { $0.id == id })
    }
    
    private func save() {
        if let data = try? JSONEncoder().encode(contacts) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
    
    // MARK: - Emergency Alert Message Composition
    public func composeEmergencyAlertMessage(userName: String, situation: String, address: String, mapsURL: URL?) -> String {
        let timeFormatter = DateFormatter()
        timeFormatter.timeStyle = .short
        timeFormatter.dateStyle = .medium
        let formattedTime = timeFormatter.string(from: Date())
        
        var message = """
        🚨 SAHAAY EMERGENCY ALERT 🚨
        
        \(userName) has triggered an emergency assistance alert.
        
        Situation: \(situation)
        Location: \(address)
        Time: \(formattedTime)
        """
        
        if let url = mapsURL {
            message += "\nLive Map: \(url.absoluteString)"
        }
        
        message += "\n\nPlease try reaching out immediately or contact emergency services."
        return message
    }
    
    // MARK: - Safety Check-In Message
    public func composeSafetyCheckInMessage(userName: String, location: String) -> String {
        return """
        🟢 SAHAAY SAFETY UPDATE
        
        \(userName) has checked in: "I'm safe. No emergency."
        Location: \(location)
        Time: \(Date().formatted(date: .omitted, time: .shortened))
        """
    }
}
