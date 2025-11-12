//
//  Models.swift
//  IcySwim Watch App
//
//  Data models for cold exposure sessions
//

import Foundation

enum SessionMode: String, Codable {
    case iceBath = "Ice Bath"
    case openWater = "Open Water"
    case coldShower = "Cold Shower"
    
    // Custom decoder to handle old saved data gracefully
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(String.self)
        
        // Try to match the raw value
        if let mode = SessionMode(rawValue: rawValue) {
            self = mode
        } else {
            // If we can't decode it, default to iceBath to preserve the session
            print("⚠️ Unknown SessionMode '\(rawValue)', defaulting to Ice Bath")
            self = .iceBath
        }
    }
}

// Individual heart rate sample with timestamp
struct HeartRateSample: Codable {
    var timestamp: TimeInterval // Seconds since session start
    var bpm: Int
}

struct ColdSession: Identifiable, Codable {
    var id = UUID()
    var date: Date
    var duration: TimeInterval
    var mode: SessionMode
    var waterTemp: Double
    var airTemp: Double?
    var windSpeed: Double?
    var windDirection: String?
    var locationName: String?
    
    // Location coordinates (for Open Water sessions)
    var latitude: Double?
    var longitude: Double?
    
    // Summary heart rate data (for backward compatibility and quick stats)
    var heartRateMin: Int?
    var heartRateAvg: Int?
    var heartRateMax: Int?
    
    // Time-series heart rate data (for graphing)
    var heartRateSamples: [HeartRateSample]?
}
