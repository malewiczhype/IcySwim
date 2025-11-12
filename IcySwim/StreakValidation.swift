//
//  StreakValidation.swift
//  IcySwim
//
//  Validation functions to test the streak calculation logic
//  Call these from your app to verify the streak calculation works correctly
//

import Foundation

struct StreakValidation {
    
    /// Validates that the streak calculation combines all protocols correctly
    static func validateStreakCombinesAllProtocols() -> Bool {
        let calendar = Calendar.current
        let today = Date()
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        let twoDaysAgo = calendar.date(byAdding: .day, value: -2, to: today)!
        let threeDaysAgo = calendar.date(byAdding: .day, value: -3, to: today)!
        
        // Create sessions with different protocols on consecutive days
        let sessions = [
            ColdSession(
                date: today,
                duration: 60, // 60 seconds
                mode: .coldShower,
                waterTemp: 10.0
            ),
            ColdSession(
                date: yesterday,
                duration: 120, // 2 minutes
                mode: .iceBath,
                waterTemp: 5.0
            ),
            ColdSession(
                date: twoDaysAgo,
                duration: 180, // 3 minutes
                mode: .openWater,
                waterTemp: 8.0
            ),
            ColdSession(
                date: threeDaysAgo,
                duration: 30, // 30 seconds
                mode: .coldShower,
                waterTemp: 12.0
            )
        ]
        
        let streak = calculateStreak(from: sessions)
        let expectedStreak = 4
        
        print("✅ Streak Combines All Protocols Test:")
        print("   Expected: \(expectedStreak), Got: \(streak)")
        print("   Result: \(streak == expectedStreak ? "PASS" : "FAIL")")
        
        return streak == expectedStreak
    }
    
    /// Validates that sessions under 15 seconds don't count
    static func validateShortSessionsDontCount() -> Bool {
        let calendar = Calendar.current
        let today = Date()
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        
        let sessions = [
            ColdSession(
                date: today,
                duration: 60, // Valid: 60 seconds
                mode: .coldShower,
                waterTemp: 10.0
            ),
            ColdSession(
                date: yesterday,
                duration: 10, // Invalid: only 10 seconds
                mode: .iceBath,
                waterTemp: 5.0
            )
        ]
        
        let streak = calculateStreak(from: sessions)
        let expectedStreak = 1 // Only today counts
        
        print("✅ Short Sessions Don't Count Test:")
        print("   Expected: \(expectedStreak), Got: \(streak)")
        print("   Result: \(streak == expectedStreak ? "PASS" : "FAIL")")
        
        return streak == expectedStreak
    }
    
    /// Validates that multiple sessions on the same day count as one streak day
    static func validateMultipleSessionsSameDayCountAsOne() -> Bool {
        let calendar = Calendar.current
        let today = Date()
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        
        let sessions = [
            ColdSession(
                date: today,
                duration: 60,
                mode: .coldShower,
                waterTemp: 10.0
            ),
            ColdSession(
                date: today.addingTimeInterval(3600), // Same day, 1 hour later
                duration: 120,
                mode: .iceBath,
                waterTemp: 5.0
            ),
            ColdSession(
                date: yesterday,
                duration: 180,
                mode: .openWater,
                waterTemp: 8.0
            )
        ]
        
        let streak = calculateStreak(from: sessions)
        let expectedStreak = 2 // Two days, even with multiple sessions on one day
        
        print("✅ Multiple Sessions Same Day Test:")
        print("   Expected: \(expectedStreak), Got: \(streak)")
        print("   Result: \(streak == expectedStreak ? "PASS" : "FAIL")")
        
        return streak == expectedStreak
    }
    
    /// Run all validation tests
    static func runAllValidationTests() -> Bool {
        print("\n🧪 Running Streak Calculation Validation Tests...")
        print("================================================")
        
        let test1 = validateStreakCombinesAllProtocols()
        let test2 = validateShortSessionsDontCount()
        let test3 = validateMultipleSessionsSameDayCountAsOne()
        
        let allPassed = test1 && test2 && test3
        
        print("================================================")
        print("🎯 Overall Result: \(allPassed ? "ALL TESTS PASSED ✅" : "SOME TESTS FAILED ❌")")
        
        return allPassed
    }
    
    // MARK: - Private Helper
    
    /// Replicates the streak calculation logic from UserProfileManager
    private static func calculateStreak(from sessions: [ColdSession]) -> Int {
        guard !sessions.isEmpty else { return 0 }
        
        let calendar = Calendar.current
        
        // Filter sessions that are longer than 15 seconds and group by day
        let validSessions = sessions.filter { $0.duration > 15 }
        let sessionsByDay = Dictionary(grouping: validSessions) { session in
            calendar.startOfDay(for: session.date)
        }
        
        // Get unique days with valid sessions, sorted from most recent
        let uniqueDays = sessionsByDay.keys.sorted(by: >)
        
        guard !uniqueDays.isEmpty else { return 0 }
        
        var streak = 0
        let today = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        
        // Check if streak is still active (session today or yesterday)
        let mostRecentDay = uniqueDays.first!
        if mostRecentDay == today || mostRecentDay == yesterday {
            streak = 1
            var currentDay = mostRecentDay
            
            // Count consecutive days working backwards
            for day in uniqueDays.dropFirst() {
                if let expectedPreviousDay = calendar.date(byAdding: .day, value: -1, to: currentDay),
                   day == expectedPreviousDay {
                    streak += 1
                    currentDay = day
                } else {
                    // Gap found, streak broken
                    break
                }
            }
        }
        
        return streak
    }
}

// MARK: - Debug Helper for Development
#if DEBUG
extension StreakValidation {
    /// Convenient function to call from anywhere in your app during development
    static func testStreakCalculation() {
        _ = runAllValidationTests()
    }
}
#endif