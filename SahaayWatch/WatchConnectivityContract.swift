import Foundation

enum WatchCommand: String, Codable { case sosRequested, safetyCheckInRequested, nextStepRequested, repeatStepRequested }

struct WatchCommandEnvelope: Codable {
    static let currentVersion = 1
    let version: Int
    let id: UUID
    let command: WatchCommand
    let timestamp: Date
    init(command: WatchCommand) { version = Self.currentVersion; id = UUID(); self.command = command; timestamp = Date() }
}

struct WatchEmergencyState: Codable {
    static let currentVersion = 1
    let version: Int
    let isEmergencyActive: Bool
    let currentStepTitle: String
    let updatedAt: Date
}

enum WatchPayloadCodec {
    static func dictionary<T: Encodable>(for value: T) -> [String: Any]? {
        guard let data = try? JSONEncoder().encode(value), let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return object
    }
    static func decode<T: Decodable>(_ type: T.Type, from dictionary: [String: Any]) -> T? {
        guard let data = try? JSONSerialization.data(withJSONObject: dictionary) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}
