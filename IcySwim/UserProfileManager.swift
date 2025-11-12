//
//  UserProfileManager.swift
//  IcySwim
//
//  Ultra-lightweight version - NO blocking operations
//  
//  Streak Calculation: Counts consecutive days with ANY cold exposure session
//  (Ice Bath, Cold Shower, or Open Water) lasting more than 15 seconds.
//  Multiple sessions on the same day count as a single streak day.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class UserProfileManager: ObservableObject {
    static let shared = UserProfileManager()
    
    @Published var profile: UserProfile
    
    private let profileKey = "userProfile"
    private var saveTask: Task<Void, Never>?
    
    private init() {
        // SYNCHRONOUS load from UserDefaults only (super fast)
        if let data = UserDefaults.standard.data(forKey: profileKey),
           let decoded = try? JSONDecoder().decode(UserProfile.self, from: data) {
            self.profile = decoded
            print("✅ Profile loaded")
        } else {
            self.profile = UserProfile(
                username: "Cold Warrior",
                currentStreak: 0,
                longestStreak: 0,
                lastSessionDate: nil
            )
            print("ℹ️ Default profile created")
        }
    }
    
    // MARK: - Update Methods (Ultra-lightweight)
    
    func updateUsername(_ newUsername: String) {
        // Update in memory immediately (this triggers UI update)
        profile.username = newUsername
        
        // Cancel any pending save
        saveTask?.cancel()
        
        // Delay save until after keyboard fully dismisses (1 second)
        saveTask = Task {
            try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second delay
            guard !Task.isCancelled else { return }
            await saveProfileBackground()
        }
    }
    
    func updatePhoto(_ image: UIImage) async {
        // Compress in background
        let compressed = await Task.detached(priority: .background) {
            image.jpegData(compressionQuality: 0.7)
        }.value
        
        profile.photoData = compressed
        
        // Save in background
        await Task.detached(priority: .background) {
            await self.saveProfileBackground()
        }.value
    }
    
    func updateStreak() {
        // Calculate streak without blocking
        // A streak counts ANY protocol (ice bath, cold shower, or open water) 
        // completed for more than 15 seconds on consecutive days
        Task.detached(priority: .background) {
            let sessions = await SessionStore.shared.sessions
            guard !sessions.isEmpty else {
                await MainActor.run {
                    if self.profile.currentStreak != 0 {
                        self.profile.currentStreak = 0
                        Task {
                            await self.saveProfileBackground()
                        }
                    }
                }
                return
            }
            
            let calendar = Calendar.current
            
            // Filter sessions that are longer than 15 seconds and group by day
            let validSessions = sessions.filter { $0.duration > 15 }
            let sessionsByDay = Dictionary(grouping: validSessions) { session in
                calendar.startOfDay(for: session.date)
            }
            
            // Get unique days with valid sessions, sorted from most recent
            let uniqueDays = sessionsByDay.keys.sorted(by: >)
            
            guard !uniqueDays.isEmpty else {
                await MainActor.run {
                    if self.profile.currentStreak != 0 {
                        self.profile.currentStreak = 0
                        Task {
                            await self.saveProfileBackground()
                        }
                    }
                }
                return
            }
            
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
            
            await MainActor.run {
                let oldStreak = self.profile.currentStreak
                let oldLongest = self.profile.longestStreak
                
                self.profile.currentStreak = streak
                self.profile.longestStreak = max(self.profile.longestStreak, streak)
                self.profile.lastSessionDate = validSessions.sorted { $0.date > $1.date }.first?.date
                
                if oldStreak != streak || oldLongest != self.profile.longestStreak {
                    Task {
                        await self.saveProfileBackground()
                    }
                }
            }
        }
    }
    
    // MARK: - Background Save (Never blocks UI)
    
    private func saveProfileBackground() async {
        do {
            let data = try JSONEncoder().encode(profile)
            
            // Save to UserDefaults (fast enough for background)
            UserDefaults.standard.set(data, forKey: profileKey)
            print("✅ Profile saved")
            
        } catch {
            print("❌ Save failed: \(error)")
        }
    }
}
