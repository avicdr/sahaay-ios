import Foundation
import WatchConnectivity

@MainActor
final class WatchSessionReceiver: NSObject, ObservableObject, WCSessionDelegate {
    static let shared = WatchSessionReceiver()

    @Published var isEmergencyActive = false
    @Published var currentStepTitle = "Ready"
    @Published var isReachable = false
    @Published var lastSyncTime: Date?
    @Published var lastCommandStatus = "Ready"

    override init() {
        super.init()
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    func requestSOS() { send(command: .sosRequested) }
    func requestSafetyCheckIn() { send(command: .safetyCheckInRequested) }
    func requestNextStep() { send(command: .nextStepRequested) }
    func requestRepeatStep() { send(command: .repeatStepRequested) }

    private func send(command: WatchCommand) {
        guard let payload = WatchPayloadCodec.dictionary(for: WatchCommandEnvelope(command: command)) else { return }
        let session = WCSession.default
        guard session.activationState == .activated else { return }
        lastCommandStatus = "Sending…"
        if session.isReachable {
            session.sendMessage(payload, replyHandler: { [weak self] reply in
                Task { @MainActor in self?.lastCommandStatus = reply["status"] as? String ?? "Acknowledged" }
            }, errorHandler: { [weak self] _ in
                session.transferUserInfo(payload)
                Task { @MainActor in self?.isReachable = false; self?.lastCommandStatus = "Queued for iPhone" }
            }
                                )
        } else {
            session.transferUserInfo(payload)
            lastCommandStatus = "Queued for iPhone"
        }
    }

    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        Task { @MainActor in self.isReachable = session.isReachable }
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        Task { @MainActor in self.isReachable = session.isReachable }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        Task { @MainActor in
            guard let state = WatchPayloadCodec.decode(WatchEmergencyState.self, from: applicationContext),
                  state.version == WatchEmergencyState.currentVersion else { return }
            self.isEmergencyActive = state.isEmergencyActive
            self.currentStepTitle = state.currentStepTitle
            self.lastSyncTime = state.updatedAt
        }
    }
}
