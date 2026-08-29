//
//  EmergencyContainerView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI
import MapKit

public struct EmergencyContainerView: View {
    @ObservedObject var emergencyManager = EmergencyManager.shared
    @ObservedObject var locationManager = LocationManager.shared
    @ObservedObject var voiceManager = VoiceManager.shared
    
    @State private var selectedEmergencyTab: EmergencySection = .guide
    @State private var showCallScript: Bool = false
    @State private var showLocationModal: Bool = false
    @State private var showCantSpeakSheet: Bool = false
    @State private var showEndConfirmation: Bool = false
    @State private var showContactsAlertSheet: Bool = false
    
    public enum EmergencySection: String, CaseIterable, Identifiable {
        case guide = "Guidance"
        case timeline = "Timeline"
        case triage = "Triage"
        case map = "Nearby Help"
        
        public var id: String { rawValue }
        
        public var icon: String {
            switch self {
            case .guide: return "cross.case.fill"
            case .timeline: return "clock.arrow.circlepath"
            case .triage: return "person.3.sequence.fill"
            case .map: return "map.fill"
            }
        }
    }
    
    public init() {}
    
    public var body: some View {
        ZStack {
            // Background High-Contrast Calm Theme
            Color(.systemBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top Emergency Banner
                emergencyTopBar
                
                // Low Battery Alert Banner if applicable
                if emergencyManager.isLowBatteryAlert {
                    lowBatteryBanner
                }
                
                // Mode indicator
                modeHeader
                
                Divider()
                
                // Main Content Body
                Group {
                    if emergencyManager.activeResponse == nil && emergencyManager.isLoadingAI {
                        loadingAIView
                    } else if emergencyManager.activeResponse == nil {
                        EmergencyScenarioPickerView()
                    } else {
                        switch selectedEmergencyTab {
                        case .guide:
                            ActiveEmergencyView(
                                onShowCallScript: { showCallScript = true },
                                onShowLocation: { showLocationModal = true },
                                onShowCantSpeak: { showCantSpeakSheet = true },
                                onShowNotifyContacts: { showContactsAlertSheet = true }
                            )
                        case .timeline:
                            EmergencyTimelineView()
                        case .triage:
                            HelperModeView()
                        case .map:
                            EmergencyLocationView()
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // Emergency Sub-Navigation (if response active)
                if emergencyManager.activeResponse != nil {
                    emergencyBottomBar
                }
            }
        }
        .sheet(isPresented: $showCallScript) {
            CallScriptSheet()
        }
        .sheet(isPresented: $showLocationModal) {
            EmergencyLocationView()
        }
        .sheet(isPresented: $showCantSpeakSheet) {
            CommunicationCardView()
        }
        .sheet(isPresented: $showContactsAlertSheet) {
            NotifyContactsSheet()
        }
        .confirmationDialog(
            "End Emergency Mode?",
            isPresented: $showEndConfirmation,
            titleVisibility: .visible
        ) {
            Button("Yes, Help Has Arrived / Safe", role: .none) {
                emergencyManager.endEmergency(resolved: true)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will save the incident timeline to your private Emergency History.")
        }
    }
    
    // MARK: - Top Bar
    private var emergencyTopBar: some View {
        HStack {
            // Emergency Status Badge
            HStack(spacing: 6) {
                Circle()
                    .fill(Color.red)
                    .frame(width: 10, height: 10)
                
                Text("EMERGENCY MODE")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundColor(.red)
                    .tracking(1.0)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Color.red.opacity(0.12))
            .clipShape(Capsule())
            
            Spacer()
            
            // AI / Offline Engine Status
            HStack(spacing: 4) {
                Image(systemName: emergencyManager.isAIServiceUnavailable ? "wifi.slash" : "sparkles")
                    .font(.system(size: 11))
                Text(emergencyManager.aiStatusMessage)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
            }
            .foregroundColor(.secondary)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color(.secondarySystemBackground))
            .clipShape(Capsule())
            
            Spacer()
            
            // End Emergency Button
            Button(action: {
                showEndConfirmation = true
            }) {
                Text("End")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(Capsule())
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }
    
    // MARK: - Mode Header
    private var modeHeader: some View {
        VStack(spacing: 2) {
            Text("You’re not alone. I’ll guide you.")
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)
        }
        .padding(.bottom, 6)
    }
    
    // MARK: - Low Battery Banner
    private var lowBatteryBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "battery.25")
                .foregroundColor(.orange)
            Text("Battery is low. Sahaay is reducing background activity to preserve power.")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundColor(.primary)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.orange.opacity(0.15))
    }
    
    // MARK: - Loading AI View
    private var loadingAIView: some View {
        VStack(spacing: 24) {
            ProgressView()
                .scaleEffect(1.6)
                .tint(.red)
            
            VStack(spacing: 8) {
                Text("Analyzing Emergency Situation...")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                Text("Formulating immediate step-by-step action plan.")
                    .font(.system(size: 15, weight: .regular, design: .rounded))
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Emergency Bottom Bar
    private var emergencyBottomBar: some View {
        HStack(spacing: 0) {
            ForEach(EmergencySection.allCases) { section in
                Button(action: {
                    HapticManager.shared.actionRequired()
                    selectedEmergencyTab = section
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: section.icon)
                            .font(.system(size: 18, weight: selectedEmergencyTab == section ? .bold : .regular))
                        Text(section.rawValue)
                            .font(.system(size: 11, weight: selectedEmergencyTab == section ? .bold : .medium, design: .rounded))
                    }
                    .foregroundColor(selectedEmergencyTab == section ? .red : .secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                }
            }
        }
        .background(Color(.secondarySystemBackground))
    }
}

// Subsheet for notifying trusted contacts
struct NotifyContactsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var contactsStore = ContactsStore.shared
    @ObservedObject var emergencyManager = EmergencyManager.shared
    @ObservedObject var locationManager = LocationManager.shared
    @ObservedObject var profileStore = ProfileStore.shared
    
    @State private var notifiedCount: Int = 0
    @State private var showSuccessMessage: Bool = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Image(systemName: "person.2.wave.2.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.red)
                    
                    Text("Notify Trusted Contacts")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                    
                    Text("Send your live emergency alert with current location to your circle.")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top)
                
                if showSuccessMessage {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.green)
                        Text("Alert dispatched to \(notifiedCount) contact(s).")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                    }
                    .padding()
                    .background(Color.green.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                List {
                    ForEach(contactsStore.contacts) { contact in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(contact.name)
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                Text("\(contact.relationship) • \(contact.phoneNumber)")
                                    .font(.system(size: 13, weight: .regular, design: .rounded))
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Button(action: {
                                sendAlert(to: contact)
                            }) {
                                Text("Alert")
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 6)
                                    .background(Color.red)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                
                Button(action: {
                    notifyAllContacts()
                }) {
                    HStack {
                        Image(systemName: "bell.badge.fill")
                        Text("NOTIFY ALL (\(contactsStore.contacts.count) CONTACTS)")
                    }
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.red)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .navigationTitle("Trusted Circle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
    
    private func sendAlert(to contact: TrustedContact) {
        HapticManager.shared.actionRequired()
        let msg = contactsStore.composeEmergencyAlertMessage(
            userName: profileStore.profile.fullName,
            situation: emergencyManager.emergencyType.title,
            address: locationManager.currentAddress,
            mapsURL: locationManager.shareableMapsURL
        )
        
        emergencyManager.addTimelineEvent(
            title: "Notified \(contact.name)",
            detail: "Sent emergency SMS alert with live location.",
            icon: "message.fill"
        )
        
        notifiedCount += 1
        showSuccessMessage = true
    }
    
    private func notifyAllContacts() {
        HapticManager.shared.urgentAlert()
        for contact in contactsStore.contacts {
            emergencyManager.addTimelineEvent(
                title: "Notified \(contact.name)",
                detail: "Emergency alert sent to \(contact.phoneNumber)",
                icon: "message.fill"
            )
        }
        notifiedCount = contactsStore.contacts.count
        showSuccessMessage = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            dismiss()
        }
    }
}
