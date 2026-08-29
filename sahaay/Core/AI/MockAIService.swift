//
//  MockAIService.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation

/// High-fidelity deterministic local AI service for offline operation,
/// unit testing, and academy demonstrations when Groq API key is not present.
public final class MockAIService: AIService {
    
    public init() {}
    
    public func analyzeEmergency(
        userMessage: String,
        context: EmergencyContext
    ) async throws -> EmergencyResponse {
        // Small realistic async delay (300-600ms) for UI responsiveness feel
        try? await Task.sleep(nanoseconds: 400_000_000)
        
        let lower = userMessage.lowercased() + " " + context.situation.lowercased()
        
        let resolvedType: EmergencyType
        if lower.contains("unconscious") || lower.contains("faint") || lower.contains("collapsed") || lower.contains("passed out") || lower.contains("unresponsive") {
            resolvedType = .unconscious
        } else if lower.contains("chok") || lower.contains("airway") || lower.contains("cough") || lower.contains("swallowed") {
            resolvedType = .choking
        } else if lower.contains("bleed") || lower.contains("blood") || lower.contains("cut") || lower.contains("wound") {
            resolvedType = .severeBleeding
        } else if lower.contains("breath") || lower.contains("asthma") || lower.contains("gasp") || lower.contains("inhaler") {
            resolvedType = .breathingDifficulty
        } else if lower.contains("burn") || lower.contains("scald") || lower.contains("hot water") {
            resolvedType = .burn
        } else if lower.contains("seiz") || lower.contains("convuls") || lower.contains("epilep") || lower.contains("fit") {
            resolvedType = .seizure
        } else if lower.contains("allerg") || lower.contains("peanuts") || lower.contains("bee") || lower.contains("epipen") || lower.contains("anaphyla") {
            resolvedType = .allergicReaction
        } else if lower.contains("heat") || lower.contains("sun") || lower.contains("dehydrat") {
            resolvedType = .heatStroke
        } else if lower.contains("fire") || lower.contains("smoke") || lower.contains("flame") {
            resolvedType = .fire
        } else if lower.contains("accident") || lower.contains("crash") || lower.contains("car") || lower.contains("bike") {
            resolvedType = .accident
        } else if lower.contains("fracture") || lower.contains("broken") || lower.contains("bone") || lower.contains("sprain") {
            resolvedType = .injured
        } else if lower.contains("unsafe") || lower.contains("follow") || lower.contains("stalk") || lower.contains("threat") || lower.contains("danger") {
            resolvedType = .unsafeSituation
        } else {
            resolvedType = EmergencyType(rawValue: context.emergencyType) ?? .other
        }
        
        return OfflineProtocols.protocolFor(emergencyType: resolvedType, helperMode: !context.userIsVictim)
    }
    
    public func continueEmergency(
        userMessage: String,
        context: EmergencyContext,
        conversation: [ChatMessage]
    ) async throws -> EmergencyResponse {
        try? await Task.sleep(nanoseconds: 350_000_000)
        
        let lower = userMessage.lowercased()
        
        if lower.contains("they started breathing") || lower.contains("breathing now") || lower.contains("yes breathing") {
            return EmergencyResponse(
                severity: .high,
                immediateAction: "Place the person in the Recovery Position to keep their airway clear.",
                steps: [
                    EmergencyStep(
                        order: 1,
                        title: "Roll into Recovery Position",
                        action: "Gently roll the person onto their side. Bend their top knee at a right angle to prevent them rolling onto their stomach.",
                        rationale: "Ensures that if they vomit or have saliva, it drains safely away without blocking breathing.",
                        audioPrompt: "Roll them onto their side with top leg bent."
                    ),
                    EmergencyStep(
                        order: 2,
                        title: "Tilt Head Back",
                        action: "Tilt head back slightly with chin lifted and mouth facing downward.",
                        rationale: "Keeps the tongue forward and airway wide open.",
                        audioPrompt: "Tilt their head back gently."
                    ),
                    EmergencyStep(
                        order: 3,
                        title: "Continuously Monitor Breathing",
                        action: "Keep your hand on their back to feel continuous chest motion until emergency services arrive.",
                        rationale: "Breathing can stop again abruptly.",
                        audioPrompt: "Keep monitoring their breathing continuously."
                    )
                ],
                questions: [],
                shouldCallEmergencyServices: true,
                shouldNotifyTrustedContacts: true,
                reassurance: "Great work! Getting them breathing and on their side is vital. Help is on the way."
            )
        } else if lower.contains("bleeding isn't stopping") || lower.contains("won't stop") || lower.contains("soaked") {
            return EmergencyResponse(
                severity: .critical,
                immediateAction: "Add additional layers of cloth and apply maximum bodyweight pressure directly on the wound.",
                steps: [
                    EmergencyStep(
                        order: 1,
                        title: "Add More Dressings (Do Not Remove Old Ones)",
                        action: "Place more pads or towels directly over the soaked bandage. Do not lift off the bottom layers.",
                        rationale: "Lifting the initial dressing rips off freshly formed blood clots.",
                        audioPrompt: "Add more towels on top. Do not remove the soaked cloth."
                    ),
                    EmergencyStep(
                        order: 2,
                        title: "Apply Heavy Direct Pressure",
                        action: "Lean over and use your upper body weight to press hard with both hands directly onto the wound site.",
                        rationale: "Mechanical compression occludes arterial inflow.",
                        audioPrompt: "Use your full upper body weight to press down hard."
                    ),
                    EmergencyStep(
                        order: 3,
                        title: "Prepare Tourniquet if on Arm or Leg",
                        action: "If life-threatening bleeding on a limb continues, apply a tourniquet 2 to 3 inches above the wound.",
                        rationale: "Stops arterial bleeding when direct pressure fails.",
                        audioPrompt: "If bleeding is on a limb, apply a tourniquet above the wound."
                    )
                ],
                questions: [],
                shouldCallEmergencyServices: true,
                shouldNotifyTrustedContacts: true,
                reassurance: "Maintain uninterrupted pressure with all your strength. Responders have been notified."
            )
        } else if lower.contains("i can't do that") || lower.contains("i don't understand") || lower.contains("repeat") {
            var base = try await analyzeEmergency(userMessage: userMessage, context: context)
            let simplified = base.steps.map { step in
                EmergencyStep(
                    order: step.order,
                    title: step.title,
                    action: "Simple: " + step.action,
                    rationale: step.rationale,
                    audioPrompt: step.audioPrompt
                )
            }
            return EmergencyResponse(
                severity: base.severity,
                immediateAction: "Let's keep it simple: " + base.immediateAction,
                steps: simplified,
                questions: base.questions,
                shouldCallEmergencyServices: base.shouldCallEmergencyServices,
                shouldNotifyTrustedContacts: base.shouldNotifyTrustedContacts,
                reassurance: "Take it easy. Take one breath. We will do this together step by step."
            )
        }
        
        return try await analyzeEmergency(userMessage: userMessage, context: context)
    }
}
