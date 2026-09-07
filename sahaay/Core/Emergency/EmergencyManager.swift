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
import CoreLocation

@MainActor
public final class EmergencyManager: ObservableObject {
    public static let shared = EmergencyManager()
    
    // MARK: - Session State
    @Published public private(set) var sessionState: EmergencySessionState = .idle
    @Published public private(set) var sessionMetadata: EmergencySessionMetadata?
    @Published public private(set) var emergencyType: EmergencyType = .unconscious
    @Published public private(set) var isHelperMode: Bool = false
    @Published public private(set) var isCantSpeakMode: Bool = false
    @Published public var isLowBatteryAlert: Bool = false
    @Published public var isLoadingAI: Bool = false
    @Published public private(set) var activeResponse: EmergencyResponse?
    @Published public private(set) var currentStepIndex: Int = 0
    @Published public private(set) var conversation: [ChatMessage] = []
    @Published public private(set) var timeline: [EmergencyTimelineItem] = []
    @Published public private(set) var triageList: [TriagePerson] = []
    @Published public var startTime: Date = Date()
    @Published public var aiStatusMessage: String = "AI Active"
    @Published public var isAIServiceUnavailable: Bool = false
    @Published public private(set) var locationSnapshot = EmergencyLocationSnapshot()
    @Published public private(set) var communicationState: EmergencyCommunicationState = .unavailable
    @Published public private(set) var guidanceState: EmergencyGuidanceState = .idle
    @Published public private(set) var guidanceSource: GuidanceSource = .local
    @Published public private(set) var aiRequestState: AIRequestState = .idle
    @Published public private(set) var activeProtocol: EmergencyProtocol?
    @Published public private(set) var watchSyncState = EmergencyWatchSyncState()

    /// Preserves the existing UI-facing API while making lifecycle state the
    /// single source of truth for whether emergency mode is presented.
    public var isEmergencyActive: Bool { sessionState.isEmergencyInProgress }
    
    // Services
    private let aiService: AIService
    private let voiceManager: EmergencyVoiceProviding
    private let hapticManager: EmergencyHapticProviding
    private let locationManager: EmergencyLocationProviding
    private let watchManager: EmergencyWatchSyncProviding
    private let sessionStore: EmergencySessionPersisting
    private let historyRecorder: EmergencyHistoryRecording
    private let profileProvider: EmergencyProfileProviding
    private let contactsProvider: EmergencyContactsProviding
    private let protocolEngine: EmergencyProtocolProviding
    private let aiConfiguration: AIConfigurationProviding
    
    public convenience init(aiService: AIService? = nil) {
        self.init(
            aiService: aiService,
            sessionStore: EmergencySessionStore(),
            voiceManager: VoiceManager.shared,
            hapticManager: HapticManager.shared,
            locationManager: LocationManager.shared,
            watchManager: WatchSessionManager.shared,
            historyRecorder: HistoryStore.shared,
            profileProvider: ProfileStore.shared,
            contactsProvider: ContactsStore.shared,
            protocolEngine: OfflineProtocolEngine.shared,
            aiConfiguration: SecretsAIConfiguration()
        )
    }

    init(
        aiService: AIService?,
        sessionStore: EmergencySessionPersisting,
        voiceManager: EmergencyVoiceProviding,
        hapticManager: EmergencyHapticProviding,
        locationManager: EmergencyLocationProviding,
        watchManager: EmergencyWatchSyncProviding,
        historyRecorder: EmergencyHistoryRecording,
        profileProvider: EmergencyProfileProviding,
        contactsProvider: EmergencyContactsProviding,
        protocolEngine: EmergencyProtocolProviding,
        aiConfiguration: AIConfigurationProviding
    ) {
        if let customService = aiService {
            self.aiService = customService
        } else {
            self.aiService = GroqAIService()
        }
        self.sessionStore = sessionStore
        self.voiceManager = voiceManager
        self.hapticManager = hapticManager
        self.locationManager = locationManager
        self.watchManager = watchManager
        self.historyRecorder = historyRecorder
        self.profileProvider = profileProvider
        self.contactsProvider = contactsProvider
        self.protocolEngine = protocolEngine
        self.aiConfiguration = aiConfiguration
        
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
            guard let self else { return }
            Task { @MainActor [manager = self] in
                manager.checkBatteryLevel()
            }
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
        guard let watchManager = watchManager as? WatchSessionManager else { return }
        watchManager.onSOSFromWatch = { [weak self] in
            Task { @MainActor in
                self?.startEmergency(
                    type: .unconscious,
                    helperMode: false,
                    initialDescription: "SOS triggered from Apple Watch",
                    source: .watch
                )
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
        initialDescription: String? = nil,
        source: EmergencyActivationSource = .app
    ) {
        // SOS may arrive through the phone, Siri, or Watch more than once. Do
        // not reset an in-progress session or discard its current step.
        guard !sessionState.isEmergencyInProgress else { return }

        let now = Date()
        sessionState = .arming
        sessionMetadata = EmergencySessionMetadata(startedAt: now, lastUpdatedAt: now, activationSource: source)
        self.emergencyType = type
        self.isHelperMode = helperMode
        self.startTime = now
        self.currentStepIndex = 0
        self.conversation = []
        self.timeline = []
        self.triageList = []
        self.isCantSpeakMode = false
        self.isLowBatteryAlert = false
        self.guidanceState = .fallback
        self.guidanceSource = .local
        self.aiRequestState = aiConfiguration.isAIConfigured ? .idle : .fallback
        self.isAIServiceUnavailable = !aiConfiguration.isAIConfigured
        self.aiStatusMessage = GuidanceSource.local.displayName
        self.activeProtocol = protocolEngine.makeProtocol(for: type, helperMode: helperMode)
        self.activeResponse = activeProtocol?.response
        self.locationSnapshot = makeLocationSnapshot()
        self.communicationState = contactsProvider.contacts.isEmpty ? .missingTrustedContact : .ready
        refreshWatchSyncState()
        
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
        
        let currentStep = activeResponse?.steps.first?.title ?? type.title
        syncEmergencyStateToWatch(currentStep: currentStep)

        let desc = initialDescription ?? (helperMode ? "Assisting someone with \(type.title)" : type.title)
        conversation.append(ChatMessage(role: .user, content: desc))
        if let localResponse = activeResponse {
            conversation.append(ChatMessage(role: .assistant, content: localResponse.immediateAction))
            addTimelineEvent(
                title: "Local Emergency Guidance Ready",
                detail: localResponse.immediateAction,
                icon: "cross.case.fill"
            )
            if let firstStep = localResponse.steps.first {
                speakCurrentStep(firstStep)
            }
        }
        sessionState = .active
        persistActiveEmergency()

        // The local protocol is the immediate baseline. An optional AI request
        // may enhance it later, but never blocks emergency instructions.
        if aiConfiguration.isAIConfigured {
            processSituation(description: desc, recordsUserMessage: false)
        }
    }
    
    // MARK: - Process Situation (AI or Local)
    public func processSituation(description: String, recordsUserMessage: Bool = true) {
        guard sessionState.canAcceptGuidance, let sessionID = sessionMetadata?.id else { return }
        guard aiConfiguration.isAIConfigured else {
            applyLocalProtocol(recordingUserMessage: recordsUserMessage, description: description)
            return
        }
        isLoadingAI = true
        guidanceState = .loading
        aiRequestState = .requesting
        
        let battery = max(10, Int(UIDevice.current.batteryLevel * 100))
        let profile = profileProvider.profile
        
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
        
        if recordsUserMessage {
            conversation.append(ChatMessage(role: .user, content: description))
        }
        persistActiveEmergency()
        
        Task { [weak self] in
            guard let self else { return }
            do {
                let response = try await aiService.analyzeEmergency(userMessage: description, context: context)
                guard self.isCurrentSession(sessionID), self.sessionState.canAcceptGuidance else { return }
                try EmergencyAIResponseValidator.validate(response)
                self.activeResponse = response
                self.isLoadingAI = false
                self.guidanceState = .available
                self.guidanceSource = .ai
                self.aiRequestState = .success
                self.isAIServiceUnavailable = false
                self.aiStatusMessage = GuidanceSource.ai.displayName
                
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
                guard self.isCurrentSession(sessionID), self.sessionState.canAcceptGuidance else { return }
                self.handleAIEnhancementFailure(error)
            }
        }
    }
    
    // MARK: - User Conversation Update
    public func sendUserUpdate(_ message: String) {
        guard sessionState == .active,
              let sessionID = sessionMetadata?.id,
              !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        guard aiConfiguration.isAIConfigured else {
            applyLocalProtocol(recordingUserMessage: true, description: message)
            return
        }
        
        conversation.append(ChatMessage(role: .user, content: message))
        persistActiveEmergency()
        isLoadingAI = true
        guidanceState = .loading
        aiRequestState = .requesting
        hapticManager.actionRequired()
        
        let battery = max(10, Int(UIDevice.current.batteryLevel * 100))
        let profile = profileProvider.profile
        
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
        
        Task { [weak self] in
            guard let self else { return }
            do {
                let response = try await aiService.continueEmergency(userMessage: message, context: context, conversation: self.conversation)
                guard self.isCurrentSession(sessionID), self.sessionState == .active else { return }
                try EmergencyAIResponseValidator.validate(response)
                self.activeResponse = response
                self.currentStepIndex = 0
                self.isLoadingAI = false
                self.guidanceState = .available
                self.guidanceSource = .ai
                self.aiRequestState = .success
                self.isAIServiceUnavailable = false
                self.aiStatusMessage = GuidanceSource.ai.displayName
                
                self.conversation.append(ChatMessage(role: .assistant, content: response.immediateAction))
                self.addTimelineEvent(title: "Plan Updated", detail: response.immediateAction, icon: "arrow.clockwise")
                self.persistActiveEmergency()
                
                if let firstStep = response.steps.first {
                    self.speakCurrentStep(firstStep)
                }
            } catch {
                guard self.isCurrentSession(sessionID), self.sessionState == .active else { return }
                self.handleAIEnhancementFailure(error)
            }
        }
    }

    /// Re-applies the deterministic baseline. This is used immediately when
    /// offline and whenever an optional AI request cannot safely complete.
    private func applyLocalProtocol(recordingUserMessage: Bool, description: String?) {
        guard sessionState.canAcceptGuidance else { return }
        let localProtocol = protocolEngine.makeProtocol(for: emergencyType, helperMode: isHelperMode)
        activeProtocol = localProtocol
        activeResponse = localProtocol.response
        currentStepIndex = min(max(0, currentStepIndex), max(0, localProtocol.steps.count - 1))
        isLoadingAI = false
        guidanceState = .fallback
        guidanceSource = .local
        if aiRequestState == .idle || aiRequestState == .requesting {
            aiRequestState = .fallback
        }
        aiStatusMessage = GuidanceSource.local.displayName

        if recordingUserMessage, let description {
            conversation.append(ChatMessage(role: .user, content: description))
        }
        conversation.append(ChatMessage(role: .assistant, content: localProtocol.initialAction))
        addTimelineEvent(
            title: "Using Local Emergency Guidance",
            detail: localProtocol.escalationGuidance,
            icon: "cross.case.fill"
        )
        persistActiveEmergency()

        if let step = localProtocol.steps.indices.contains(currentStepIndex)
            ? localProtocol.steps[currentStepIndex]
            : localProtocol.steps.first {
            speakCurrentStep(step)
            syncEmergencyStateToWatch(currentStep: step.title)
        }
    }

    private func handleAIEnhancementFailure(_ error: Error) {
        isAIServiceUnavailable = true
        aiRequestState = requestState(for: error)
        applyLocalProtocol(recordingUserMessage: false, description: nil)
    }

    private func requestState(for error: Error) -> AIRequestState {
        if let validationError = error as? AIResponseValidationError {
            return validationError == .unsafe ? .unsafeResponse : .invalidResponse
        }
        guard let enhancementError = error as? AIEnhancementError else { return .failed }
        switch enhancementError {
        case .missingAPIKey:
            return .fallback
        case .timedOut:
            return .timedOut
        case .malformedResponse:
            return .invalidResponse
        case .unsafeResponse:
            return .unsafeResponse
        case .rateLimited:
            return .rateLimited
        case .invalidAPIKey, .networkFailure, .unavailable:
            return .failed
        }
    }
    
    // MARK: - Navigation Between Steps
    public func nextStep() {
        guard sessionState == .active, let steps = activeResponse?.steps, steps.indices.contains(currentStepIndex) else { return }
        hapticManager.stepCompleted()
        
        let completedStep = steps[currentStepIndex]
        addTimelineEvent(title: "Completed: \(completedStep.title)", detail: completedStep.action, icon: "checkmark.circle.fill")
        
        if currentStepIndex < steps.count - 1 {
            currentStepIndex += 1
            let next = steps[currentStepIndex]
            speakCurrentStep(next)
            syncEmergencyStateToWatch(currentStep: next.title)
            persistActiveEmergency()
        } else {
            // All steps completed; reassure user
            voiceManager.speak("You have completed the essential first-aid steps. Continue monitoring and stay in place until help arrives.")
            addTimelineEvent(title: "All First-Aid Steps Completed", detail: "Standing by with patient until responders arrive.", icon: "star.fill")
        }
    }
    
    public func notSureOnStep() {
        guard sessionState == .active, let steps = activeResponse?.steps, steps.indices.contains(currentStepIndex) else { return }
        let step = steps[currentStepIndex]
        hapticManager.actionRequired()
        
        let explanation = step.rationale ?? "Take your time. Do your best to follow the step, and do not panic."
        voiceManager.speak("Here is what matters: \(explanation)")
        addTimelineEvent(title: "Clarified: \(step.title)", detail: explanation, icon: "questionmark.circle")
    }
    
    public func repeatCurrentStep() {
        guard sessionState == .active, let steps = activeResponse?.steps, steps.indices.contains(currentStepIndex) else { return }
        speakCurrentStep(steps[currentStepIndex])
    }

    public func setCantSpeakMode(_ enabled: Bool) {
        guard sessionState.isEmergencyInProgress else { return }
        guard isCantSpeakMode != enabled else { return }
        isCantSpeakMode = enabled
        addTimelineEvent(
            title: enabled ? "Can't Speak Mode Enabled" : "Can't Speak Mode Disabled",
            detail: enabled ? "Communication cards and visual guidance remain available." : "Voice communication is available again.",
            icon: enabled ? "speaker.slash.fill" : "speaker.wave.2.fill"
        )
    }

    public func addTriagePerson(_ person: TriagePerson) {
        guard sessionState == .active else { return }
        triageList.append(person)
        addTimelineEvent(
            title: "Added to Triage: \(person.label)",
            detail: "\(person.condition) (Conscious: \(person.isConscious))",
            icon: "person.badge.plus"
        )
    }
    
    private func speakCurrentStep(_ step: EmergencyStep) {
        let textToSpeak = "Step \(step.order): \(step.audioPrompt ?? step.action)"
        voiceManager.speak(textToSpeak)
    }
    
    // MARK: - Lifecycle Transitions
    public func pauseEmergency() {
        guard sessionState == .active else { return }
        sessionState = .paused
        voiceManager.stopSpeaking()
        addTimelineEvent(title: "Emergency Guidance Paused", detail: "Resume when you are ready to continue the current step.", icon: "pause.circle")
        persistActiveEmergency()
    }

    public func resumeEmergency() {
        guard sessionState == .paused else { return }
        sessionState = .active
        addTimelineEvent(title: "Emergency Guidance Resumed", detail: "Continuing from the current step.", icon: "play.circle")
        if let steps = activeResponse?.steps, steps.indices.contains(currentStepIndex) {
            speakCurrentStep(steps[currentStepIndex])
            syncEmergencyStateToWatch(currentStep: steps[currentStepIndex].title)
        }
        persistActiveEmergency()
    }

    /// Cancelling is intentionally distinct from resolving: it never writes a
    /// completed incident to history and invalidates pending asynchronous work.
    public func cancelEmergency() {
        guard sessionState.isEmergencyInProgress else { return }
        finishSession(as: .cancelled)
    }

    // MARK: - End Emergency
    public func endEmergency(resolved: Bool = true) {
        guard sessionState.isEmergencyInProgress else { return }
        guard resolved else {
            cancelEmergency()
            return
        }
        let duration = Date().timeIntervalSince(startTime)
        let actions = timeline.map { $0.title }
        
        let incident = EmergencyIncident(
            emergencyType: emergencyType,
            durationSeconds: duration,
            actionsTaken: actions,
            locationDescription: locationManager.currentAddress,
            contactsNotified: contactsProvider.contacts.map { $0.name },
            severity: activeResponse?.severity ?? .high,
            resolvedSuccessfully: true
        )
        
        historyRecorder.addIncident(incident)
        finishSession(as: .resolved)
    }
    
    // MARK: - Helper Timeline
    public func addTimelineEvent(title: String, detail: String, icon: String = "circle.fill", isAlert: Bool = false) {
        guard sessionState.isEmergencyInProgress else { return }
        let item = EmergencyTimelineItem(title: title, detail: detail, icon: icon, isAlert: isAlert)
        timeline.append(item)
        persistActiveEmergency()
    }

    private func persistActiveEmergency() {
        guard sessionState.isEmergencyInProgress, let metadata = sessionMetadata else { return }
        let updatedMetadata = EmergencySessionMetadata(
            id: metadata.id,
            startedAt: metadata.startedAt,
            lastUpdatedAt: Date(),
            activationSource: metadata.activationSource
        )
        sessionMetadata = updatedMetadata
        locationSnapshot = makeLocationSnapshot()
        refreshWatchSyncState()
        sessionStore.save(
            PersistedEmergencySession(
                state: sessionState,
                metadata: updatedMetadata,
                emergencyType: emergencyType,
                isHelperMode: isHelperMode,
                isCantSpeakMode: isCantSpeakMode,
                activeResponse: activeResponse,
                currentStepIndex: currentStepIndex,
                conversation: conversation,
                timeline: timeline,
                triageList: triageList,
                startTime: startTime,
                location: locationSnapshot,
                communicationState: communicationState,
                guidanceState: guidanceState,
                guidanceSource: guidanceSource,
                aiRequestState: aiRequestState,
                watchSyncState: watchSyncState
            )
        )
    }

    private func restoreActiveEmergencyIfNeeded() {
        guard let session = sessionStore.load() else { return }
        guard session.state.isEmergencyInProgress else {
            sessionStore.clear()
            return
        }
        sessionState = session.state == .arming ? .active : session.state
        sessionMetadata = session.metadata
        emergencyType = session.emergencyType
        isHelperMode = session.isHelperMode
        isCantSpeakMode = session.isCantSpeakMode
        activeProtocol = protocolEngine.makeProtocol(for: session.emergencyType, helperMode: session.isHelperMode)
        activeResponse = session.activeResponse ?? activeProtocol?.response
        currentStepIndex = min(max(0, session.currentStepIndex), max(0, (activeResponse?.steps.count ?? 1) - 1))
        conversation = session.conversation
        timeline = session.timeline
        triageList = session.triageList
        startTime = session.startTime
        locationSnapshot = session.location
        communicationState = session.communicationState
        guidanceState = session.activeResponse == nil ? .fallback : session.guidanceState
        guidanceSource = session.activeResponse == nil ? .local : session.guidanceSource
        aiRequestState = session.activeResponse == nil ? .fallback : session.aiRequestState
        isLoadingAI = false
        isAIServiceUnavailable = guidanceSource == .local
        aiStatusMessage = guidanceSource == .local
            ? GuidanceSource.local.displayName
            : "Emergency Session Restored"
        locationManager.startUpdating()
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
        syncEmergencyStateToWatch(currentStep: restoredStep)
        persistActiveEmergency()
    }

    private func finishSession(as terminalState: EmergencySessionState) {
        guard terminalState == .resolved || terminalState == .cancelled else { return }
        voiceManager.stopSpeaking()
        sessionState = terminalState
        isLoadingAI = false
        guidanceState = .idle
        guidanceSource = .local
        aiRequestState = .idle
        activeResponse = nil
        activeProtocol = nil
        isCantSpeakMode = false
        sessionStore.clear()
        watchManager.updateEmergencyStateToWatch(isActive: false, currentStep: nil)
        refreshWatchSyncState()
        hapticManager.confirmation()
    }

    private func isCurrentSession(_ id: String) -> Bool {
        sessionMetadata?.id == id
    }

    private func makeLocationSnapshot() -> EmergencyLocationSnapshot {
        let status: EmergencyLocationStatus
        switch locationManager.authorizationStatus {
        case .denied, .restricted:
            status = .permissionDenied
        default:
            if locationManager.currentLocation == nil {
                status = locationManager.authorizationStatus == .notDetermined ? .acquiring : .unavailable
            } else {
                status = locationManager.isLocationFresh ? .current : .stale
            }
        }

        return EmergencyLocationSnapshot(
            status: status,
            address: locationManager.emergencyLocationDescription,
            latitude: locationManager.currentLocation?.coordinate.latitude,
            longitude: locationManager.currentLocation?.coordinate.longitude,
            accuracyMeters: locationManager.accuracyMeters > 0 ? locationManager.accuracyMeters : nil,
            lastUpdatedAt: locationManager.lastLocationUpdate
        )
    }

    private func refreshWatchSyncState() {
        watchSyncState = EmergencyWatchSyncState(
            isPaired: watchManager.isWatchPaired,
            isAppInstalled: watchManager.isWatchAppInstalled,
            isReachable: watchManager.isWatchReachable,
            lastSyncedAt: watchSyncState.lastSyncedAt
        )
    }

    private func syncEmergencyStateToWatch(currentStep: String?) {
        watchManager.updateEmergencyStateToWatch(isActive: true, currentStep: currentStep)
        watchSyncState = EmergencyWatchSyncState(
            isPaired: watchManager.isWatchPaired,
            isAppInstalled: watchManager.isWatchAppInstalled,
            isReachable: watchManager.isWatchReachable,
            lastSyncedAt: Date()
        )
    }
    
}
