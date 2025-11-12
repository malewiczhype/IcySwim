//
//  HotSession.swift
//  IcySwim
//
//  Model for sauna/hot exposure sessions with rounds and breaks
//

import Foundation

// MARK: - Hot Session Model
struct HotSession: Identifiable, Codable {
    let id: UUID
    var date: Date
    var rounds: [SaunaRound]
    var temperature: Double // Temperature in Celsius
    
    init(id: UUID = UUID(), date: Date = Date(), rounds: [SaunaRound] = [], temperature: Double = 90.0) {
        self.id = id
        self.date = date
        self.rounds = rounds
        self.temperature = temperature
    }
    
    // Computed properties
    var totalDuration: TimeInterval {
        rounds.reduce(0) { $0 + $1.duration + ($1.breakAfter?.duration ?? 0) }
    }
    
    var totalSaunaTime: TimeInterval {
        rounds.reduce(0) { $0 + $1.duration }
    }
    
    var totalBreakTime: TimeInterval {
        rounds.reduce(0) { $0 + ($1.breakAfter?.duration ?? 0) }
    }
    
    var totalWaterConsumed: Int {
        rounds.reduce(0) { $0 + ($1.breakAfter?.glassesOfWater ?? 0) }
    }
    
    var endDate: Date {
        date.addingTimeInterval(totalDuration)
    }
}

// MARK: - Sauna Round Model
struct SaunaRound: Identifiable, Codable {
    let id: UUID
    var duration: TimeInterval // Duration in seconds
    var breakAfter: SaunaBreak? // Optional break after this round
    
    init(id: UUID = UUID(), duration: TimeInterval, breakAfter: SaunaBreak? = nil) {
        self.id = id
        self.duration = duration
        self.breakAfter = breakAfter
    }
}

// MARK: - Sauna Break Model
struct SaunaBreak: Codable {
    var duration: TimeInterval // Break duration in seconds
    var glassesOfWater: Int // Number of glasses consumed during break
    
    init(duration: TimeInterval, glassesOfWater: Int = 0) {
        self.duration = duration
        self.glassesOfWater = glassesOfWater
    }
}
