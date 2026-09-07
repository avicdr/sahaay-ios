@testable import sahaay
import CoreLocation
import Foundation

final class InMemoryEmergencySessionStore: EmergencySessionPersisting {
    var session: PersistedEmergencySession?
    private(set) var saveCount = 0
    private(set) var clearCount = 0

    func save(_ session: PersistedEmergencySession) {
        self.session = session
        saveCount += 1
    }

    func load() -> PersistedEmergencySession? { session }

    func clear() {
        session = nil
        clearCount += 1
    }
}

final class RecordingVoiceService: EmergencyVoiceProviding {
    private(set) var spokenTexts: [String] = []
    private(set) var stopCount = 0

    func speak(_ text: String, immediate: Bool) { spokenTexts.append(text) }
    func stopSpeaking() { stopCount += 1 }
}

final class RecordingHapticService: EmergencyHapticProviding {
    private(set) var urgentCount = 0
    private(set) var confirmationCount = 0
    private(set) var stepCount = 0

    func actionRequired() {}
    func confirmation() { confirmationCount += 1 }
    func urgentAlert() { urgentCount += 1 }
    func stepCompleted() { stepCount += 1 }
}

final class FixedLocationService: EmergencyLocationProviding {
    var currentLocation: CLLocation?
    var currentAddress = "Location unavailable"
    var authorizationStatus: CLAuthorizationStatus = .denied
    var isLocationReady = false
    var accuracyMeters = 0.0
    var lastLocationUpdate: Date?
    var isLocationFresh = false
    var locationStatusText = "Location permission unavailable"
    var locationDetailText = "No location has been received yet."
    var emergencyLocationDescription = "Location unavailable — describe your location to emergency services."
    private(set) var startCount = 0

    func startUpdating() { startCount += 1 }
}

final class RecordingWatchService: EmergencyWatchSyncProviding {
    var isWatchPaired = false
    var isWatchAppInstalled = false
    var isWatchReachable = false
    private(set) var updates: [(isActive: Bool, step: String?)] = []

    func updateEmergencyStateToWatch(isActive: Bool, currentStep: String?) {
        updates.append((isActive, currentStep))
    }
}

final class RecordingHistoryService: EmergencyHistoryRecording {
    private(set) var incidents: [EmergencyIncident] = []
    func addIncident(_ incident: EmergencyIncident) { incidents.append(incident) }
}

final class FixedProfileService: EmergencyProfileProviding {
    var profile: EmergencyProfile
    init(profile: EmergencyProfile = EmergencyProfile(fullName: "Test User")) { self.profile = profile }
}

final class FixedContactsService: EmergencyContactsProviding {
    var contacts: [TrustedContact]
    init(contacts: [TrustedContact] = []) { self.contacts = contacts }
}

final class FixedAIConfiguration: AIConfigurationProviding {
    var isAIConfigured: Bool
    init(isAIConfigured: Bool = false) { self.isAIConfigured = isAIConfigured }
}

enum TestAIError: Error { case unavailable }

final class ImmediateAIService: AIService {
    let response: EmergencyResponse
    init(response: EmergencyResponse = TestFixtures.response()) { self.response = response }

    func analyzeEmergency(userMessage: String, context: EmergencyContext) async throws -> EmergencyResponse { response }
    func continueEmergency(userMessage: String, context: EmergencyContext, conversation: [ChatMessage]) async throws -> EmergencyResponse { response }
}

final class FailingAIService: AIService {
    func analyzeEmergency(userMessage: String, context: EmergencyContext) async throws -> EmergencyResponse { throw TestAIError.unavailable }
    func continueEmergency(userMessage: String, context: EmergencyContext, conversation: [ChatMessage]) async throws -> EmergencyResponse { throw TestAIError.unavailable }
}

final class ClassifiedFailingAIService: AIService {
    let error: AIEnhancementError

    init(error: AIEnhancementError) { self.error = error }

    func analyzeEmergency(userMessage: String, context: EmergencyContext) async throws -> EmergencyResponse { throw error }
    func continueEmergency(userMessage: String, context: EmergencyContext, conversation: [ChatMessage]) async throws -> EmergencyResponse { throw error }
}

final class CountingAIService: AIService {
    private(set) var analyzeCount = 0
    private(set) var continueCount = 0

    func analyzeEmergency(userMessage: String, context: EmergencyContext) async throws -> EmergencyResponse {
        analyzeCount += 1
        return TestFixtures.response()
    }

    func continueEmergency(userMessage: String, context: EmergencyContext, conversation: [ChatMessage]) async throws -> EmergencyResponse {
        continueCount += 1
        return TestFixtures.response()
    }
}

final class ControlledAIService: AIService {
    private var continuation: CheckedContinuation<EmergencyResponse, Error>?
    private var pendingResponse: EmergencyResponse?

    func analyzeEmergency(userMessage: String, context: EmergencyContext) async throws -> EmergencyResponse {
        if let pendingResponse {
            self.pendingResponse = nil
            return pendingResponse
        }
        return try await withCheckedThrowingContinuation { continuation = $0 }
    }

    func continueEmergency(userMessage: String, context: EmergencyContext, conversation: [ChatMessage]) async throws -> EmergencyResponse {
        try await withCheckedThrowingContinuation { continuation = $0 }
    }

    func complete(with response: EmergencyResponse = TestFixtures.response()) {
        if let continuation {
            continuation.resume(returning: response)
            self.continuation = nil
        } else {
            pendingResponse = response
        }
    }
}

enum TestFixtures {
    static func response(stepCount: Int = 2) -> EmergencyResponse {
        EmergencyResponse(
            severity: .high,
            immediateAction: "Call for help and follow the next step.",
            steps: (1...stepCount).map {
                EmergencyStep(order: $0, title: "Step \($0)", action: "Action \($0)")
            },
            shouldCallEmergencyServices: true,
            shouldNotifyTrustedContacts: true,
            reassurance: "Stay calm."
        )
    }
}

@MainActor
func makeTestManager(
    aiService: AIService = ImmediateAIService(),
    store: InMemoryEmergencySessionStore = InMemoryEmergencySessionStore(),
    contacts: FixedContactsService = FixedContactsService(),
    aiConfiguration: FixedAIConfiguration = FixedAIConfiguration()
) -> (manager: EmergencyManager, store: InMemoryEmergencySessionStore, history: RecordingHistoryService, watch: RecordingWatchService) {
    let history = RecordingHistoryService()
    let watch = RecordingWatchService()
    let manager = EmergencyManager(
        aiService: aiService,
        sessionStore: store,
        voiceManager: RecordingVoiceService(),
        hapticManager: RecordingHapticService(),
        locationManager: FixedLocationService(),
        watchManager: watch,
        historyRecorder: history,
        profileProvider: FixedProfileService(),
        contactsProvider: contacts,
        protocolEngine: OfflineProtocolEngine.shared,
        aiConfiguration: aiConfiguration
    )
    return (manager, store, history, watch)
}
