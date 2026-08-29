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
    @Published public var lastReceivedWatchEvent: String?
    
    public var onSOSFromWatch: (() -> Void)?
    public var onSafetyCheckinFromWatch: (() -> Void)?
    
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
        
        let state: [String: Any] = [
            "isEmergencyActive": isActive,
            "currentStepTitle": currentStep ?? "Normal",
            "timestamp": Date().timeIntervalSince1970
        ]
        
        try? WCSession.default.updateApplicationContext(state)
    }
    
    // MARK: - WCSessionDelegate
    public func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        Task { @MainActor in
            self.isWatchPaired = session.isPaired
            self.isWatchAppInstalled = session.isWatchAppInstalled
        }
    }
    
    public func sessionDidBecomeInactive(_ session: WCSession) {}
    public func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
    
    public func session(_ session: WCSession, didReceiveMessage message: [String : Any], replyHandler: @escaping ([String : Any]) -> Void) {
        Task { @MainActor in
            if let action = message["action"] as? String {
                self.lastReceivedWatchEvent = action
                if action == "SOS_TRIGGER" {
                    self.onSOSFromWatch?()
                    replyHandler(["status": "ACK_SOS_STARTED"])
                } else if action == "SAFE_CHECKIN" {
                    self.onSafetyCheckinFromWatch?()
                    replyHandler(["status": "ACK_SAFE"])
                } else {
                    replyHandler(["status": "OK"])
                }
            }
        }
    }
}
