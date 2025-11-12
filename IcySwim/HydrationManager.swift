//
//  HydrationManager.swift
//  IcySwim
//
//  Manager for tracking daily water consumption and dehydration from sauna sessions
//

import Foundation
import Combine

@MainActor
class HydrationManager: ObservableObject {
    static let shared = HydrationManager()
    
    // Water measurements
    static let glassSize = 200 // ml per glass
    static let saunaRoundDehydration = 400 // ml lost per sauna round
    
    @Published var dailyWaterConsumed: Int = 0 // in ml
    @Published var dailyWaterLost: Int = 0 // in ml (from sauna)
    @Published var dailyGoal: Int = 2000 // in ml (default 2 liters)
    
    private let saveKeyConsumed = "DailyWaterConsumed"
    private let saveKeyLost = "DailyWaterLost"
    private let saveKeyGoal = "DailyWaterGoal"
    private let saveKeyDate = "HydrationTrackingDate"
    
    private init() {
        loadDailyData()
        checkAndResetIfNewDay()
    }
    
    // MARK: - Water Management
    
    /// Add water consumed (in glasses)
    func addWater(glasses: Int) {
        let ml = glasses * HydrationManager.glassSize
        dailyWaterConsumed += ml
        saveDailyData()
    }
    
    /// Add water consumed (in ml)
    func addWater(amount: Int) {
        dailyWaterConsumed += amount
        saveDailyData()
    }
    
    /// Remove water lost through sauna (in ml)
    func removeWater(amount: Int) {
        dailyWaterLost += amount
        saveDailyData()
    }
    
    /// Record sauna round dehydration
    func recordSaunaRound() {
        dailyWaterLost += HydrationManager.saunaRoundDehydration
        saveDailyData()
    }
    
    /// Record multiple sauna rounds
    func recordSaunaRounds(count: Int) {
        dailyWaterLost += (HydrationManager.saunaRoundDehydration * count)
        saveDailyData()
    }
    
    /// Set daily hydration goal (in ml)
    func setDailyGoal(ml: Int) {
        dailyGoal = ml
        saveDailyData()
    }
    
    /// Reset daily tracking (for new day)
    func resetDaily() {
        dailyWaterConsumed = 0
        dailyWaterLost = 0
        saveDailyData()
    }
    
    // MARK: - Computed Properties
    
    /// Net water balance (consumed - lost)
    var netWaterBalance: Int {
        dailyWaterConsumed - dailyWaterLost
    }
    
    /// Adjusted goal accounting for water loss
    var adjustedGoal: Int {
        dailyGoal + dailyWaterLost
    }
    
    /// Progress towards adjusted goal (0.0 to 1.0+)
    var progress: Double {
        guard adjustedGoal > 0 else { return 0 }
        return Double(dailyWaterConsumed) / Double(adjustedGoal)
    }
    
    /// Is goal met?
    var isGoalMet: Bool {
        dailyWaterConsumed >= adjustedGoal
    }
    
    /// Remaining water needed to meet goal (in ml)
    var remainingToGoal: Int {
        max(0, adjustedGoal - dailyWaterConsumed)
    }
    
    /// Remaining water needed to meet goal (in glasses, rounded up)
    var remainingGlasses: Int {
        Int(ceil(Double(remainingToGoal) / Double(HydrationManager.glassSize)))
    }
    
    // MARK: - Persistence
    
    private func saveDailyData() {
        UserDefaults.standard.set(dailyWaterConsumed, forKey: saveKeyConsumed)
        UserDefaults.standard.set(dailyWaterLost, forKey: saveKeyLost)
        UserDefaults.standard.set(dailyGoal, forKey: saveKeyGoal)
        UserDefaults.standard.set(Date(), forKey: saveKeyDate)
    }
    
    private func loadDailyData() {
        dailyWaterConsumed = UserDefaults.standard.integer(forKey: saveKeyConsumed)
        dailyWaterLost = UserDefaults.standard.integer(forKey: saveKeyLost)
        
        let savedGoal = UserDefaults.standard.integer(forKey: saveKeyGoal)
        if savedGoal > 0 {
            dailyGoal = savedGoal
        }
    }
    
    private func checkAndResetIfNewDay() {
        guard let lastDate = UserDefaults.standard.object(forKey: saveKeyDate) as? Date else {
            // First time using app
            saveDailyData()
            return
        }
        
        let calendar = Calendar.current
        if !calendar.isDateInToday(lastDate) {
            // New day, reset counters
            resetDaily()
        }
    }
    
    // MARK: - Formatting Helpers
    
    /// Format ml to liters string
    static func formatML(_ ml: Int) -> String {
        let liters = Double(ml) / 1000.0
        if liters >= 1.0 {
            return String(format: "%.1fL", liters)
        } else {
            return "\(ml)ml"
        }
    }
    
    /// Convert ml to glasses (rounded up)
    static func mlToGlasses(_ ml: Int) -> Int {
        Int(ceil(Double(ml) / Double(glassSize)))
    }
}
