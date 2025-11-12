//
//  HotSessionStore.swift
//  IcySwim
//
//  Store for managing sauna/hot exposure sessions
//

import Foundation
import Combine

@MainActor
class HotSessionStore: ObservableObject {
    static let shared = HotSessionStore()
    
    @Published var sessions: [HotSession] = []
    
    private let saveKey = "HotSessions"
    
    private init() {
        loadSessions()
    }
    
    // MARK: - Session Management
    
    func addSession(_ session: HotSession) {
        sessions.append(session)
        sessions.sort { $0.date > $1.date }
        saveSessions()
    }
    
    func updateSession(_ session: HotSession) {
        if let index = sessions.firstIndex(where: { $0.id == session.id }) {
            sessions[index] = session
            saveSessions()
        }
    }
    
    func deleteSession(_ session: HotSession) {
        sessions.removeAll { $0.id == session.id }
        saveSessions()
    }
    
    // MARK: - Statistics
    
    var totalSessions: Int {
        sessions.count
    }
    
    var totalSaunaTime: TimeInterval {
        sessions.reduce(0) { $0 + $1.totalSaunaTime }
    }
    
    var averageTemperature: Double {
        guard !sessions.isEmpty else { return 0 }
        return sessions.reduce(0) { $0 + $1.temperature } / Double(sessions.count)
    }
    
    var totalRounds: Int {
        sessions.reduce(0) { $0 + $1.rounds.count }
    }
    
    // MARK: - Persistence
    
    private func saveSessions() {
        if let encoded = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }
    
    private func loadSessions() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([HotSession].self, from: data) {
            sessions = decoded.sorted { $0.date > $1.date }
        }
    }
}
