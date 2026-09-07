//
//  EmergencyScenarioPickerView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct EmergencyScenarioPickerView: View {
    @ObservedObject var emergencyManager = EmergencyManager.shared
    @ObservedObject var voiceManager = VoiceManager.shared
    
    @State private var customDescription: String = ""
    @State private var isListening: Bool = false
    
    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    public init() {}
    
    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 4) {
                    Text("What happened?")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text("Select a category or describe what you see:")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                .padding(.top, 8)
                
                // Voice / Custom Input Bar
                HStack(spacing: 10) {
                    Image(systemName: "waveform")
                        .foregroundColor(.red)
                        .font(.system(size: 18))
                    
                    TextField("Describe situation (e.g., 'fell from stairs')...", text: $customDescription)
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .submitLabel(.send)
                        .onSubmit {
                            submitCustom()
                        }
                    
                    if isListening {
                        Button(action: {
                            voiceManager.stopListening()
                            isListening = false
                        }) {
                            Image(systemName: "stop.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.red)
                        }
                    } else {
                        Button(action: {
                            startVoiceInput()
                        }) {
                            Image(systemName: "mic.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.red)
                        }
                    }
                    
                    if !customDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Button(action: {
                            submitCustom()
                        }) {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.red)
                        }
                    }
                }
                .padding(14)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(.horizontal)
                
                // Emergency Category Grid
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(EmergencyType.allCases) { type in
                        Button(action: {
                            HapticManager.shared.actionRequired()
                            emergencyManager.startEmergency(
                                type: type,
                                helperMode: emergencyManager.isHelperMode,
                                initialDescription: type.title,
                                source: .scenarioPicker
                            )
                        }) {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: type.icon)
                                        .font(.system(size: 24, weight: .bold))
                                        .foregroundColor(.red)
                                    Spacer()
                                    if type.isLifeThreatening {
                                        Text("CRITICAL")
                                            .font(.system(size: 10, weight: .black, design: .rounded))
                                            .foregroundColor(.red)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color.red.opacity(0.12))
                                            .clipShape(Capsule())
                                    }
                                }
                                
                                Text(type.title)
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundColor(.primary)
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, minHeight: 110, alignment: .topLeading)
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }
                        .buttonStyle(ScaleButtonStyle())
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
        }
    }
    
    private func startVoiceInput() {
        HapticManager.shared.actionRequired()
        isListening = true
        voiceManager.startListening { transcribed in
            self.customDescription = transcribed
        }
    }
    
    private func submitCustom() {
        guard !customDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        HapticManager.shared.actionRequired()
        emergencyManager.startEmergency(
            type: .other,
            helperMode: emergencyManager.isHelperMode,
            initialDescription: customDescription,
            source: .scenarioPicker
        )
    }
}
