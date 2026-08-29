//
//  EmergencyManager.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation
import SwiftUI
import Combine
import UIKit

@MainActor
public final class EmergencyManager: ObservableObject {
    public static let shared = EmergencyManager()
    
    // MARK: - State Properties
    @Published public var isEmergencyActive: Bool = false
    @Published public var emergencyType: EmergencyType = .unconscious
    @Published public var isHelperMode: Bool = false
    @Published public var isCantSpeakMode: Bool = false
    @Published public var isLowBatteryAlert: Bool = false
    @Published public var isLoadingAI: Bool = false
    @Published public var activeResponse: EmergencyResponse?
    @Published public var currentStepIndex: Int = 0
    @Published public var conversation: [ChatMessage] = []
    @Published public var timeline: [EmergencyTimelineItem] = []
    @Published public var triageList: [TriagePerson] = []
    @Published public var startTime: Date = Date()
    @Published public var aiStatusMessage: String = "AI Active"
    @Published public var isAIServiceUnavailable: Bool = false
    
    // Services
    private let aiService: AIService
    private let voiceManager = VoiceManager.shared
    private let hapticManager = HapticManager.shared
    private let locationManager = LocationManager.shared
    private let watchManager = WatchSessionManager.shared
    private let sessionStore = EmergencySessionStore()
    
    public init(aiService: AIService? = nil) {
        if let customService = aiService {
            self.aiService = customService
        } else {
            self.aiService = GroqAIService()
        }
        
        setupBatteryMonitoring()
        setupWatchTriggers()
        restoreActiveEmergencyIfNeeded()
    }
    
    private func setupBatteryMonitoring() {
        UIDevice.current.isBatteryMonitoringEnabled = true
        NotificationCenter.default.addObserver(
            forName: UIDevice.batteryLevelDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.checkBatteryLevel()
        }
    }
    
    private func checkBatteryLevel() {
        let level = Int(UIDevice.current.batteryLevel * 100)
        if level > 0 && level <= 20 && isEmergencyActive {
            isLowBatteryAlert = true
            addTimelineEvent(title: "Low Battery Mode Engaged", detail: "Battery is at \(level)%. Preserving power for emergency comms.", icon: "battery.25", isAlert: true)
        }
    }
    
    private func setupWatchTriggers() {
        watchManager.onSOSFromWatch = { [weak self] in
            Task { @MainActor in
                self?.startEmergency(type: .unconscious, helperMode: false, initialDescription: "SOS triggered from Apple Watch")
            }
        }
        watchManager.onSafetyCheckinFromWatch = { [weak self] in
            Task { @MainActor in
                self?.addTimelineEvent(
                    title: "Watch Safety Check-In Requested",
                    detail: "Open Sahaay on iPhone to review and send the update through Messages.",
                    icon: "applewatch"
                )
            }
        }
        watchManager.onNextStepFromWatch = { [weak self] in
            Task { @MainActor in self?.nextStep() }
        }
        watchManager.onRepeatStepFromWatch = { [weak self] in
            Task { @MainActor in self?.repeatCurrentStep() }
        }
    }
    
    // MARK: - Start Emergency
    public func startEmergency(
        type: EmergencyType,
        helperMode: Bool = false,
        initialDescription: String? = nil
    ) {
        self.isEmergencyActive = true
        self.emergencyType = type
        self.isHelperMode = helperMode
        self.startTime = Date()
        self.currentStepIndex = 0
        self.conversation = []
        self.timeline = []
        self.isCantSpeakMode = false
        self.isAIServiceUnavailable = !Secrets.isGroqConfigured
        self.aiStatusMessage = Secrets.isGroqConfigured ? "Groq Llama-3.3 Active" : "Offline Protocols Active"
        
        if helperMode {
            self.triageList = [
                TriagePerson(label: "Person 1", condition: type.shortTitle, isConscious: type != .unconscious, isBreathing: true)
            ]
        }
        
        hapticManager.urgentAlert()
        locationManager.startUpdating()
        
        // Log timeline start
        addTimelineEvent(
            title: "Emergency Mode Activated",
            detail: helperMode ? "Helper triage initiated for \(type.title)" : "SOS initiated: \(type.title)",
            icon: "exclamationmark.octagon.fill",
            isAlert: true
        )
        addTimelineEvent(
            title: "Location Status",
            detail: locationManager.locationStatusText + ". " + locationManager.locationDetailText,
            icon: locationManager.isLocationFresh ? "location.fill" : "location.slash",
            isAlert: !locationManager.isLocationFresh
        )
        
        watchManager.updateEmergencyStateToWatch(isActive: true, currentStep: type.title)
        
        let desc = initialDescription ?? (helperMode ? "Assisting someone with \(type.title)" : type.title)
        persistActiveEmergency()
        processSituation(description: desc)
    }
    
    // MARK: - Process Situation (AI or Local)
    public func processSituation(description: String) {
        isLoadingAI = true
        
        let battery = max(10, Int(UIDevice.current.batteryLevel * 100))
        let profile = ProfileStore.shared.profile
        
        let context = EmergencyContext(
            situation: description,
            emergencyType: emergencyType.rawValue,
            userIsVictim: !isHelperMode,
            userCanSpeak: !isCantSpeakMode,
            locationAvailable: locationManager.isLocationReady,
            batteryLevel: battery > 0 ? battery : 85,
            relevantAllergies: profile.allergies.isEmpty ? nil : profile.allergies,
            relevantMedicalNotes: profile.medications.isEmpty ? nil : profile.medications,
            victimCount: isHelperMode ? max(1, triageList.count) : 1,
            language: profile.preferredLanguage
        )
        
        // Add user message to conversation
        conversation.append(ChatMessage(role: .user, content: description))
        persistActiveEmergency()
        
        Task {
            do {
                let response = try await aiService.analyzeEmergency(userMessage: description, context: context)
                self.activeResponse = response
                self.isLoadingAI = false
                
                // Add assistant response to conversation
                self.conversation.append(ChatMessage(role: .assistant, content: response.immediateAction))
                
                self.addTimelineEvent(
                    title: "Action Plan Formulated",
                    detail: response.immediateAction,
                    icon: "brain.head.profile"
                )
                self.persistActiveEmergency()
                
                // Audio announce the first step
                if let firstStep = response.steps.first {
                    self.speakCurrentStep(firstStep)
                }
            } catch {
                print("EmergencyManager AI Error: \(error.localizedDescription)")
                let fallback = OfflineProtocols.protocolFor(emergencyType: self.emergencyType, helperMode: self.isHelperMode)
                self.activeResponse = fallback
                self.isLoadingAI = false
                self.isAIServiceUnavailable = true
                self.aiStatusMessage = "Using Offline Protocols"
                self.persistActiveEmergency()
                
                if let firstStep = fallback.steps.first {
                    self.speakCurrentStep(firstStep)
                }
            }
        }
    }
    
    // MARK: - User Conversation Update
    public func sendUserUpdate(_ message: String) {
        guard !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        conversation.append(ChatMessage(role: .user, content: message))
        persistActiveEmergency()
        isLoadingAI = true
        hapticManager.actionRequired()
        
        let battery = max(10, Int(UIDevice.current.batteryLevel * 100))
        let profile = ProfileStore.shared.profile
        
        let context = EmergencyContext(
            situation: message,
            emergencyType: emergencyType.rawValue,
            userIsVictim: !isHelperMode,
            userCanSpeak: !isCantSpeakMode,
            locationAvailable: locationManager.isLocationReady,
            batteryLevel: battery > 0 ? battery : 85,
            relevantAllergies: profile.allergies,
            relevantMedicalNotes: profile.medications,
            victimCount: isHelperMode ? max(1, triageList.count) : 1,
            language: profile.preferredLanguage
        )
        
        Task {
            do {
                let response = try await aiService.continueEmergency(userMessage: message, context: context, conversation: self.conversation)
                self.activeResponse = response
                self.currentStepIndex = 0
                self.isLoadingAI = false
                
                self.conversation.append(ChatMessage(role: .assistant, content: response.immediateAction))
                self.addTimelineEvent(title: "Plan Updated", detail: response.immediateAction, icon: "arrow.clockwise")
                self.persistActiveEmergency()
                
                if let firstStep = response.steps.first {
                    self.speakCurrentStep(firstStep)
                }
            } catch {
                self.isLoadingAI = false
                self.conversation.append(ChatMessage(role: .assistant, content: "Continuing with current emergency steps."))
                self.persistActiveEmergency()
            }
        }
    }
    
    // MARK: - Navigation Between Steps
    public func nextStep() {
        guard let steps = activeResponse?.steps, !steps.isEmpty else { return }
        hapticManager.stepCompleted()
        
        let completedStep = steps[currentStepIndex]
        addTimelineEvent(title: "Completed: \(completedStep.title)", detail: completedStep.action, icon: "checkmark.circle.fill")
        
        if currentStepIndex < steps.count - 1 {
            currentStepIndex += 1
            let next = steps[currentStepIndex]
            speakCurrentStep(next)
            watchManager.updateEmergencyStateToWatch(isActive: true, currentStep: next.title)
            persistActiveEmergency()
        } else {
            // All steps completed; reassure user
            voiceManager.speak("You have completed the essential first-aid steps. Continue monitoring and stay in place until help arrives.")
            addTimelineEvent(title: "All First-Aid Steps Completed", detail: "Standing by with patient until responders arrive.", icon: "star.fill")
        }
    }
    
    public func notSureOnStep() {
        guard let steps = activeResponse?.steps, currentStepIndex < steps.count else { return }
        let step = steps[currentStepIndex]
        hapticManager.actionRequired()
        
        let explanation = step.rationale ?? "Take your time. Do your best to follow the step, and do not panic."
        voiceManager.speak("Here is what matters: \(explanation)")
        addTimelineEvent(title: "Clarified: \(step.title)", detail: explanation, icon: "questionmark.circle")
    }
    
    public func repeatCurrentStep() {
        guard let steps = activeResponse?.steps, currentStepIndex < steps.count else { return }
        speakCurrentStep(steps[currentStepIndex])
    }
    
    private func speakCurrentStep(_ step: EmergencyStep) {
        let textToSpeak = "Step \(step.order): \(step.audioPrompt ?? step.action)"
        voiceManager.speak(textToSpeak)
    }
    
    // MARK: - End Emergency
    public func endEmergency(resolved: Bool = true) {
        let duration = Date().timeIntervalSince(startTime)
        let actions = timeline.map { $0.title }
        
        let incident = EmergencyIncident(
            emergencyType: emergencyType,
            durationSeconds: duration,
            actionsTaken: actions,
            locationDescription: locationManager.currentAddress,
            contactsNotified: ContactsStore.shared.contacts.map { $0.name },
            severity: activeResponse?.severity ?? .high,
            resolvedSuccessfully: resolved
        )
        
        HistoryStore.shared.addIncident(incident)
        
        voiceManager.stopSpeaking()
        isEmergencyActive = false
        activeResponse = nil
        isCantSpeakMode = false
        sessionStore.clear()
        watchManager.updateEmergencyStateToWatch(isActive: false, currentStep: nil)
        hapticManager.confirmation()
    }
    
    // MARK: - Helper Timeline
    public func addTimelineEvent(title: String, detail: String, icon: String = "circle.fill", isAlert: Bool = false) {
        let item = EmergencyTimelineItem(title: title, detail: detail, icon: icon, isAlert: isAlert)
        timeline.append(item)
        persistActiveEmergency()
    }

    private func persistActiveEmergency() {
        guard isEmergencyActive else { return }
        sessionStore.save(
            PersistedEmergencySession(
                emergencyType: emergencyType,
                isHelperMode: isHelperMode,
                isCantSpeakMode: isCantSpeakMode,
                activeResponse: activeResponse,
                currentStepIndex: currentStepIndex,
                conversation: conversation,
                timeline: timeline,
                triageList: triageList,
                startTime: startTime
            )
        )
    }

    private func restoreActiveEmergencyIfNeeded() {
        guard let session = sessionStore.load() else { return }
        isEmergencyActive = true
        emergencyType = session.emergencyType
        isHelperMode = session.isHelperMode
        isCantSpeakMode = session.isCantSpeakMode
        activeResponse = session.activeResponse
        currentStepIndex = session.currentStepIndex
        conversation = session.conversation
        timeline = session.timeline
        triageList = session.triageList
        startTime = session.startTime
        aiStatusMessage = "Emergency Session Restored"
        addTimelineEvent(
            title: "Emergency Session Restored",
            detail: "Sahaay restored your local emergency guidance. Confirm the current situation and contact emergency services if needed.",
            icon: "arrow.counterclockwise",
            isAlert: true
        )
        let restoredStep: String?
        if let response = activeResponse, response.steps.indices.contains(currentStepIndex) {
            restoredStep = response.steps[currentStepIndex].title
        } else {
            restoredStep = emergencyType.title
        }
        watchManager.updateEmergencyStateToWatch(isActive: true, currentStep: restoredStep)
    }
    
}
