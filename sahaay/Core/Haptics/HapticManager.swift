//
//  HapticManager.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import UIKit
import CoreHaptics

/// Distinct, refined haptic feedback manager for Sahaay.
/// Adheres to Apple Human Interface Guidelines: purposeful, distinct, and never overwhelming.
public final class HapticManager {
    public static let shared = HapticManager()
    
    private var engine: CHHapticEngine?
    private var supportsHaptics: Bool {
        CHHapticEngine.capabilitiesForHardware().supportsHaptics
    }
    
    private init() {
        createEngine()
    }
    
    private func createEngine() {
        guard supportsHaptics else { return }
        do {
            engine = try CHHapticEngine()
            engine?.resetHandler = { [weak self] in
                try? self?.engine?.start()
            }
            try engine?.start()
        } catch {
            print("HapticEngine creation failed: \(error.localizedDescription)")
        }
    }
    
    /// Single crisp vibration: "Action required / button tap"
    public func actionRequired() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()
    }
    
    /// Subtle tick for hold-to-activate progress
    public func progressTick() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred(intensity: 0.5)
    }
    
    /// Two pulses: "Confirmation / Mode Entered"
    public func confirmation() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
    }
    
    /// Long strong pulse: "Urgent emergency alert / countdown threshold"
    public func urgentAlert() {
        guard supportsHaptics, let engine = engine else {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
            return
        }
        
        do {
            let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0)
            let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.8)
            let event = CHHapticEvent(eventType: .hapticContinuous, parameters: [intensity, sharpness], relativeTime: 0, duration: 0.6)
            let pattern = try CHHapticPattern(events: [event], parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
        }
    }
    
    /// Success pattern: "Step completed"
    public func stepCompleted() {
        let generator = UIImpactFeedbackGenerator(style: .rigid)
        generator.prepare()
        generator.impactOccurred()
    }
    
    /// Rhythmic CPR Metronome tick (110 BPM pace)
    public func cprBeat() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.prepare()
        generator.impactOccurred(intensity: 0.9)
    }
}
