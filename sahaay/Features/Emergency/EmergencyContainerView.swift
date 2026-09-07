//
//  EmergencyContainerView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI
import MapKit
import MessageUI
import UIKit

public struct EmergencyContainerView: View {
    @ObservedObject var emergencyManager = EmergencyManager.shared
    @ObservedObject var locationManager = LocationManager.shared
    @ObservedObject var voiceManager = VoiceManager.shared
    @ObservedObject var watchManager = WatchSessionManager.shared
    @ObservedObject var connectivityMonitor = ConnectivityMonitor.shared
    @ObservedObject var accessibilitySettings = AccessibilitySettings.shared
    
    @State private var selectedEmergencyTab: EmergencySection = .guide
    @State private var showCallScript: Bool = false
    @State private var showLocationModal: Bool = false
    @State private var showCantSpeakSheet: Bool = false
    @State private var showEndConfirmation: Bool = false
    @State private var showCancelConfirmation: Bool = false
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

                capabilityStatusBar
                
                // Mode indicator
                modeHeader
                
                Divider()
                
                // Main Content Body
                Group {
                    if emergencyManager.sessionState == .paused {
                        pausedEmergencyView
                    } else if emergencyManager.activeResponse == nil && emergencyManager.isLoadingAI {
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
        .confirmationDialog(
            "Cancel Emergency Mode?",
            isPresented: $showCancelConfirmation,
            titleVisibility: .visible
        ) {
            Button("Cancel Emergency", role: .destructive) {
                emergencyManager.cancelEmergency()
            }
            Button("Keep Emergency Active", role: .cancel) {}
        } message: {
            Text("Use this only if the emergency was triggered by mistake. It will not add an incident to history.")
        }
        .contrast(accessibilitySettings.highContrastEmergencyMode ? 1.25 : 1)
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
            
            // Guidance provenance must remain clear during an emergency.
            HStack(spacing: 4) {
                Image(systemName: emergencyManager.guidanceSource.iconName)
                    .font(.system(size: 11))
                Text(emergencyManager.guidanceSource.displayName)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
            }
            .foregroundColor(.secondary)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color(.secondarySystemBackground))
            .clipShape(Capsule())
            
            Spacer()

            if emergencyManager.sessionState == .active {
                Button("Pause") {
                    emergencyManager.pauseEmergency()
                }
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(.primary)
            }

            Button(action: {
                showCancelConfirmation = true
            }) {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.secondary)
                    .padding(8)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(Circle())
            }
            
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
            if let message = emergencyManager.aiRequestState.userVisibleMessage {
                Text(message)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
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

    private var capabilityStatusBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                capabilityPill(
                    title: connectivityMonitor.isOnline ? "Network" : "Offline",
                    icon: connectivityMonitor.isOnline ? "wifi" : "wifi.slash",
                    isAvailable: connectivityMonitor.isOnline
                )
                capabilityPill(
                    title: locationManager.isLocationFresh ? "GPS" : "GPS limited",
                    icon: locationManager.isLocationFresh ? "location.fill" : "location.slash",
                    isAvailable: locationManager.isLocationFresh
                )
                capabilityPill(
                    title: MessageComposer.canSendText ? "Messages" : "Messages unavailable",
                    icon: "message.fill",
                    isAvailable: MessageComposer.canSendText
                )
                capabilityPill(
                    title: voiceManager.speechPermissionGranted ? "Voice" : "Voice limited",
                    icon: voiceManager.speechPermissionGranted ? "waveform" : "waveform.slash",
                    isAvailable: voiceManager.speechPermissionGranted
                )
                capabilityPill(
                    title: watchManager.isWatchAppInstalled ? (watchManager.isWatchPaired ? "Watch paired" : "Watch offline") : "No Watch",
                    icon: "applewatch",
                    isAvailable: watchManager.isWatchPaired && watchManager.isWatchAppInstalled
                )
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .background(Color(.secondarySystemBackground))
    }

    private func capabilityPill(title: String, icon: String, isAvailable: Bool) -> some View {
        Label(title, systemImage: icon)
            .font(.system(size: 11, weight: .bold, design: .rounded))
            .foregroundColor(isAvailable ? .green : .orange)
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .background((isAvailable ? Color.green : Color.orange).opacity(0.12))
            .clipShape(Capsule())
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

    private var pausedEmergencyView: some View {
        VStack(spacing: 20) {
            Image(systemName: "pause.circle.fill")
                .font(.system(size: 48))
                .foregroundColor(.orange)
            Text("Emergency Guidance Paused")
                .font(.system(size: 22, weight: .bold, design: .rounded))
            Text("Your emergency session and current step are saved on this device. Resume when you are ready.")
                .font(.system(size: 15, design: .rounded))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Button("Resume Guidance") {
                emergencyManager.resumeEmergency()
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
        }
        .padding(28)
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
    @State private var statusMessage: String?
    @State private var messageDraft: MessageDraft?
    @State private var pendingContacts: [TrustedContact] = []
    @State private var selectedContactIDs: Set<String> = []
    @State private var showRecipientReview = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Image(systemName: "person.2.wave.2.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.red)
                    
                    Text("Notify Trusted Contacts")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                    
                    Text("Choose recipients, review the location status, then open Messages to send your alert.")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top)

                locationStatusCard
                
                if showSuccessMessage {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.green)
                        Text(statusMessage ?? "Alert sent to \(notifiedCount) contact(s).")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                    }
                    .padding()
                    .background(Color.green.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                List {
                    ForEach(contactsStore.contacts) { contact in
                        Button {
                            toggleSelection(for: contact)
                        } label: {
                            HStack {
                                Image(systemName: selectedContactIDs.contains(contact.id) ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 22))
                                    .foregroundColor(selectedContactIDs.contains(contact.id) ? .red : .secondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(contact.name)
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                Text("\(contact.relationship) • \(contact.phoneNumber)")
                                    .font(.system(size: 13, weight: .regular, design: .rounded))
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .listStyle(.insetGrouped)
                
                Button(action: {
                    showRecipientReview = true
                }) {
                    HStack {
                        Image(systemName: "message.fill")
                        Text("REVIEW & OPEN MESSAGES (\(selectedContacts.count))")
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
                .disabled(selectedContacts.isEmpty)
                .opacity(selectedContacts.isEmpty ? 0.45 : 1)
            }
            .navigationTitle("Trusted Circle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .sheet(item: $messageDraft) { draft in
            MessageComposer(draft: draft) { result in
                handleMessageResult(result)
            }
        }
        .confirmationDialog(
            "Review emergency alert recipients",
            isPresented: $showRecipientReview,
            titleVisibility: .visible
        ) {
            Button("Open Messages for \(selectedContacts.count) Contact(s)") {
                let skippedCount = contactsStore.contacts.count - selectedContacts.count
                emergencyManager.addTimelineEvent(
                    title: "Emergency Recipients Reviewed",
                    detail: "Selected \(selectedContacts.count) contact(s). \(skippedCount) contact(s) not selected.",
                    icon: "person.2.fill"
                )
                presentMessageComposer(for: selectedContacts)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Recipients: \(selectedContacts.map(\.name).joined(separator: ", ")). \(locationManager.locationStatusText). \(locationManager.locationDetailText)")
        }
    }

    private var selectedContacts: [TrustedContact] {
        contactsStore.contacts.filter { selectedContactIDs.contains($0.id) }
    }

    private var locationStatusCard: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: locationManager.isLocationFresh ? "location.fill" : "location.slash")
                .foregroundColor(locationManager.isLocationFresh ? .green : .orange)
            VStack(alignment: .leading, spacing: 2) {
                Text(locationManager.locationStatusText)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                Text(locationManager.locationDetailText)
                    .font(.system(size: 12, design: .rounded))
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding(12)
        .background((locationManager.isLocationFresh ? Color.green : Color.orange).opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.horizontal)
    }

    private func toggleSelection(for contact: TrustedContact) {
        HapticManager.shared.actionRequired()
        if selectedContactIDs.contains(contact.id) {
            selectedContactIDs.remove(contact.id)
        } else {
            selectedContactIDs.insert(contact.id)
        }
    }

    private func presentMessageComposer(for contacts: [TrustedContact]) {
        guard !contacts.isEmpty else { return }
        let message = contactsStore.composeEmergencyAlertMessage(
            userName: profileStore.profile.fullName,
            situation: emergencyManager.emergencyType.title,
            address: locationManager.emergencyLocationDescription,
            mapsURL: locationManager.shareableMapsURL
        )

        guard MessageComposer.canSendText else {
            UIPasteboard.general.string = message
            pendingContacts = []
            statusMessage = "Messaging is unavailable. The emergency alert was copied for sharing."
            showSuccessMessage = true
            emergencyManager.addTimelineEvent(
                title: "Emergency Alert Copied",
                detail: "Messages is unavailable on this device.",
                icon: "doc.on.doc.fill"
            )
            return
        }

        pendingContacts = contacts
        messageDraft = MessageDraft(recipients: contacts.map(\.phoneNumber), body: message)
        emergencyManager.addTimelineEvent(
            title: "Emergency Message Composer Opened",
            detail: "Review and send the alert in Messages. No message has been sent yet.",
            icon: "message.fill"
        )
    }

    private func handleMessageResult(_ result: MessageComposeResult) {
        switch result {
        case .sent:
            notifiedCount += pendingContacts.count
            statusMessage = "Emergency alert sent to \(pendingContacts.count) contact(s)."
            for contact in pendingContacts {
                emergencyManager.addTimelineEvent(
                    title: "Alert Sent to \(contact.name)",
                    detail: "Emergency SMS sent to \(contact.phoneNumber).",
                    icon: "message.fill"
                )
            }
        case .cancelled:
            statusMessage = "Emergency alert was cancelled before sending."
            emergencyManager.addTimelineEvent(title: "Emergency Message Cancelled", detail: "No contact alert was sent.", icon: "xmark.circle")
        case .failed:
            statusMessage = "Emergency alert could not be sent."
            emergencyManager.addTimelineEvent(title: "Emergency Message Failed", detail: "No contact alert was sent.", icon: "xmark.circle", isAlert: true)
        @unknown default:
            statusMessage = "Emergency alert was not completed."
        }
        pendingContacts = []
        showSuccessMessage = true
    }
}
