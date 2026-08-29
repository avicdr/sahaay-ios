//
//  SOSButton.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import SwiftUI

public struct SOSButton: View {
    public let onTrigger: () -> Void
    
    @State private var isHolding: Bool = false
    @State private var progress: CGFloat = 0.0
    @State private var timer: Timer?
    @State private var pulseGlow: Bool = false
    
    private let holdDuration: Double = 1.4 // 1.4 seconds hold to prevent accidental press
    private let interval: Double = 0.05
    
    public init(onTrigger: @escaping () -> Void) {
        self.onTrigger = onTrigger
    }
    
    public var body: some View {
        VStack(spacing: 12) {
            ZStack {
                // Pulsing background ambient aura
                Circle()
                    .fill(Color.red.opacity(pulseGlow ? 0.22 : 0.08))
                    .frame(width: 210, height: 210)
                    .scaleEffect(pulseGlow ? 1.08 : 0.94)
                    .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: pulseGlow)
                
                // Track ring
                Circle()
                    .stroke(Color.red.opacity(0.2), lineWidth: 8)
                    .frame(width: 176, height: 176)
                
                // Active Progress Ring
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        LinearGradient(
                            colors: [Color.red, Color.orange, Color.red],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: 176, height: 176)
                    .animation(.linear(duration: interval), value: progress)
                
                // Central SOS Button Core
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.92, green: 0.15, blue: 0.15),
                                Color(red: 0.75, green: 0.08, blue: 0.08)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 154, height: 154)
                    .shadow(color: Color.red.opacity(isHolding ? 0.6 : 0.35), radius: isHolding ? 20 : 12, x: 0, y: 8)
                    .scaleEffect(isHolding ? 0.94 : 1.0)
                    .overlay(
                        VStack(spacing: 4) {
                            Text("SOS")
                                .font(.system(size: 40, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                                .tracking(2)
                            
                            Image(systemName: "hand.tap.fill")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white.opacity(0.85))
                        }
                    )
            }
            .contentShape(Circle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !isHolding {
                            startHold()
                        }
                    }
                    .onEnded { _ in
                        cancelHold()
                    }
            )
            .accessibilityElement(children: .combine)
            .accessibilityLabel(Text("SOS Emergency Button"))
            .accessibilityHint(Text("Double tap and hold for two seconds to activate emergency mode."))
            .onAppear {
                pulseGlow = true
            }
            
            Text(isHolding ? "HOLD TIGHT..." : "HOLD FOR EMERGENCY")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundColor(isHolding ? .red : .secondary)
                .tracking(1.2)
                .animation(.easeInOut(duration: 0.2), value: isHolding)
        }
    }
    
    private func startHold() {
        isHolding = true
        progress = 0.0
        HapticManager.shared.actionRequired()
        
        let stepIncrement = CGFloat(interval / holdDuration)
        
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            Task { @MainActor in
                self.progress += stepIncrement
                HapticManager.shared.progressTick()
                
                if self.progress >= 1.0 {
                    self.timer?.invalidate()
                    self.timer = nil
                    self.isHolding = false
                    self.progress = 0.0
                    self.onTrigger()
                }
            }
        }
    }
    
    private func cancelHold() {
        guard isHolding else { return }
        timer?.invalidate()
        timer = nil
        isHolding = false
        withAnimation(.easeOut(duration: 0.25)) {
            progress = 0.0
        }
    }
}
