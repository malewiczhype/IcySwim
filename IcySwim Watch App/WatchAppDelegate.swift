//
//  WatchAppDelegate.swift
//  IcySwim Watch App
//
//  Watch extension delegate to better manage app lifecycle during timer sessions
//

import WatchKit
import Foundation
 

class WatchAppDelegate: NSObject, WKApplicationDelegate {
    
    // Track if we have an active workout session
    private var hasActiveSession = false
    
    func applicationDidFinishLaunching() {
        print("🏃 Watch app launched")
        
        // Register for background app refresh
        scheduleBackgroundRefresh()
    }
    
    func applicationDidBecomeActive() {
        print("🎯 Watch app became active")
        
        // If we have an active session, make sure it's still running
        NotificationCenter.default.post(name: .appDidBecomeActive, object: nil)
    }
    
    func applicationWillResignActive() {
        print("😴 Watch app will resign active")
        
        // Check if we have an active workout session
        let userDefaults = UserDefaults.standard
        hasActiveSession = userDefaults.bool(forKey: "hasActiveWorkoutSession")
        
        if hasActiveSession {
            print("💪 Active workout session detected - requesting background execution")
            scheduleBackgroundRefresh()
        }
    }
    
    func applicationDidEnterBackground() {
        print("🌙 Watch app entered background")
        
        if hasActiveSession {
            print("💪 Maintaining background execution for active workout")
            scheduleBackgroundRefresh()
        }
    }
    
    func applicationWillEnterForeground() {
        print("☀️ Watch app will enter foreground")
        
        // Notify views that we're coming back to foreground
        NotificationCenter.default.post(name: .appWillEnterForeground, object: nil)
    }
    
    func applicationShouldRequestHealthAuthorization() {
        // Request HealthKit authorization when the system asks
        print("🏥 System requested health authorization")
    }
    
    // Handle when the app needs to handle background tasks
    func handle(_ backgroundTasks: Set<WKRefreshBackgroundTask>) {
        for task in backgroundTasks {
            switch task {
            case let backgroundTask as WKApplicationRefreshBackgroundTask:
                // Handle app refresh background task
                print("🔄 Handling app refresh background task")
                
                // Check if we still have an active session
                let userDefaults = UserDefaults.standard
                let hasActiveSession = userDefaults.bool(forKey: "hasActiveWorkoutSession")
                
                if hasActiveSession {
                    print("💪 Active session detected in background - keeping alive")
                    scheduleBackgroundRefresh()
                    backgroundTask.setTaskCompletedWithSnapshot(false)
                } else {
                    print("📴 No active session - allowing normal background behavior")
                    backgroundTask.setTaskCompletedWithSnapshot(false)
                }
                
            case let snapshotTask as WKSnapshotRefreshBackgroundTask:
                // Handle snapshot refresh background task
                print("📸 Handling snapshot refresh background task")
                snapshotTask.setTaskCompleted(restoredDefaultState: true, estimatedSnapshotExpiration: Date.distantFuture, userInfo: nil)
                
            case let connectivityTask as WKWatchConnectivityRefreshBackgroundTask:
                // Handle watch connectivity background task
                print("📡 Handling watch connectivity background task")
                connectivityTask.setTaskCompletedWithSnapshot(false)
                
            default:
                // Handle other background tasks
                print("⚙️ Handling unknown background task")
                task.setTaskCompletedWithSnapshot(false)
            }
        }
    }
    
    // MARK: - Background Refresh
    
    private func scheduleBackgroundRefresh() {
        let fireDate = Date(timeIntervalSinceNow: 30) // Request refresh every 30 seconds during active sessions
        
        WKApplication.shared().scheduleBackgroundRefresh(
            withPreferredDate: fireDate,
            userInfo: nil
        ) { error in
            if let error = error {
                print("❌ Failed to schedule background refresh: \(error.localizedDescription)")
            } else {
                print("✅ Background refresh scheduled for active workout session")
            }
        }
    }
}

// MARK: - Notification Extensions

extension Notification.Name {
    static let appDidBecomeActive = Notification.Name("appDidBecomeActive")
    static let appWillEnterForeground = Notification.Name("appWillEnterForeground")
}
