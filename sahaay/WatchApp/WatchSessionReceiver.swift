//
//  WatchSessionReceiver.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation
import WatchConnectivity
import Combine

/// WatchConnectivity session receiver handling state synchronization between Watch and iPhone.
public final class WatchSessionReceiver: NSObject, ObservableObject, WCSessionDelegate {
    public static let shared = WatchSessionReceiver()
    
    @Published public var isEmergencyActive: Bool = false
    @Published public var currentStepTitle: String = "Normal"
    @Published public var isReachable: Bool = false
    @Published public var lastSyncTime: Date = Date()
    
    public override init() {
        super.init()
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
    }
    
    public func triggerSOSFromWatch() {
        guard WCSession.isSupported() && WCSession.default.activationState == .activated else { return }
        
        let message = [
            "action": "SOS_TRIGGER",
            "timestamp": Date().timeIntervalSince1970
        ] as [String : Any]
        
        WCSession.default.sendMessage(message, replyHandler: { reply in
            print("Watch SOS acknowledged: \(reply)")
        }, errorHandler: { error in
            print("Watch SOS send error: \(error.localizedDescription)")
        })
    }
    
    public func sendSafetyCheckInFromWatch() {
        guard WCSession.isSupported() && WCSession.default.activationState == .activated else { return }
        
        let message = [
            "action": "SAFE_CHECKIN",
            "timestamp": Date().timeIntervalSince1970
        ] as [String : Any]
        
        WCSession.default.sendMessage(message, replyHandler: { reply in
            print("Watch Safety Check-In acknowledged: \(reply)")
        }, errorHandler: { error in
            print("Watch Safety Check-in error: \(error.localizedDescription)")
        })
    }
    
    // MARK: - WCSessionDelegate
    public func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        Task { @MainActor in
            self.isReachable = session.isReachable
        }
    }
    
    #if os(iOS)
    public func sessionDidBecomeInactive(_ session: WCSession) {}
    public func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
    #endif
    
    public func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String : Any]) {
        Task { @MainActor in
            if let active = applicationContext["isEmergencyActive"] as? Bool {
                self.isEmergencyActive = active
            }
            if let step = applicationContext["currentStepTitle"] as? String {
                self.currentStepTitle = step
            }
            self.lastSyncTime = Date()
        }
    }
}
