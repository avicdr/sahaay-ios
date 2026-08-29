//
//  EmergencyStepCard.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct EmergencyStepCard: View {
    public let step: EmergencyStep
    public let currentStepIndex: Int
    public let totalSteps: Int
    public let onDone: () -> Void
    public let onNotSure: () -> Void
    public let onRepeatVoice: () -> Void
    
    @State private var showRationale: Bool = true
    
    public init(
        step: EmergencyStep,
        currentStepIndex: Int,
        totalSteps: Int,
        onDone: @escaping () -> Void,
        onNotSure: @escaping () -> Void,
        onRepeatVoice: @escaping () -> Void
    ) {
        self.step = step
        self.currentStepIndex = currentStepIndex
        self.totalSteps = totalSteps
        self.onDone = onDone
        self.onNotSure = onNotSure
        self.onRepeatVoice = onRepeatVoice
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Step Header & Audio Replay
            HStack {
                HStack(spacing: 8) {
                    Text("STEP \(step.order)")
                        .font(.system(size: 15, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.red)
                        .clipShape(Capsule())
                    
                    Text("of \(totalSteps)")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(action: {
                    HapticManager.shared.actionRequired()
                    onRepeatVoice()
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.system(size: 15, weight: .semibold))
                        Text("Repeat")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.primary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(Capsule())
                }
                .accessibilityLabel(Text("Repeat audio instruction"))
            }
            
            // Step Title
            Text(step.title)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(.primary)
            
            // Primary Action Text (High contrast, large font)
            Text(step.action)
                .font(.system(size: 28, weight: .heavy, design: .rounded))
                .foregroundColor(.primary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            
            // Warning Box (if any)
            if let warning = step.warning, !warning.isEmpty {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                        .font(.system(size: 18))
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("DO NOT:")
                            .font(.system(size: 13, weight: .black, design: .rounded))
                            .foregroundColor(.orange)
                        Text(warning)
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundColor(.primary)
                    }
                }
                .padding(14)
                .background(Color.orange.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            
            // Why it matters (Rationale)
            if let rationale = step.rationale, !rationale.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("WHY THIS MATTERS")
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .foregroundColor(.secondary)
                        .tracking(1.0)
                    
                    Text(rationale)
                        .font(.system(size: 15, weight: .regular, design: .rounded))
                        .foregroundColor(.secondary)
                }
                .padding(.top, 4)
            }
            
            Spacer(minLength: 16)
            
            // Action Buttons
            VStack(spacing: 12) {
                // Primary Large "DONE" Button
                Button(action: onDone) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 22, weight: .bold))
                        Text("DONE — NEXT STEP")
                            .font(.system(size: 20, weight: .heavy, design: .rounded))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                    .background(Color.green)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: Color.green.opacity(0.4), radius: 10, x: 0, y: 5)
                }
                .buttonStyle(ScaleButtonStyle())
                .accessibilityLabel(Text("Done, go to next step"))
                
                // Secondary "I'M NOT SURE" Button
                Button(action: onNotSure) {
                    HStack {
                        Image(systemName: "questionmark.circle")
                            .font(.system(size: 18, weight: .semibold))
                        Text("I'M NOT SURE / EXPLAIN")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(ScaleButtonStyle())
                .accessibilityLabel(Text("I'm not sure, explain this step"))
            }
        }
        .padding(24)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color(.separator).opacity(0.5), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.08), radius: 15, x: 0, y: 8)
    }
}
