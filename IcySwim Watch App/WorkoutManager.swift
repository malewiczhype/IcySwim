//
//  WorkoutManager.swift
//  IcySwim Watch App
//
//  Manages HealthKit workout sessions to keep app active during cold exposure
//  - Keeps screen awake
//  - Allows app to run when submerged/in water (Water Lock for swimming activities)
//  - Tracks heart rate data
//  - Water Lock triggered by physical water contact sensors, not just workout type
//

import Foundation
import HealthKit
import Combine

class WorkoutManager: NSObject, ObservableObject {
    let healthStore = HKHealthStore()
    var session: HKWorkoutSession?
    var builder: HKLiveWorkoutBuilder?
    
    @Published var isActive = false
    @Published var heartRate: Double = 0
    @Published var heartRateMin: Int?
    @Published var heartRateMax: Int?
    @Published var sessionState: HKWorkoutSessionState?
    
    private var heartRates: [Double] = []
    private var heartRateSamples: [HeartRateSample] = []
    private var sessionStartTime: Date?
    private var workoutEndingInProgress = false
    
    override init() {
        super.init()
        requestAuthorization()
    }
    
    func requestAuthorization() {
        let typesToShare: Set = [
            HKQuantityType.workoutType()
        ]
        
        let typesToRead: Set = [
            HKQuantityType.quantityType(forIdentifier: .heartRate)!
        ]
        
        healthStore.requestAuthorization(toShare: typesToShare, read: typesToRead) { success, error in
            if let error = error {
                print("❌ HealthKit authorization failed: \(error.localizedDescription)")
            } else {
                print("✅ HealthKit authorized")
            }
        }
    }
    
    func startWorkout(mode: SessionMode) {
        let configuration = HKWorkoutConfiguration()
        
        // Set activity type based on mode
        switch mode {
        case .openWater:
            configuration.activityType = .swimming
            configuration.locationType = .outdoor
            configuration.swimmingLocationType = .openWater
            
        case .iceBath:
            configuration.activityType = .swimming
            configuration.locationType = .indoor
            configuration.swimmingLocationType = .pool
            let lapLength = HKQuantity(unit: .meter(), doubleValue: 2.0)
            configuration.lapLength = lapLength
            
        case .coldShower:
            // Cold showers don't reliably trigger Water Lock since the watch may not get wet enough
            // Use 'other' activity type - more appropriate for cold exposure therapy
            configuration.activityType = .other
            configuration.locationType = .indoor
        }
        
        do {
            session = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
            builder = session?.associatedWorkoutBuilder()
            
            session?.delegate = self
            builder?.delegate = self
            
            builder?.dataSource = HKLiveWorkoutDataSource(
                healthStore: healthStore,
                workoutConfiguration: configuration
            )
            
            let startDate = Date()
            sessionStartTime = startDate
            session?.startActivity(with: startDate)
            builder?.beginCollection(withStart: startDate) { success, error in
                if let error = error {
                    print("❌ Failed to begin collection: \(error.localizedDescription)")
                } else {
                    print("✅ Workout collection started - app should now stay more active")
                }
            }
            
            isActive = true
            
            // Store active session state for background management
            UserDefaults.standard.set(true, forKey: "hasActiveWorkoutSession")
            UserDefaults.standard.set(mode.rawValue, forKey: "activeWorkoutMode")
            UserDefaults.standard.set(startDate, forKey: "activeWorkoutStartTime")
            
            print("✅ Workout session started for \(mode.rawValue) - screen should stay awake longer")
            
        } catch {
            print("❌ Failed to start workout: \(error.localizedDescription)")
        }
    }
    
    func pauseWorkout() {
        session?.pause()
        print("⏸️ Workout paused")
    }
    
    func resumeWorkout() {
        session?.resume()
        print("▶️ Workout resumed")
    }
    
    func forceEndWorkout(completion: @escaping (Int?, Int?, Int?, [HeartRateSample]?) -> Void) {
        print("🚨 forceEndWorkout() called - this will end the workout regardless of state")
        
        // Prevent multiple simultaneous ending attempts
        if workoutEndingInProgress {
            print("⚠️ Workout ending already in progress, ignoring force end call")
            return
        }
        
        guard let session = session else {
            print("⚠️ No active session to end")
            completion(nil, nil, nil, nil)
            return
        }
        
        // Check current state and force to end
        switch session.state {
        case .paused:
            print("🔄 Session was paused, resuming before force ending")
            session.resume()
            // Give it a moment to resume before ending
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.endWorkout(completion: completion)
            }
        case .running:
            print("🏃 Session was running, ending immediately")
            endWorkout(completion: completion)
        case .ended:
            print("✅ Session was already ended")
            completion(nil, nil, nil, nil)
        default:
            print("❓ Session in unknown state: \(session.state), trying to end anyway")
            endWorkout(completion: completion)
        }
    }
    
    // MARK: - Debug Information
    
    func getSessionDebugInfo() -> String {
        guard let session = session else {
            return "❌ No active session"
        }
        
        return """
        🔍 Session Debug Info:
        - State: \(session.state.rawValue) (\(sessionStateString(session.state)))
        - Activity: \(session.workoutConfiguration.activityType.rawValue)
        - Location: \(session.workoutConfiguration.locationType.rawValue)
        - Is Active: \(isActive)
        - Ending in Progress: \(workoutEndingInProgress)
        - Builder exists: \(builder != nil)
        - HR samples count: \(heartRateSamples.count)
        - Session start time: \(sessionStartTime?.description ?? "nil")
        """
    }
    
    private func sessionStateString(_ state: HKWorkoutSessionState) -> String {
        switch state {
        case .notStarted: return "Not Started"
        case .running: return "Running"
        case .ended: return "Ended"
        case .paused: return "Paused"
        case .prepared: return "Prepared"
        case .stopped: return "Stopped"
        @unknown default: return "Unknown"
        }
    }
    
    func endWorkout(completion: @escaping (Int?, Int?, Int?, [HeartRateSample]?) -> Void) {
        print("🛑 endWorkout() called - forcing session to END")
        print("📊 Current session state: \(session?.state.rawValue ?? -1)")
        
        // Prevent multiple simultaneous ending attempts
        if workoutEndingInProgress {
            print("⚠️ Workout ending already in progress, ignoring duplicate call")
            return
        }
        workoutEndingInProgress = true
        
        guard let session = session else {
            print("⚠️ No session to end")
            workoutEndingInProgress = false
            completion(nil, nil, nil, nil)
            return
        }
        
        // Set up a timeout to prevent hanging
        let timeoutWorkItem = DispatchWorkItem {
            if self.workoutEndingInProgress {
                print("⏰ Workout ending timed out after 10 seconds - forcing completion")
                self.workoutEndingInProgress = false
                DispatchQueue.main.async {
                    self.forceCleanupWorkout()
                    completion(nil, nil, nil, nil)
                }
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 10, execute: timeoutWorkItem)
        
        // First, make sure the session is not paused
        if session.state == .paused {
            print("⚠️ Session was paused, resuming before ending")
            session.resume()
            // Give it a moment to resume
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.actuallyEndWorkout(completion: completion, timeoutWorkItem: timeoutWorkItem)
            }
        } else {
            actuallyEndWorkout(completion: completion, timeoutWorkItem: timeoutWorkItem)
        }
    }
    
    private func actuallyEndWorkout(completion: @escaping (Int?, Int?, Int?, [HeartRateSample]?) -> Void, timeoutWorkItem: DispatchWorkItem) {
        print("🔚 Actually ending the workout session now...")
        
        // End the session
        session?.end()
        print("✅ Session.end() called")
        
        builder?.endCollection(withEnd: Date()) { success, error in
            print("📝 endCollection callback - success: \(success)")
            if let error = error {
                print("❌ Failed to end collection: \(error.localizedDescription)")
                if self.workoutEndingInProgress {
                    self.workoutEndingInProgress = false
                    timeoutWorkItem.cancel()
                    completion(nil, nil, nil, nil)
                }
                return
            }
            
            print("✅ Collection ended successfully, now finishing workout...")
            self.builder?.finishWorkout { workout, error in
                print("🏁 finishWorkout callback")
                if let error = error {
                    print("❌ Failed to finish workout: \(error.localizedDescription)")
                    if self.workoutEndingInProgress {
                        self.workoutEndingInProgress = false
                        timeoutWorkItem.cancel()
                        completion(nil, nil, nil, nil)
                    }
                    return
                }
                
                if self.workoutEndingInProgress {
                    self.workoutEndingInProgress = false
                    timeoutWorkItem.cancel()
                    
                    print("✅ Workout saved to HealthKit")
                    
                    // Calculate heart rate stats
                    let hrMin = self.heartRates.isEmpty ? nil : Int(self.heartRates.min() ?? 0)
                    let hrMax = self.heartRates.isEmpty ? nil : Int(self.heartRates.max() ?? 0)
                    let hrAvg = self.heartRates.isEmpty ? nil : Int(self.heartRates.reduce(0, +) / Double(self.heartRates.count))
                    
                    // Return samples for graphing
                    let samples = self.heartRateSamples.isEmpty ? nil : self.heartRateSamples
                    
                    print("📊 HR Stats: min=\(hrMin ?? 0), avg=\(hrAvg ?? 0), max=\(hrMax ?? 0), samples=\(self.heartRateSamples.count)")
                    
                    DispatchQueue.main.async {
                        self.isActive = false
                        
                        // Clear active session state
                        UserDefaults.standard.removeObject(forKey: "hasActiveWorkoutSession")
                        UserDefaults.standard.removeObject(forKey: "activeWorkoutMode")
                        UserDefaults.standard.removeObject(forKey: "activeWorkoutStartTime")
                        
                        // Reset for next session
                        self.heartRates.removeAll()
                        self.heartRateSamples.removeAll()
                        self.sessionStartTime = nil
                        
                        print("🎯 Calling completion with HR data")
                        completion(hrMin, hrAvg, hrMax, samples)
                    }
                } else {
                    print("⚠️ finishWorkout callback called but already completed")
                }
            }
        }
    }

    private func forceCleanupWorkout() {
        print("🧹 Force cleaning up workout session")
        workoutEndingInProgress = false
        isActive = false
        sessionState = .ended
        
        // Clear active session state
        UserDefaults.standard.removeObject(forKey: "hasActiveWorkoutSession")
        UserDefaults.standard.removeObject(forKey: "activeWorkoutMode")
        UserDefaults.standard.removeObject(forKey: "activeWorkoutStartTime")
        
        // Reset for next session
        heartRates.removeAll()
        heartRateSamples.removeAll()
        sessionStartTime = nil
        
        // Force end the session if it's still active
        session?.end()
        session = nil
        builder = nil
    }
    
    func updateHeartRate(_ samples: [HKQuantitySample]) {
        guard let sample = samples.first else { return }
        
        let heartRateUnit = HKUnit.count().unitDivided(by: .minute())
        let value = sample.quantity.doubleValue(for: heartRateUnit)
        
        DispatchQueue.main.async {
            self.heartRate = value
            self.heartRates.append(value)
            
            // Store sample with timestamp relative to session start
            if let startTime = self.sessionStartTime {
                let timestamp = sample.startDate.timeIntervalSince(startTime)
                let hrSample = HeartRateSample(timestamp: timestamp, bpm: Int(value))
                self.heartRateSamples.append(hrSample)
                
                if self.heartRateSamples.count % 10 == 0 { // Log every 10 samples
                    print("💓 HR samples collected: \(self.heartRateSamples.count)")
                }
            }
            
            // Update min/max
            if let currentMin = self.heartRateMin {
                self.heartRateMin = min(currentMin, Int(value))
            } else {
                self.heartRateMin = Int(value)
            }
            
            if let currentMax = self.heartRateMax {
                self.heartRateMax = max(currentMax, Int(value))
            } else {
                self.heartRateMax = Int(value)
            }
        }
    }
}

// MARK: - HKWorkoutSessionDelegate

extension WorkoutManager: HKWorkoutSessionDelegate {
    func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState, from fromState: HKWorkoutSessionState, date: Date) {
        print("🏃 Workout state changed: \(fromState.rawValue) -> \(toState.rawValue)")
        
        DispatchQueue.main.async {
            self.sessionState = toState
            
            switch toState {
            case .running:
                print("✅ Workout running - app should stay active")
            case .paused:
                print("⏸️ Workout paused")
                // If the workout gets paused by system controls, we might need to handle this
                // For now, just log it - but in ice bath mode, we generally want to end, not pause
                if fromState == .running {
                    print("⚠️ Workout was paused (possibly by system controls)")
                }
            case .ended:
                print("🛑 Workout ended")
                self.isActive = false
            default:
                break
            }
        }
    }
    
    func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        print("❌ Workout session failed: \(error.localizedDescription)")
        DispatchQueue.main.async {
            self.isActive = false
            self.sessionState = nil
        }
    }
}

// MARK: - HKLiveWorkoutBuilderDelegate

extension WorkoutManager: HKLiveWorkoutBuilderDelegate {
    func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        for type in collectedTypes {
            guard let quantityType = type as? HKQuantityType,
                  quantityType == HKQuantityType.quantityType(forIdentifier: .heartRate) else { continue }
            
            let statistics = workoutBuilder.statistics(for: quantityType)
            if let heartRateQuantity = statistics?.mostRecentQuantity() {
                let heartRateUnit = HKUnit.count().unitDivided(by: .minute())
                let value = heartRateQuantity.doubleValue(for: heartRateUnit)
                
                DispatchQueue.main.async {
                    self.heartRate = value
                    self.heartRates.append(value)
                    
                    // Store sample with timestamp relative to session start
                    if let startTime = self.sessionStartTime {
                        let timestamp = Date().timeIntervalSince(startTime)
                        let hrSample = HeartRateSample(timestamp: timestamp, bpm: Int(value))
                        self.heartRateSamples.append(hrSample)
                        
                        if self.heartRateSamples.count % 10 == 0 { // Log every 10 samples
                            print("💓 HR samples collected: \(self.heartRateSamples.count)")
                        }
                    }
                    
                    if let currentMin = self.heartRateMin {
                        self.heartRateMin = min(currentMin, Int(value))
                    } else {
                        self.heartRateMin = Int(value)
                    }
                    
                    if let currentMax = self.heartRateMax {
                        self.heartRateMax = max(currentMax, Int(value))
                    } else {
                        self.heartRateMax = Int(value)
                    }
                }
            }
        }
    }
    
    func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {
        // Handle workout events if needed
    }
}
