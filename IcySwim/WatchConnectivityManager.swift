//
//  WatchConnectivityManager.swift
//  IcySwim
//
//  Updated to use iCloud KV Store instead of CloudKit
//

import Foundation
import WatchConnectivity
import Combine

class WatchConnectivityManager: NSObject, ObservableObject {
    static let shared = WatchConnectivityManager()
    
    private var pendingSessions: [ColdSession]?
    
    private override init() {
        super.init()
        
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
            print("📡 WatchConnectivity activating...")
        }
    }
    
    // MARK: - Send Sessions (Watch -> iPhone)
    
    func syncSessions(_ sessions: [ColdSession]) {
        print("📤 syncSessions called with \(sessions.count) sessions")
        
        guard WCSession.default.activationState == .activated else {
            print("⚠️ WCSession not activated yet")
            pendingSessions = sessions
            return
        }
        
        performSync(sessions)
    }
    
    private func performSync(_ sessions: [ColdSession]) {
        #if os(watchOS)
        guard WCSession.default.isCompanionAppInstalled else {
            print("⚠️ iPhone app not installed")
            return
        }
        #else
        guard WCSession.default.isWatchAppInstalled else {
            print("⚠️ Watch app not installed")
            return
        }
        #endif
        
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(sessions)
            
            let message: [String: Any] = [
                "sessions": data,
                "timestamp": Date().timeIntervalSince1970
            ]
            
            if WCSession.default.isReachable {
                print("📡 Sending immediately...")
                WCSession.default.sendMessage(message, replyHandler: { reply in
                    print("✅ Sessions synced")
                }, errorHandler: { error in
                    print("⚠️ Failed: \(error.localizedDescription)")
                    WCSession.default.transferUserInfo(message)
                })
            } else {
                print("📤 Queueing for background transfer")
                WCSession.default.transferUserInfo(message)
            }
        } catch {
            print("❌ Failed to encode: \(error)")
        }
    }
    
    // MARK: - Receive Sessions
    
    private func handleReceivedSessions(_ data: [String: Any]) {
        guard let sessionsData = data["sessions"] as? Data else {
            print("⚠️ No sessions data")
            return
        }
        
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let receivedSessions = try decoder.decode([ColdSession].self, from: sessionsData)
            
            print("📥 Received \(receivedSessions.count) sessions")
            
            #if os(iOS)
            // iPhone: Add to SessionStore and save to iCloud KV Store
            DispatchQueue.main.async {
                for session in receivedSessions {
                    if !SessionStore.shared.sessions.contains(where: { $0.id == session.id }) {
                        SessionStore.shared.sessions.insert(session, at: 0)
                        print("✅ Added session: \(session.mode.rawValue)")
                    }
                }
                
                SessionStore.shared.sessions.sort { $0.date > $1.date }
                
                // Save all sessions to iCloud KV Store (instant!)
                iCloudSyncManager.shared.saveSessions(SessionStore.shared.sessions)
                
                // Update streak
                UserProfileManager.shared.updateStreak()
                
                SessionStore.shared.objectWillChange.send()
            }
            #else
            // Watch: Add to local storage
            DispatchQueue.main.async {
                for session in receivedSessions {
                    if !SessionStore.shared.sessions.contains(where: { $0.id == session.id }) {
                        SessionStore.shared.sessions.insert(session, at: 0)
                    }
                }
                SessionStore.shared.sessions.sort { $0.date > $1.date }
            }
            #endif
            
        } catch {
            print("❌ Failed to decode: \(error)")
        }
    }
}

// MARK: - WCSessionDelegate

extension WatchConnectivityManager: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error = error {
            print("❌ Activation failed: \(error.localizedDescription)")
        } else {
            print("✅ WCSession activated")
            
            if let pending = pendingSessions {
                print("📤 Sending pending sessions")
                performSync(pending)
                pendingSessions = nil
            }
        }
    }
    
    func session(_ session: WCSession, didReceiveMessage message: [String : Any], replyHandler: @escaping ([String : Any]) -> Void) {
        handleReceivedSessions(message)
        replyHandler(["status": "received"])
    }
    
    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String : Any] = [:]) {
        handleReceivedSessions(userInfo)
    }
    
    #if os(iOS)
    func sessionDidBecomeInactive(_ session: WCSession) {
        print("📡 Session inactive")
    }
    
    func sessionDidDeactivate(_ session: WCSession) {
        print("📡 Session deactivated")
        session.activate()
    }
    #endif
}
