//
//  iCloudSyncManager.swift
//  IcySwim
//
//  Ultra-fast iCloud sync using Key-Value Store (NO CloudKit!)
//  Perfect for syncing personal data across devices
//

import Foundation
import Combine

class iCloudSyncManager: ObservableObject {
    static let shared = iCloudSyncManager()
    
    private let store = NSUbiquitousKeyValueStore.default
    private let sessionsKey = "sessions_v2"
    private var cancellables = Set<AnyCancellable>()
    
    private init() {
        // Listen for iCloud changes from other devices
        NotificationCenter.default.publisher(
            for: NSUbiquitousKeyValueStore.didChangeExternallyNotification
        )
        .sink { [weak self] notification in
            self?.handleiCloudChange(notification)
        }
        .store(in: &cancellables)
        
        // Sync immediately on init
        store.synchronize()
        
        print("☁️ iCloud KV Store initialized")
    }
    
    // MARK: - Save Sessions (Instant!)
    
    func saveSessions(_ sessions: [ColdSession]) {
        guard !sessions.isEmpty else { return }
        
        // Encode sessions
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        
        guard let data = try? encoder.encode(sessions) else {
            print("❌ Failed to encode sessions")
            return
        }
        
        // Save to iCloud KV Store (instant, non-blocking)
        store.set(data, forKey: sessionsKey)
        store.synchronize() // Triggers background sync to iCloud
        
        print("✅ Saved \(sessions.count) sessions to iCloud KV Store")
    }
    
    // MARK: - Load Sessions (Instant!)
    
    func loadSessions() -> [ColdSession] {
        guard let data = store.data(forKey: sessionsKey) else {
            print("ℹ️ No sessions in iCloud KV Store")
            return []
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        guard let sessions = try? decoder.decode([ColdSession].self, from: data) else {
            print("❌ Failed to decode sessions")
            return []
        }
        
        print("✅ Loaded \(sessions.count) sessions from iCloud KV Store")
        return sessions.sorted { $0.date > $1.date }
    }
    
    // MARK: - Handle External Changes
    
    private func handleiCloudChange(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let changeReason = userInfo[NSUbiquitousKeyValueStoreChangeReasonKey] as? Int else {
            return
        }
        
        // Reload sessions when another device makes changes
        if changeReason == NSUbiquitousKeyValueStoreServerChange ||
           changeReason == NSUbiquitousKeyValueStoreInitialSyncChange {
            
            print("☁️ iCloud data changed, reloading...")
            
            DispatchQueue.main.async {
                let sessions = self.loadSessions()
                SessionStore.shared.sessions = sessions
                SessionStore.shared.objectWillChange.send()
                
                // Update profile streak
                UserProfileManager.shared.updateStreak()
            }
        }
    }
}
