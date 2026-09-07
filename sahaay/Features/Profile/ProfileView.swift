//
//  ProfileView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct ProfileView: View {
    @ObservedObject var profileStore = ProfileStore.shared
    @ObservedObject var contactsStore = ContactsStore.shared
    @ObservedObject var accessibilitySettings = AccessibilitySettings.shared
    
    @State private var showDigitalCard: Bool = false
    @State private var showPrivacyPolicy: Bool = false
    @State private var showAddContactSheet: Bool = false
    
    // Groq configuration state
    @State private var groqKeyInput: String = Secrets.groqAPIKey
    @State private var isKeySaved: Bool = false
    @State private var selectedModel: String = Secrets.groqModel
    @State private var selectedRegion: EmergencyRegion = EmergencyCallService.shared.currentRegion
    
    // Contact sheet state
    @State private var newContactName: String = ""
    @State private var newContactRel: String = "Friend"
    @State private var newContactPhone: String = ""
    @State private var newContactPrimary: Bool = false
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            Form {
                // Digital Emergency Card Hero Button
                Section {
                    Button(action: {
                        HapticManager.shared.actionRequired()
                        showDigitalCard = true
                    }) {
                        HStack(spacing: 16) {
                            Image(systemName: "cross.case.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.red)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("View Digital Emergency Card")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundColor(.primary)
                                Text("High-contrast summary for paramedics")
                                    .font(.system(size: 12, weight: .regular, design: .rounded))
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
                
                // Medical Profile Information
                Section("Medical ID & Personal Details") {
                    TextField("Full Name", text: $profileStore.profile.fullName)
                    TextField("Age", text: $profileStore.profile.age)
                        .keyboardType(.numberPad)
                    
                    Picker("Blood Group", selection: $profileStore.profile.bloodType) {
                        ForEach(["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-", "Unknown"], id: \.self) {
                            Text($0).tag($0)
                        }
                    }
                    
                    TextField("Allergies (e.g. Penicillin, Peanuts)", text: $profileStore.profile.allergies)
                    TextField("Current Medications (e.g. Inhaler)", text: $profileStore.profile.medications)
                    TextField("Medical Conditions (e.g. Asthma, Diabetes)", text: $profileStore.profile.medicalConditions)
                    TextField("Accessibility Needs", text: $profileStore.profile.accessibilityNeeds)
                    
                    Picker("Preferred Language", selection: $profileStore.profile.preferredLanguage) {
                        ForEach(["English", "Hindi", "Spanish", "French", "Tamil", "Telugu", "Bengali"], id: \.self) {
                            Text($0).tag($0)
                        }
                    }
                    
                    Toggle("Organ Donor", isOn: $profileStore.profile.organDonor)
                    
                    TextField("Additional Emergency Notes", text: $profileStore.profile.emergencyNotes, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                // Trusted Circle Contacts
                Section {
                    ForEach(contactsStore.contacts) { contact in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                HStack {
                                    Text(contact.name)
                                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                                    if contact.isPrimary {
                                        Text("PRIMARY")
                                            .font(.system(size: 9, weight: .black, design: .rounded))
                                            .foregroundColor(.red)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color.red.opacity(0.12))
                                            .clipShape(Capsule())
                                    }
                                }
                                Text("\(contact.relationship) • \(contact.phoneNumber)")
                                    .font(.system(size: 12, design: .rounded))
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .onDelete(perform: contactsStore.deleteContact)
                    
                    Button(action: {
                        newContactName = ""
                        newContactRel = "Family"
                        newContactPhone = ""
                        newContactPrimary = false
                        showAddContactSheet = true
                    }) {
                        Label("Add Trusted Contact", systemImage: "plus.circle.fill")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                    }
                } header: {
                    Text("Trusted Circle (\(contactsStore.contacts.count))")
                } footer: {
                    Text("Your trusted circle is notified with your live GPS location during an emergency.")
                }
                
                // Emergency Calling Region
                Section("Emergency Calling Region") {
                    Picker("Active Region", selection: $selectedRegion) {
                        ForEach(EmergencyRegion.allCases) { reg in
                            Text(reg.rawValue).tag(reg)
                        }
                    }
                    .onChange(of: selectedRegion) { _, newReg in
                        EmergencyCallService.shared.currentRegion = newReg
                    }
                }

                Section {
                    Toggle("Large Emergency Controls", isOn: $accessibilitySettings.largeEmergencyControls)
                    Toggle("High Contrast Emergency Mode", isOn: $accessibilitySettings.highContrastEmergencyMode)
                } header: {
                    Text("Emergency Accessibility")
                } footer: {
                    Text("These settings increase readability and contrast in active emergency guidance.")
                }
                
                // Groq AI Configuration Layer
                Section {
                    SecureField("GROQ_API_KEY (gsk_...)", text: $groqKeyInput)
                    
                    HStack {
                        Button("Save API Key") {
                            Secrets.setUserGroqKey(groqKeyInput)
                            HapticManager.shared.confirmation()
                            isKeySaved = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                isKeySaved = false
                            }
                        }
                        .font(.system(size: 14, weight: .bold))
                        
                        Spacer()
                        
                        if isKeySaved {
                            Text("Saved!")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.green)
                        }
                        
                        if Secrets.isGroqConfigured {
                            Button("Clear") {
                                Secrets.clearUserGroqKey()
                                groqKeyInput = ""
                            }
                            .font(.system(size: 13))
                            .foregroundColor(.red)
                        }
                    }
                    
                    Picker("Groq LLM Model", selection: $selectedModel) {
                        Text("llama-3.3-70b-versatile").tag("llama-3.3-70b-versatile")
                        Text("llama-3.1-8b-instant").tag("llama-3.1-8b-instant")
                        Text("mixtral-8x7b-32768").tag("mixtral-8x7b-32768")
                    }
                    .onChange(of: selectedModel) { _, newModel in
                        Secrets.setGroqModel(newModel)
                    }
                } header: {
                    Text("Groq AI Configuration")
                } footer: {
                    Text(Secrets.isGroqConfigured ? "✓ Groq API configured. Cloud AI enhancement is optional during an emergency." : "⚠️ No Groq API Key set. Sahaay is operating using high-fidelity offline first-aid protocols.")
                }
                
                // Privacy & Transparency
                Section {
                    Button(action: {
                        showPrivacyPolicy = true
                    }) {
                        HStack {
                            Image(systemName: "lock.shield.fill")
                                .foregroundColor(.accentColor)
                            Text("Privacy & Safety Policy")
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Emergency Profile")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showDigitalCard) {
                DigitalEmergencyCardView()
            }
            .sheet(isPresented: $showPrivacyPolicy) {
                PrivacyPolicyView()
            }
            .sheet(isPresented: $showAddContactSheet) {
                NavigationStack {
                    Form {
                        Section("Contact Details") {
                            TextField("Name (e.g., Mom / Rahul)", text: $newContactName)
                            TextField("Relationship (e.g., Mother / Partner)", text: $newContactRel)
                            TextField("Phone Number (with country code)", text: $newContactPhone)
                                .keyboardType(.phonePad)
                            Toggle("Set as Primary Contact", isOn: $newContactPrimary)
                        }
                    }
                    .navigationTitle("Add Contact")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") { showAddContactSheet = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") {
                                guard !newContactName.isEmpty, !newContactPhone.isEmpty else { return }
                                let contact = TrustedContact(
                                    name: newContactName,
                                    relationship: newContactRel,
                                    phoneNumber: newContactPhone,
                                    isPrimary: newContactPrimary
                                )
                                contactsStore.addContact(contact)
                                showAddContactSheet = false
                            }
                        }
                    }
                }
            }
        }
    }
}
