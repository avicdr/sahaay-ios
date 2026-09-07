import CoreLocation

/// Small dependency boundaries used by the emergency domain. Production keeps
/// using the existing singleton services; tests can supply deterministic fakes.
public protocol EmergencyVoiceProviding: AnyObject {
    func speak(_ text: String, immediate: Bool)
    func stopSpeaking()
}

public extension EmergencyVoiceProviding {
    func speak(_ text: String) {
        speak(text, immediate: true)
    }
}

public protocol EmergencyHapticProviding: AnyObject {
    func actionRequired()
    func confirmation()
    func urgentAlert()
    func stepCompleted()
}

public protocol EmergencyLocationProviding: AnyObject {
    var currentLocation: CLLocation? { get }
    var currentAddress: String { get }
    var authorizationStatus: CLAuthorizationStatus { get }
    var isLocationReady: Bool { get }
    var accuracyMeters: Double { get }
    var lastLocationUpdate: Date? { get }
    var isLocationFresh: Bool { get }
    var locationStatusText: String { get }
    var locationDetailText: String { get }
    var emergencyLocationDescription: String { get }
    func startUpdating()
}

public protocol EmergencyWatchSyncProviding: AnyObject {
    var isWatchPaired: Bool { get }
    var isWatchAppInstalled: Bool { get }
    var isWatchReachable: Bool { get }
    func updateEmergencyStateToWatch(isActive: Bool, currentStep: String?)
}

public protocol EmergencyHistoryRecording: AnyObject {
    func addIncident(_ incident: EmergencyIncident)
}

public protocol EmergencyProfileProviding: AnyObject {
    var profile: EmergencyProfile { get }
}

public protocol EmergencyContactsProviding: AnyObject {
    var contacts: [TrustedContact] { get }
}

extension VoiceManager: EmergencyVoiceProviding {}
extension HapticManager: EmergencyHapticProviding {}
extension LocationManager: EmergencyLocationProviding {}
extension WatchSessionManager: EmergencyWatchSyncProviding {}
extension HistoryStore: EmergencyHistoryRecording {}
extension ProfileStore: EmergencyProfileProviding {}
extension ContactsStore: EmergencyContactsProviding {}
