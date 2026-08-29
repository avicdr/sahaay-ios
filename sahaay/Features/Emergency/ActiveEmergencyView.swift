//
//  ActiveEmergencyView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct ActiveEmergencyView: View {
    @ObservedObject var emergencyManager = EmergencyManager.shared
    @ObservedObject var voiceManager = VoiceManager.shared
    @ObservedObject var locationManager = LocationManager.shared
    @ObservedObject var accessibilitySettings = AccessibilitySettings.shared
    
    public let onShowCallScript: () -> Void
    public let onShowLocation: () -> Void
    public let onShowCantSpeak: () -> Void
    public let onShowNotifyContacts: () -> Void
    
    @State private var userMessageText: String = ""
    @State private var isListeningVoice: Bool = false
    
    public init(
        onShowCallScript: @escaping () -> Void,
        onShowLocation: @escaping () -> Void,
        onShowCantSpeak: @escaping () -> Void,
        onShowNotifyContacts: @escaping () -> Void
    ) {
        self.onShowCallScript = onShowCallScript
        self.onShowLocation = onShowLocation
        self.onShowCantSpeak = onShowCantSpeak
        self.onShowNotifyContacts = onShowNotifyContacts
    }
    
    private var quickChips: [String] {
        [
            "They started breathing",
            "Bleeding won't stop",
            "I don't understand",
            "Repeat that",
            "I can't do that"
        ]
    }
    
    public var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 16) {
                    // Immediate Action Banner
                    if let response = emergencyManager.activeResponse {
                        immediateActionHeader(response: response)
                    }
                    
                    // Quick Action Buttons Row
                    quickEmergencyActionsBar
                    
                    // Active Step Card (One Step at a Time)
                    if let response = emergencyManager.activeResponse,
                       !response.steps.isEmpty,
                       emergencyManager.currentStepIndex < response.steps.count {
                        let step = response.steps[emergencyManager.currentStepIndex]
                        EmergencyStepCard(
                            step: step,
                            currentStepIndex: emergencyManager.currentStepIndex,
                            totalSteps: response.steps.count,
                            onDone: {
                                emergencyManager.nextStep()
                            },
                            onNotSure: {
                                emergencyManager.notSureOnStep()
                            },
                            onRepeatVoice: {
                                emergencyManager.repeatCurrentStep()
                            }
                        )
                        .id("current_step")
                        .dynamicTypeSize(accessibilitySettings.largeEmergencyControls ? .accessibility3 : .large)
                    }
                    
                    // Triage Question if available
                    if let response = emergencyManager.activeResponse,
                       let question = response.questions.first {
                        questionCard(question: question)
                    }
                    
                    // Reassurance Box
                    if let reassurance = emergencyManager.activeResponse?.reassurance {
                        reassuranceCard(text: reassurance)
                    }
                    
                    // Live AI Conversation Quick Chips & Input
                    aiConversationSection
                    
                    Spacer(minLength: 24)
                }
                .padding(.horizontal)
                .padding(.top, 12)
            }
        }
    }
    
    // MARK: - Immediate Action Header
    private func immediateActionHeader(response: EmergencyResponse) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: response.severity.iconName)
                        .font(.system(size: 14, weight: .bold))
                    Text(response.severity.label.uppercased())
                        .font(.system(size: 13, weight: .black, design: .rounded))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(response.severity.color)
                .clipShape(Capsule())
                
                Spacer()
                
                // Location status badge
                HStack(spacing: 4) {
                    Image(systemName: locationManager.isLocationReady ? "location.fill" : "location.slash")
                    Text(locationManager.isLocationReady ? "Location Ready" : "Location Unavailable")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                }
                .foregroundColor(locationManager.isLocationReady ? .green : .secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(.secondarySystemBackground))
                .clipShape(Capsule())
            }
            
            Text(response.immediateAction)
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundColor(.primary)
                .lineSpacing(2)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
    
    // MARK: - Quick Actions Bar
    private var quickEmergencyActionsBar: some View {
        HStack(spacing: 8) {
            // Call Emergency Services
            Button(action: {
                HapticManager.shared.actionRequired()
                onShowCallScript()
            }) {
                VStack(spacing: 4) {
                    Image(systemName: "phone.fill")
                        .font(.system(size: 18, weight: .bold))
                    Text("Call 112")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.red)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            
            // I Can't Speak
            Button(action: {
                HapticManager.shared.actionRequired()
                onShowCantSpeak()
            }) {
                VStack(spacing: 4) {
                    Image(systemName: "speaker.slash.fill")
                        .font(.system(size: 18, weight: .bold))
                    Text("Can't Speak")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                }
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            
            // Notify Contacts
            Button(action: {
                HapticManager.shared.actionRequired()
                onShowNotifyContacts()
            }) {
                VStack(spacing: 4) {
                    Image(systemName: "person.2.fill")
                        .font(.system(size: 18, weight: .bold))
                    Text("Contacts")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                }
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            
            // Nearby Map
            Button(action: {
                HapticManager.shared.actionRequired()
                onShowLocation()
            }) {
                VStack(spacing: 4) {
                    Image(systemName: "cross.fill")
                        .font(.system(size: 18, weight: .bold))
                    Text("Nearby")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                }
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }
    
    // MARK: - Triage Question Card
    private func questionCard(question: EmergencyQuestion) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "questionmark.circle.fill")
                    .foregroundColor(.accentColor)
                Text(question.question)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
            }
            
            HStack(spacing: 8) {
                ForEach(question.options, id: \.self) { opt in
                    Button(action: {
                        emergencyManager.sendUserUpdate("\(question.question): \(opt)")
                    }) {
                        Text(opt)
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(Color(.tertiarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
    
    // MARK: - Reassurance Card
    private func reassuranceCard(text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "heart.fill")
                .foregroundColor(.teal)
                .font(.system(size: 18))
            
            Text(text)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.teal.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
    
    // MARK: - Live AI Conversation Section
    private var aiConversationSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("UPDATE SAHAAY")
                .font(.system(size: 12, weight: .black, design: .rounded))
                .foregroundColor(.secondary)
                .tracking(1.0)
            
            // Quick reply chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(quickChips, id: \.self) { chip in
                        Button(action: {
                            emergencyManager.sendUserUpdate(chip)
                        }) {
                            Text(chip)
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(.primary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color(.secondarySystemBackground))
                                .clipShape(Capsule())
                        }
                    }
                }
            }
            
            // Custom Input Box
            HStack(spacing: 10) {
                TextField("Tell Sahaay what changed...", text: $userMessageText)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .submitLabel(.send)
                    .onSubmit {
                        submitMessage()
                    }
                
                if isListeningVoice {
                    Button(action: {
                        voiceManager.stopListening()
                        isListeningVoice = false
                    }) {
                        Image(systemName: "stop.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.red)
                    }
                } else {
                    Button(action: {
                        startVoice()
                    }) {
                        Image(systemName: "mic.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.red)
                    }
                }
                
                if !userMessageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Button(action: {
                        submitMessage()
                    }) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 26))
                            .foregroundColor(.red)
                    }
                }
            }
            .padding(12)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
    
    private func startVoice() {
        HapticManager.shared.actionRequired()
        isListeningVoice = true
        voiceManager.startListening { text in
            self.userMessageText = text
        }
    }
    
    private func submitMessage() {
        guard !userMessageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        let msg = userMessageText
        userMessageText = ""
        emergencyManager.sendUserUpdate(msg)
    }
}
