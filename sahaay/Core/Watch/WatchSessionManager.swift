//
//  WatchSessionManager.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation
import WatchConnectivity
import Combine

/// WatchConnectivity bridge linking the iPhone Sahaay application with the Apple Watch companion.
public final class WatchSessionManager: NSObject, ObservableObject, WCSessionDelegate {
    public static let shared = WatchSessionManager()
    
    @Published public var isWatchPaired: Bool = false
    @Published public var isWatchAppInstalled: Bool = false
    @Published public var isWatchReachable: Bool = false
    @Published public var lastReceivedWatchEvent: String?
    
    public var onSOSFromWatch: (() -> Void)?
    public var onSafetyCheckinFromWatch: (() -> Void)?
    public var onNextStepFromWatch: (() -> Void)?
    public var onRepeatStepFromWatch: (() -> Void)?
    
    public override init() {
        super.init()
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
    }
    
    public func updateEmergencyStateToWatch(isActive: Bool, currentStep: String?) {
        guard WCSession.isSupported() && WCSession.default.activationState == .activated else { return }
        guard let state = WatchPayloadCodec.dictionary(for: WatchEmergencyState(isEmergencyActive: isActive, currentStepTitle: currentStep)) else { return }
        try? WCSession.default.updateApplicationContext(state)
    }
    
    // MARK: - WCSessionDelegate
    public func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        Task { @MainActor in
            self.isWatchPaired = session.isPaired
            self.isWatchAppInstalled = session.isWatchAppInstalled
            self.isWatchReachable = session.isReachable
        }
    }

    public func sessionReachabilityDidChange(_ session: WCSession) {
        Task { @MainActor in
            self.isWatchReachable = session.isReachable
        }
    }
    
    public func sessionDidBecomeInactive(_ session: WCSession) {}
    public func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
    
    public func session(_ session: WCSession, didReceiveMessage message: [String : Any], replyHandler: @escaping ([String : Any]) -> Void) {
        Task { @MainActor in
            let status = self.handleWatchCommand(WatchPayloadCodec.decode(WatchCommandEnvelope.self, from: message))
            replyHandler(["status": status])
        }
    }

    public func session(_ session: WCSession, didReceiveUserInfo userInfo: [String : Any] = [:]) {
        Task { @MainActor in
            _ = self.handleWatchCommand(WatchPayloadCodec.decode(WatchCommandEnvelope.self, from: userInfo))
        }
    }

    private func handleWatchCommand(_ envelope: WatchCommandEnvelope?) -> String {
        guard let envelope, envelope.version == WatchCommandEnvelope.currentVersion else { return "UNSUPPORTED" }
        lastReceivedWatchEvent = envelope.command.rawValue
        switch envelope.command {
        case .sosRequested:
            onSOSFromWatch?()
            return "ACK_SOS_STARTED"
        case .safetyCheckInRequested:
            onSafetyCheckinFromWatch?()
            return "ACK_SAFE_CHECKIN"
        case .nextStepRequested:
            onNextStepFromWatch?()
            return "ACK_NEXT_STEP"
        case .repeatStepRequested:
            onRepeatStepFromWatch?()
            return "ACK_REPEAT_STEP"
        }
    }
}
