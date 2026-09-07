//
//  AcademyDemoView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct AcademyDemoView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var currentStepIndex: Int = 0
    @State private var isAutoPlaying: Bool = false
    @State private var timer: Timer?
    
    public struct DemoStep: Identifiable {
        public let id: Int
        public let title: String
        public let subtitle: String
        public let narrative: String
        public let systemIcon: String
        public let iconColor: Color
    }
    
    private let demoSteps: [DemoStep] = [
        DemoStep(
            id: 0,
            title: "1. The Calm State",
            subtitle: "Preparedness before crisis",
            narrative: "The evaluator starts on the Home Screen. The app displays 'You're prepared' with a 78% readiness indicator, showing offline guides and emergency profile configured.",
            systemIcon: "shield.checkmark.fill",
            iconColor: .green
        ),
        DemoStep(
            id: 1,
            title: "2. Intentional SOS Activation",
            subtitle: "Hold-to-activate circular progress",
            narrative: "The user presses and holds the circular SOS button for 1.4 seconds. Haptic pulses escalate as the ring completes, preventing panic mis-taps.",
            systemIcon: "sos",
            iconColor: .red
        ),
        DemoStep(
            id: 2,
            title: "3. Focused Emergency Mode",
            subtitle: "Normal navigation disappears",
            narrative: "The interface instantly transforms into a high-contrast emergency screen: 'You’re not alone. I’ll guide you.' The evaluator selects 'Someone is unconscious'.",
            systemIcon: "bed.double.fill",
            iconColor: .orange
        ),
        DemoStep(
            id: 3,
            title: "4. AI Triage & Direct Escalation",
            subtitle: "No diagnosis — Immediate life safety",
            narrative: "Sahaay assesses the situation: 'Call emergency services (112) immediately and check if the person is breathing.' Groq / Offline engine delivers structured steps.",
            systemIcon: "sparkles",
            iconColor: .blue
        ),
        DemoStep(
            id: 4,
            title: "5. One-Step-at-a-Time CPR Guidance",
            subtitle: "Never overwhelming the responder",
            narrative: "STEP 1: 'Check for normal breathing.' The responder taps DONE. STEP 2: 'Place hands in center of chest and push hard and fast.' Voice guidance reads aloud.",
            systemIcon: "heart.fill",
            iconColor: .red
        ),
        DemoStep(
            id: 5,
            title: "6. Live Location & Dispatch Script",
            subtitle: "Precise coordinates ready for 112",
            narrative: "CoreLocation locks GPS accuracy. Sahaay auto-generates the 6-point teleprompter script for the 112 emergency dispatcher.",
            systemIcon: "location.fill",
            iconColor: .accentColor
        ),
        DemoStep(
            id: 6,
            title: "7. Trusted Circle Alert Dispatched",
            subtitle: "Live location sent to Mom",
            narrative: "An emergency SMS alert is prepared for Mom with live Apple Maps link and incident timestamp: 'Aditya may need assistance.'",
            systemIcon: "person.2.fill",
            iconColor: .teal
        ),
        DemoStep(
            id: 7,
            title: "8. Help is on the Way",
            subtitle: "Sahaay stays until arrival",
            narrative: "Ambulance dispatched. Full incident timeline logged to private history. Sahaay remains on-screen providing continuous metronome pacing until paramedics arrive.",
            systemIcon: "staroflife.fill",
            iconColor: .green
        )
    ]
    
    public init() {}
    
    public var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 4) {
                    Text("Apple Developer Academy")
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .foregroundColor(.accentColor)
                        .tracking(1.0)
                    Text("Sahaay 90-Second Walkthrough")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                }
                .padding(.top, 8)
                
                // Active Step Card
                let step = demoSteps[currentStepIndex]
                VStack(alignment: .leading, spacing: 20) {
                    HStack(spacing: 16) {
                        Image(systemName: step.systemIcon)
                            .font(.system(size: 36))
                            .foregroundColor(step.iconColor)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(step.title)
                                .font(.system(size: 20, weight: .black, design: .rounded))
                                .foregroundColor(.primary)
                            Text(step.subtitle)
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Text(step.narrative)
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(.primary)
                        .lineSpacing(5)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(step.iconColor.opacity(0.3), lineWidth: 1.5)
                )
                
                // Progress Bar
                HStack(spacing: 6) {
                    ForEach(0..<demoSteps.count, id: \.self) { idx in
                        Capsule()
                            .fill(idx <= currentStepIndex ? Color.accentColor : Color(.separator))
                            .frame(height: 6)
                            .animation(.easeInOut, value: currentStepIndex)
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Presentation Controls
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        Button(action: {
                            if currentStepIndex > 0 {
                                HapticManager.shared.actionRequired()
                                currentStepIndex -= 1
                            }
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.primary)
                                .padding(16)
                                .background(Color(.secondarySystemBackground))
                                .clipShape(Circle())
                        }
                        .disabled(currentStepIndex == 0)
                        
                        Button(action: {
                            toggleAutoPlay()
                        }) {
                            HStack {
                                Image(systemName: isAutoPlaying ? "pause.fill" : "play.fill")
                                Text(isAutoPlaying ? "Pause Walkthrough" : "Auto-Play Walkthrough")
                            }
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.accentColor)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        
                        Button(action: {
                            advanceStep()
                        }) {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.primary)
                                .padding(16)
                                .background(Color(.secondarySystemBackground))
                                .clipShape(Circle())
                        }
                    }
                    
                    // Live Experience Trigger
                    Button(action: {
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            EmergencyManager.shared.startEmergency(
                                type: .unconscious,
                                helperMode: false,
                                initialDescription: "Someone has collapsed and is unresponsive.",
                                source: .demo
                            )
                        }
                    }) {
                        HStack {
                            Image(systemName: "bolt.fill")
                            Text("Launch Live Simulation in Emergency Mode")
                        }
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(.red)
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal)
                .padding(.bottom, 16)
            }
            .padding()
            .navigationTitle("Academy Showcase")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        stopAutoPlay()
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func advanceStep() {
        HapticManager.shared.actionRequired()
        if currentStepIndex < demoSteps.count - 1 {
            currentStepIndex += 1
        } else {
            stopAutoPlay()
        }
    }
    
    private func toggleAutoPlay() {
        if isAutoPlaying {
            stopAutoPlay()
        } else {
            isAutoPlaying = true
            timer = Timer.scheduledTimer(withTimeInterval: 8.0, repeats: true) { _ in
                Task { @MainActor in
                    if self.currentStepIndex < self.demoSteps.count - 1 {
                        self.currentStepIndex += 1
                        HapticManager.shared.progressTick()
                    } else {
                        self.stopAutoPlay()
                    }
                }
            }
        }
    }
    
    private func stopAutoPlay() {
        timer?.invalidate()
        timer = nil
        isAutoPlaying = false
    }
}
