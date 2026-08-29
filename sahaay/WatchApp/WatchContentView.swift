//
//  WatchContentView.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct WatchContentView: View {
    @ObservedObject var receiver = WatchSessionReceiver.shared
    
    @State private var isHoldingSOS: Bool = false
    @State private var progress: CGFloat = 0.0
    @State private var timer: Timer?
    @State private var isCPRMetronomeActive: Bool = false
    @State private var cprTimer: Timer?
    
    public init() {}
    
    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                if receiver.isEmergencyActive {
                    // Active Emergency Mode on Watch
                    VStack(spacing: 8) {
                        HStack {
                            Circle().fill(Color.red).frame(width: 8, height: 8)
                            Text("EMERGENCY")
                                .font(.system(size: 11, weight: .black, design: .rounded))
                                .foregroundColor(.red)
                        }
                        
                        Text(receiver.currentStepTitle)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .multilineTextAlignment(.center)
                            .lineLimit(3)
                        
                        // CPR Pacing Button
                        Button(action: {
                            toggleCPRMetronome()
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: isCPRMetronomeActive ? "stop.fill" : "heart.fill")
                                Text(isCPRMetronomeActive ? "Stop Pace" : "CPR 110 BPM")
                            }
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.vertical, 8)
                            .frame(maxWidth: .infinity)
                            .background(isCPRMetronomeActive ? Color.orange : Color.red)
                            .clipShape(Capsule())
                        }
                    }
                    .padding(8)
                    .background(Color.red.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    // Normal Calm Wrist Interface
                    VStack(spacing: 10) {
                        // Watch SOS Hold Button
                        ZStack {
                            Circle()
                                .stroke(Color.red.opacity(0.3), lineWidth: 4)
                                .frame(width: 88, height: 88)
                            
                            Circle()
                                .trim(from: 0, to: progress)
                                .stroke(Color.red, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                                .frame(width: 88, height: 88)
                            
                            Circle()
                                .fill(Color.red)
                                .frame(width: 74, height: 74)
                                .overlay(
                                    Text("SOS")
                                        .font(.system(size: 22, weight: .black, design: .rounded))
                                        .foregroundColor(.white)
                                )
                        }
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { _ in
                                    if !isHoldingSOS { startHold() }
                                }
                                .onEnded { _ in
                                    cancelHold()
                                }
                        )
                        
                        Text(isHoldingSOS ? "HOLD..." : "HOLD FOR SOS")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(.secondary)
                        
                        // Wrist Quick "I'm Safe" Check-In
                        Button(action: {
                            receiver.sendSafetyCheckInFromWatch()
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.shield.fill")
                                Text("I'm Safe")
                            }
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .frame(maxWidth: .infinity)
                        }
                        .tint(.green)
                    }
                }
            }
            .padding(.horizontal, 4)
        }
    }
    
    private func startHold() {
        isHoldingSOS = true
        progress = 0.0
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            Task { @MainActor in
                self.progress += 0.05 / 1.2
                if self.progress >= 1.0 {
                    self.timer?.invalidate()
                    self.timer = nil
                    self.isHoldingSOS = false
                    self.progress = 0.0
                    self.receiver.triggerSOSFromWatch()
                }
            }
        }
    }
    
    private func cancelHold() {
        guard isHoldingSOS else { return }
        timer?.invalidate()
        timer = nil
        isHoldingSOS = false
        withAnimation { progress = 0.0 }
    }
    
    private func toggleCPRMetronome() {
        if isCPRMetronomeActive {
            cprTimer?.invalidate()
            cprTimer = nil
            isCPRMetronomeActive = false
        } else {
            isCPRMetronomeActive = true
            // 110 beats per minute = 60 / 110 = 0.545 seconds
            cprTimer = Timer.scheduledTimer(withTimeInterval: 0.545, repeats: true) { _ in
                // Haptic feedback tick
                HapticManager.shared.cprBeat()
            }
        }
    }
}
