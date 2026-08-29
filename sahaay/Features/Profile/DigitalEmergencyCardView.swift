//
//  DigitalEmergencyCardView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct DigitalEmergencyCardView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var profileStore = ProfileStore.shared
    @ObservedObject var contactsStore = ContactsStore.shared
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Medical ID Card Container
                    VStack(alignment: .leading, spacing: 20) {
                        // Card Header
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("EMERGENCY MEDICAL CARD")
                                    .font(.system(size: 12, weight: .black, design: .rounded))
                                    .foregroundColor(.red)
                                    .tracking(1.0)
                                Text(profileStore.profile.fullName)
                                    .font(.system(size: 26, weight: .black, design: .rounded))
                                    .foregroundColor(.primary)
                            }
                            Spacer()
                            Image(systemName: "staroflife.fill")
                                .font(.system(size: 36))
                                .foregroundColor(.red)
                        }
                        
                        Divider()
                        
                        // Key Medical Grid
                        HStack(spacing: 20) {
                            medicalField(label: "BLOOD TYPE", value: profileStore.profile.bloodType.isEmpty ? "—" : profileStore.profile.bloodType, isHighlight: true)
                            medicalField(label: "AGE", value: profileStore.profile.age.isEmpty ? "—" : "\(profileStore.profile.age) yrs")
                            medicalField(label: "ORGAN DONOR", value: profileStore.profile.organDonor ? "YES" : "NO")
                        }
                        
                        Divider()
                        
                        // Allergies & Conditions
                        VStack(alignment: .leading, spacing: 14) {
                            medicalRow(label: "ALLERGIES & REACTIONS", value: profileStore.profile.allergies.isEmpty ? "None known" : profileStore.profile.allergies, icon: "allergens")
                            medicalRow(label: "CURRENT MEDICATIONS", value: profileStore.profile.medications.isEmpty ? "None listed" : profileStore.profile.medications, icon: "pills.fill")
                            medicalRow(label: "MEDICAL CONDITIONS", value: profileStore.profile.medicalConditions.isEmpty ? "None listed" : profileStore.profile.medicalConditions, icon: "cross.case.fill")
                            medicalRow(label: "PREFERRED LANGUAGE", value: profileStore.profile.preferredLanguage, icon: "globe")
                        }
                        
                        Divider()
                        
                        // Primary Emergency Contact
                        if let primaryContact = contactsStore.contacts.first(where: { $0.isPrimary }) ?? contactsStore.contacts.first {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("PRIMARY EMERGENCY CONTACT")
                                    .font(.system(size: 11, weight: .black, design: .rounded))
                                    .foregroundColor(.secondary)
                                
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(primaryContact.name)
                                            .font(.system(size: 16, weight: .bold, design: .rounded))
                                        Text("\(primaryContact.relationship) • \(primaryContact.phoneNumber)")
                                            .font(.system(size: 14, weight: .medium, design: .rounded))
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    Button(action: {
                                        EmergencyCallService.shared.dial(number: primaryContact.phoneNumber)
                                    }) {
                                        Image(systemName: "phone.circle.fill")
                                            .font(.system(size: 32))
                                            .foregroundColor(.green)
                                    }
                                }
                            }
                        }
                        
                        // Emergency Notes
                        if !profileStore.profile.emergencyNotes.isEmpty {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("ADDITIONAL EMERGENCY NOTES")
                                    .font(.system(size: 11, weight: .black, design: .rounded))
                                    .foregroundColor(.secondary)
                                Text(profileStore.profile.emergencyNotes)
                                    .font(.system(size: 14, weight: .regular, design: .rounded))
                                    .foregroundColor(.primary)
                            }
                        }
                    }
                    .padding(24)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Color.red.opacity(0.3), lineWidth: 2)
                    )
                    
                    // Privacy Note
                    HStack(spacing: 8) {
                        Image(systemName: "lock.shield.fill")
                            .foregroundColor(.secondary)
                        Text("This card is stored entirely on-device and can be presented to paramedics or first responders without unlocking sensitive apps.")
                            .font(.system(size: 12, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                }
                .padding()
            }
            .navigationTitle("Digital Emergency Card")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
    
    private func medicalField(label: String, value: String, isHighlight: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 10, weight: .black, design: .rounded))
                .foregroundColor(.secondary)
                .tracking(0.5)
            Text(value)
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundColor(isHighlight ? .red : .primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func medicalRow(label: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 10, weight: .black, design: .rounded))
                .foregroundColor(.secondary)
                .tracking(0.5)
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .foregroundColor(.red)
                Text(value)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(.primary)
            }
        }
    }
}
