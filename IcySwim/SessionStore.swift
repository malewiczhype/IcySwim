//
//  SessionStore.swift
//  IcySwim
//
//  Lightning-fast version using iCloud KV Store (NO CloudKit delays!)
//

import Foundation
import Combine
import SwiftUI

class SessionStore: ObservableObject {
    static let shared = SessionStore()
    
    @Published var sessions: [ColdSession] = []
    
    private init() {
        // Initialize WatchConnectivity
        _ = WatchConnectivityManager.shared
        
        #if os(iOS)
        // iPhone: Load from iCloud KV Store (INSTANT!)
        sessions = iCloudSyncManager.shared.loadSessions()
        print("✅ Loaded \(sessions.count) sessions instantly")
        #else
        // Watch: Load from local storage
        loadLocalSessions()
        #endif
    }
    
    // MARK: - Add Session
    
    func addSession(_ session: ColdSession) {
        print("📝 Adding session: \(session.mode.rawValue)")
        
        // Add to local array immediately
        sessions.insert(session, at: 0)
        
        #if os(iOS)
        // iPhone: Save to iCloud KV Store (instant, non-blocking)
        iCloudSyncManager.shared.saveSessions(sessions)
        UserProfileManager.shared.updateStreak()
        #elseif os(watchOS)
        // Watch: Save locally and sync to iPhone
        saveLocalSessions()
        WatchConnectivityManager.shared.syncSessions([session])
        #endif
    }
    
    // MARK: - Delete Session
    
    func deleteSession(at indexSet: IndexSet) {
        for index in indexSet {
            let session = sessions[index]
            deleteSession(session)
        }
    }
    
    func deleteSession(_ session: ColdSession) {
        print("🗑️ Deleting session: \(session.id)")
        
        sessions.removeAll { $0.id == session.id }
        
        #if os(iOS)
        // iPhone: Save to iCloud KV Store
        iCloudSyncManager.shared.saveSessions(sessions)
        UserProfileManager.shared.updateStreak()
        #else
        // Watch: Save locally
        saveLocalSessions()
        #endif
    }
    
    // MARK: - Update Session
    
    func updateSession(_ updatedSession: ColdSession) {
        guard let index = sessions.firstIndex(where: { $0.id == updatedSession.id }) else {
            print("⚠️ Session not found for update: \(updatedSession.id)")
            return
        }
        
        print("📝 Updating session: \(updatedSession.mode.rawValue)")
        sessions[index] = updatedSession
        
        #if os(iOS)
        // iPhone: Save to iCloud KV Store
        iCloudSyncManager.shared.saveSessions(sessions)
        UserProfileManager.shared.updateStreak()
        #else
        // Watch: Save locally
        saveLocalSessions()
        #endif
    }
    
    // MARK: - Heart Rate Recovery
    
    #if os(iOS)
    /// Attempts to recover missing heart rate data for sessions that lack HR data
    func recoverMissingHeartRateData(completion: @escaping (Int) -> Void = { _ in }) {
        let sessionsNeedingRecovery = sessions.filter { session in
            return session.heartRateAvg == nil || session.heartRateSamples?.isEmpty != false
        }
        
        guard !sessionsNeedingRecovery.isEmpty else {
            print("ℹ️ No sessions need heart rate recovery")
            completion(0)
            return
        }
        
        print("🔄 Attempting to recover heart rate data for \(sessionsNeedingRecovery.count) sessions")
        
        HealthDataManager.shared.recoverHeartRateDataForSessionsMissingHR(sessions: sessionsNeedingRecovery) { [weak self] recoveredSessions in
            guard let self = self else { return }
            
            var updatedCount = 0
            
            for recoveredSession in recoveredSessions {
                self.updateSession(recoveredSession)
                updatedCount += 1
                print("✅ Recovered HR data for session from \(recoveredSession.date)")
            }
            
            if updatedCount > 0 {
                print("🎉 Successfully recovered heart rate data for \(updatedCount) sessions")
                self.objectWillChange.send()
            }
            
            completion(updatedCount)
        }
    }
    #endif
    
    // MARK: - Reload
    
    func reloadSessions() {
        #if os(iOS)
        sessions = iCloudSyncManager.shared.loadSessions()
        UserProfileManager.shared.updateStreak()
        #else
        loadLocalSessions()
        #endif
        objectWillChange.send()
    }
    
    // MARK: - Local Storage (Watch Only)
    
    #if os(watchOS)
    private let localStorageKey = "localSessions"
    
    private func saveLocalSessions() {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(sessions)
            UserDefaults.standard.set(data, forKey: localStorageKey)
            print("✅ Sessions saved locally")
        } catch {
            print("❌ Failed to save locally: \(error)")
        }
    }
    
    private func loadLocalSessions() {
        guard let data = UserDefaults.standard.data(forKey: localStorageKey) else {
            print("ℹ️ No local sessions found")
            return
        }
        
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            sessions = try decoder.decode([ColdSession].self, from: data)
            print("✅ Loaded \(sessions.count) sessions from local storage")
        } catch {
            print("❌ Failed to load local sessions: \(error)")
        }
    }
    #endif
    
    // MARK: - Statistics
    
    var totalSessions: Int {
        sessions.count
    }
    
    var totalTime: TimeInterval {
        sessions.reduce(0) { $0 + $1.duration }
    }
    
    var averageTemp: Double {
        guard !sessions.isEmpty else { return 0 }
        return sessions.reduce(0) { $0 + $1.waterTemp } / Double(sessions.count)
    }
    
    var longestSession: TimeInterval {
        sessions.map { $0.duration }.max() ?? 0
    }
    
    func sessionsThisWeek() -> [ColdSession] {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return sessions.filter { $0.date >= weekAgo }
    }
    
    func sessionsThisMonth() -> [ColdSession] {
        let monthAgo = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
        return sessions.filter { $0.date >= monthAgo }
    }
}
