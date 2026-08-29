import Foundation

struct PersistedEmergencySession: Codable {
    let emergencyType: EmergencyType
    let isHelperMode: Bool
    let isCantSpeakMode: Bool
    let activeResponse: EmergencyResponse?
    let currentStepIndex: Int
    let conversation: [ChatMessage]
    let timeline: [EmergencyTimelineItem]
    let triageList: [TriagePerson]
    let startTime: Date
}

/// Stores only the active local emergency session. The file is protected by iOS
/// Data Protection and is deleted as soon as the user ends the emergency.
struct EmergencySessionStore {
    private let filename = "active-emergency-session.json"

    private var fileURL: URL? {
        guard let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return nil
        }
        return directory.appendingPathComponent(filename)
    }

    func save(_ session: PersistedEmergencySession) {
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

    func load() -> PersistedEmergencySession? {
        guard let fileURL,
              let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? JSONDecoder().decode(PersistedEmergencySession.self, from: data)
    }

    func clear() {
        guard let fileURL else { return }
        try? FileManager.default.removeItem(at: fileURL)
    }
}
