import Foundation

/// Versioned wire format shared conceptually by the iPhone and Watch targets.
/// Keeping the payload Codable makes incompatible future changes explicit.
enum WatchCommand: String, Codable {
    case sosRequested
    case safetyCheckInRequested
    case nextStepRequested
    case repeatStepRequested
}

struct WatchCommandEnvelope: Codable {
    static let currentVersion = 1
    let version: Int
    let id: UUID
    let command: WatchCommand
    let timestamp: Date

    init(command: WatchCommand) {
        self.version = Self.currentVersion
        self.id = UUID()
        self.command = command
        self.timestamp = Date()
    }
}

struct WatchEmergencyState: Codable {
    static let currentVersion = 1
    let version: Int
    let isEmergencyActive: Bool
    let currentStepTitle: String
    let updatedAt: Date

    init(isEmergencyActive: Bool, currentStepTitle: String?) {
        self.version = Self.currentVersion
        self.isEmergencyActive = isEmergencyActive
        self.currentStepTitle = currentStepTitle ?? "Ready"
        self.updatedAt = Date()
    }
}

enum WatchPayloadCodec {
    static func dictionary<T: Encodable>(for value: T) -> [String: Any]? {
        guard let data = try? JSONEncoder().encode(value),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return object
    }

    static func decode<T: Decodable>(_ type: T.Type, from dictionary: [String: Any]) -> T? {
        guard let data = try? JSONSerialization.data(withJSONObject: dictionary) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}
