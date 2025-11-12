//
//  UserProfile.swift
//  IcySwim
//
//  User profile model with streak tracking
//

import Foundation
import SwiftUI

struct UserProfile: Codable, Identifiable {
    var id = UUID()
    var username: String
    var photoData: Data? // Store image as Data
    var currentStreak: Int
    var longestStreak: Int
    var lastSessionDate: Date?
    var createdAt: Date
    
    init(
        username: String = "Cold Warrior",
        photoData: Data? = nil,
        currentStreak: Int = 0,
        longestStreak: Int = 0,
        lastSessionDate: Date? = nil,
        createdAt: Date = Date()
    ) {
        self.username = username
        self.photoData = photoData
        self.currentStreak = currentStreak
        self.longestStreak = longestStreak
        self.lastSessionDate = lastSessionDate
        self.createdAt = createdAt
    }
    
    // Helper to get UIImage from photoData
    var profileImage: UIImage? {
        guard let data = photoData else { return nil }
        return UIImage(data: data)
    }
    
    // Helper to check if streak is active (last session was today or yesterday)
    var isStreakActive: Bool {
        guard let lastDate = lastSessionDate else { return false }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let lastSessionDay = calendar.startOfDay(for: lastDate)
        let daysDifference = calendar.dateComponents([.day], from: lastSessionDay, to: today).day ?? 0
        return daysDifference <= 1
    }
    
    // Update streak based on new session
    mutating func updateStreak(sessionDate: Date) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: sessionDate)
        
        guard let lastDate = lastSessionDate else {
            // First session ever
            currentStreak = 1
            longestStreak = 1
            lastSessionDate = sessionDate
            return
        }
        
        let lastSessionDay = calendar.startOfDay(for: lastDate)
        
        // If session is on the same day, don't update streak
        if calendar.isDate(today, inSameDayAs: lastSessionDay) {
            return
        }
        
        let daysDifference = calendar.dateComponents([.day], from: lastSessionDay, to: today).day ?? 0
        
        if daysDifference == 1 {
            // Consecutive day - increment streak
            currentStreak += 1
            if currentStreak > longestStreak {
                longestStreak = currentStreak
            }
        } else if daysDifference > 1 {
            // Missed days - reset streak
            currentStreak = 1
        }
        // daysDifference == 0 means same day, already handled above
        
        lastSessionDate = sessionDate
    }
}
