import Foundation

public struct PersistedEmergencySession: Codable {
    public let schemaVersion: Int
    public let state: EmergencySessionState
    public let metadata: EmergencySessionMetadata
    public let emergencyType: EmergencyType
    public let isHelperMode: Bool
    public let isCantSpeakMode: Bool
    public let activeResponse: EmergencyResponse?
    public let currentStepIndex: Int
    public let conversation: [ChatMessage]
    public let timeline: [EmergencyTimelineItem]
    public let triageList: [TriagePerson]
    public let startTime: Date
    public let location: EmergencyLocationSnapshot
    public let communicationState: EmergencyCommunicationState
    public let guidanceState: EmergencyGuidanceState
    public let guidanceSource: GuidanceSource
    public let aiRequestState: AIRequestState
    public let watchSyncState: EmergencyWatchSyncState

    public init(
        state: EmergencySessionState,
        metadata: EmergencySessionMetadata,
        emergencyType: EmergencyType,
        isHelperMode: Bool,
        isCantSpeakMode: Bool,
        activeResponse: EmergencyResponse?,
        currentStepIndex: Int,
        conversation: [ChatMessage],
        timeline: [EmergencyTimelineItem],
        triageList: [TriagePerson],
        startTime: Date,
        location: EmergencyLocationSnapshot,
        communicationState: EmergencyCommunicationState,
        guidanceState: EmergencyGuidanceState,
        guidanceSource: GuidanceSource = .local,
        aiRequestState: AIRequestState = .idle,
        watchSyncState: EmergencyWatchSyncState
    ) {
        self.schemaVersion = 4
        self.state = state
        self.metadata = metadata
        self.emergencyType = emergencyType
        self.isHelperMode = isHelperMode
        self.isCantSpeakMode = isCantSpeakMode
        self.activeResponse = activeResponse
        self.currentStepIndex = currentStepIndex
        self.conversation = conversation
        self.timeline = timeline
        self.triageList = triageList
        self.startTime = startTime
        self.location = location
        self.communicationState = communicationState
        self.guidanceState = guidanceState
        self.guidanceSource = guidanceSource
        self.aiRequestState = aiRequestState
        self.watchSyncState = watchSyncState
    }

    private enum CodingKeys: String, CodingKey {
        case schemaVersion, state, metadata, emergencyType, isHelperMode, isCantSpeakMode
        case activeResponse, currentStepIndex, conversation, timeline, triageList, startTime
        case location, communicationState, guidanceState, guidanceSource, aiRequestState, watchSyncState
    }

    /// Version 1 sessions lacked lifecycle state. Treat them as active so an
    /// interrupted emergency remains recoverable after an app upgrade.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        emergencyType = try container.decode(EmergencyType.self, forKey: .emergencyType)
        isHelperMode = try container.decode(Bool.self, forKey: .isHelperMode)
        isCantSpeakMode = try container.decode(Bool.self, forKey: .isCantSpeakMode)
        activeResponse = try container.decodeIfPresent(EmergencyResponse.self, forKey: .activeResponse)
        currentStepIndex = try container.decodeIfPresent(Int.self, forKey: .currentStepIndex) ?? 0
        conversation = try container.decodeIfPresent([ChatMessage].self, forKey: .conversation) ?? []
        timeline = try container.decodeIfPresent([EmergencyTimelineItem].self, forKey: .timeline) ?? []
        triageList = try container.decodeIfPresent([TriagePerson].self, forKey: .triageList) ?? []
        startTime = try container.decodeIfPresent(Date.self, forKey: .startTime) ?? Date()
        schemaVersion = try container.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? 1
        state = try container.decodeIfPresent(EmergencySessionState.self, forKey: .state) ?? .active
        metadata = try container.decodeIfPresent(EmergencySessionMetadata.self, forKey: .metadata)
            ?? EmergencySessionMetadata(startedAt: startTime, lastUpdatedAt: startTime)
        location = try container.decodeIfPresent(EmergencyLocationSnapshot.self, forKey: .location)
            ?? EmergencyLocationSnapshot()
        communicationState = try container.decodeIfPresent(EmergencyCommunicationState.self, forKey: .communicationState)
            ?? .unavailable
        guidanceState = try container.decodeIfPresent(EmergencyGuidanceState.self, forKey: .guidanceState)
            ?? (activeResponse == nil ? .loading : .available)
        guidanceSource = try container.decodeIfPresent(GuidanceSource.self, forKey: .guidanceSource)
            ?? .local
        aiRequestState = try container.decodeIfPresent(AIRequestState.self, forKey: .aiRequestState)
            ?? (guidanceSource == .local ? .fallback : .idle)
        watchSyncState = try container.decodeIfPresent(EmergencyWatchSyncState.self, forKey: .watchSyncState)
            ?? EmergencyWatchSyncState()
    }
}

/// Stores only the active local emergency session. The file is protected by iOS
/// Data Protection and is deleted as soon as the user ends the emergency.
public protocol EmergencySessionPersisting: AnyObject {
    func save(_ session: PersistedEmergencySession)
    func load() -> PersistedEmergencySession?
    func clear()
}

public final class EmergencySessionStore: EmergencySessionPersisting {
    private let filename = "active-emergency-session.json"

    private var fileURL: URL? {
        guard let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return nil
        }
        return directory.appendingPathComponent(filename)
    }

    public init() {}

    public func save(_ session: PersistedEmergencySession) {
        guard let fileURL, let data = try? JSONEncoder().encode(session) else { return }
        let directory = fileURL.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        do {
            try data.write(to: fileURL, options: .atomic)
            try FileManager.default.setAttributes([.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication], ofItemAtPath: fileURL.path)
        } catch {
            print("Emergency session persistence failed: \(error.localizedDescription)")
        }
    }

    public func load() -> PersistedEmergencySession? {
        guard let fileURL,
              let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? JSONDecoder().decode(PersistedEmergencySession.self, from: data)
    }

    public func clear() {
        guard let fileURL else { return }
        try? FileManager.default.removeItem(at: fileURL)
    }
}
