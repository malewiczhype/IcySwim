//
//  HealthDataManager.swift
//  IcySwim
//
//  Manager for reading additional health data from HealthKit
//

import Foundation
import HealthKit
import Combine

struct HealthMetrics {
    let restingHeartRate: Int?
    let age: Int?
    let vo2Max: Double?
    let heartRateVariability: Double? // HRV in milliseconds
    let biologicalSex: HKBiologicalSex?
    
    var hasAnyData: Bool {
        return restingHeartRate != nil || age != nil || vo2Max != nil || heartRateVariability != nil || biologicalSex != nil
    }
    
    var sexString: String? {
        guard let sex = biologicalSex else { return nil }
        switch sex {
        case .female:
            return "Female"
        case .male:
            return "Male"
        case .other:
            return "Other"
        case .notSet:
            return nil
        @unknown default:
            return nil
        }
    }
}

class HealthDataManager: ObservableObject {
    static let shared = HealthDataManager()
    
    private let healthStore = HKHealthStore()
    @Published var healthMetrics = HealthMetrics(restingHeartRate: nil, age: nil, vo2Max: nil, heartRateVariability: nil, biologicalSex: nil)
    
    private init() {
        // Don't request authorization immediately - wait until needed
        print("HealthDataManager initialized")
    }
    
    private func requestAuthorization(completion: @escaping (Bool) -> Void = { _ in }) {
        // Check if HealthKit is available
        guard HKHealthStore.isHealthDataAvailable() else {
            print("⚠️ HealthKit not available")
            completion(false)
            return
        }
        
        // Request read permission for additional health data
        let typesToRead: Set<HKObjectType> = [
            HKQuantityType.quantityType(forIdentifier: .restingHeartRate)!,
            HKQuantityType.quantityType(forIdentifier: .vo2Max)!,
            HKQuantityType.quantityType(forIdentifier: .heartRateVariabilitySDNN)!,
            HKCharacteristicType.characteristicType(forIdentifier: .dateOfBirth)!,
            HKCharacteristicType.characteristicType(forIdentifier: .biologicalSex)!
        ]
        
        healthStore.requestAuthorization(toShare: nil, read: typesToRead) { success, error in
            if let error = error {
                print("❌ HealthKit authorization for additional data failed: \(error.localizedDescription)")
                completion(false)
            } else if success {
                print("✅ HealthKit authorized for additional health data")
                completion(true)
            } else {
                print("⚠️ HealthKit authorization denied")
                completion(false)
            }
        }
    }
    
    func loadHealthMetrics() {
        // First check if HealthKit is available
        guard HKHealthStore.isHealthDataAvailable() else {
            print("⚠️ HealthKit not available on this device")
            return
        }
        
        // Request authorization first, then load data
        requestAuthorization { [weak self] success in
            if success {
                self?.actuallyLoadHealthMetrics()
            } else {
                print("⚠️ HealthKit authorization denied or failed")
            }
        }
    }
    
    private func actuallyLoadHealthMetrics() {
        let group = DispatchGroup()
        
        var restingHR: Int?
        var userAge: Int?
        var vo2MaxValue: Double?
        var hrvValue: Double?
        var userSex: HKBiologicalSex?
        
        // Load resting heart rate
        group.enter()
        loadRestingHeartRate { hr in
            restingHR = hr
            group.leave()
        }
        
        // Load age
        group.enter()
        loadAge { age in
            userAge = age
            group.leave()
        }
        
        // Load VO2 Max
        group.enter()
        loadVO2Max { vo2 in
            vo2MaxValue = vo2
            group.leave()
        }
        
        // Load HRV
        group.enter()
        loadHRV { hrv in
            hrvValue = hrv
            group.leave()
        }
        
        // Load biological sex
        group.enter()
        loadBiologicalSex { sex in
            userSex = sex
            group.leave()
        }
        
        group.notify(queue: .main) {
            self.healthMetrics = HealthMetrics(
                restingHeartRate: restingHR,
                age: userAge,
                vo2Max: vo2MaxValue,
                heartRateVariability: hrvValue,
                biologicalSex: userSex
            )
            print("✅ Health metrics updated - RHR: \(restingHR ?? 0), Age: \(userAge ?? 0), VO2: \(vo2MaxValue ?? 0), HRV: \(hrvValue ?? 0), Sex: \(userSex?.rawValue ?? 0)")
        }
    }
    
    private func loadRestingHeartRate(completion: @escaping (Int?) -> Void) {
        guard let restingHRType = HKQuantityType.quantityType(forIdentifier: .restingHeartRate) else {
            completion(nil)
            return
        }
        
        let predicate = HKQuery.predicateForSamples(
            withStart: Calendar.current.date(byAdding: .day, value: -30, to: Date()),
            end: Date(),
            options: .strictEndDate
        )
        
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        
        let query = HKSampleQuery(
            sampleType: restingHRType,
            predicate: predicate,
            limit: 10, // Get last 10 readings for averaging
            sortDescriptors: [sortDescriptor]
        ) { _, samples, error in
            
            guard let samples = samples as? [HKQuantitySample], !samples.isEmpty else {
                print("⚠️ No resting heart rate data found")
                completion(nil)
                return
            }
            
            let heartRateUnit = HKUnit.count().unitDivided(by: .minute())
            let restingHRValues = samples.map { $0.quantity.doubleValue(for: heartRateUnit) }
            let avgRestingHR = restingHRValues.reduce(0, +) / Double(restingHRValues.count)
            
            print("💓 Found \(samples.count) resting HR samples, average: \(Int(avgRestingHR))")
            completion(Int(avgRestingHR))
        }
        
        healthStore.execute(query)
    }
    
    private func loadAge(completion: @escaping (Int?) -> Void) {
        do {
            let birthdayComponents = try healthStore.dateOfBirthComponents()
            let calendar = Calendar.current
            let now = Date()
            
            if let birthday = calendar.date(from: birthdayComponents) {
                let ageComponents = calendar.dateComponents([.year], from: birthday, to: now)
                let age = ageComponents.year
                print("🎂 User age: \(age ?? 0)")
                completion(age)
            } else {
                completion(nil)
            }
        } catch {
            print("⚠️ Could not load date of birth: \(error)")
            completion(nil)
        }
    }
    
    private func loadVO2Max(completion: @escaping (Double?) -> Void) {
        guard let vo2MaxType = HKQuantityType.quantityType(forIdentifier: .vo2Max) else {
            completion(nil)
            return
        }
        
        let predicate = HKQuery.predicateForSamples(
            withStart: Calendar.current.date(byAdding: .month, value: -6, to: Date()),
            end: Date(),
            options: .strictEndDate
        )
        
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        
        let query = HKSampleQuery(
            sampleType: vo2MaxType,
            predicate: predicate,
            limit: 5, // Get last 5 readings for averaging
            sortDescriptors: [sortDescriptor]
        ) { _, samples, error in
            
            guard let samples = samples as? [HKQuantitySample], !samples.isEmpty else {
                print("⚠️ No VO2 Max data found")
                completion(nil)
                return
            }
            
            let vo2MaxUnit = HKUnit.literUnit(with: .milli).unitDivided(by: .gramUnit(with: .kilo)).unitDivided(by: .minute())
            let vo2MaxValues = samples.map { $0.quantity.doubleValue(for: vo2MaxUnit) }
            let avgVO2Max = vo2MaxValues.reduce(0, +) / Double(vo2MaxValues.count)
            
            print("🏃 Found \(samples.count) VO2 Max samples, average: \(avgVO2Max)")
            completion(avgVO2Max)
        }
        
        healthStore.execute(query)
    }
    
    private func loadHRV(completion: @escaping (Double?) -> Void) {
        guard let hrvType = HKQuantityType.quantityType(forIdentifier: .heartRateVariabilitySDNN) else {
            completion(nil)
            return
        }
        
        let predicate = HKQuery.predicateForSamples(
            withStart: Calendar.current.date(byAdding: .day, value: -30, to: Date()),
            end: Date(),
            options: .strictEndDate
        )
        
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        
        let query = HKSampleQuery(
            sampleType: hrvType,
            predicate: predicate,
            limit: 10, // Get last 10 readings for averaging
            sortDescriptors: [sortDescriptor]
        ) { _, samples, error in
            
            guard let samples = samples as? [HKQuantitySample], !samples.isEmpty else {
                print("⚠️ No HRV data found")
                completion(nil)
                return
            }
            
            let hrvUnit = HKUnit.secondUnit(with: .milli) // HRV is measured in milliseconds
            let hrvValues = samples.map { $0.quantity.doubleValue(for: hrvUnit) }
            let avgHRV = hrvValues.reduce(0, +) / Double(hrvValues.count)
            
            print("💓 Found \(samples.count) HRV samples, average: \(avgHRV)ms")
            completion(avgHRV)
        }
        
        healthStore.execute(query)
    }
    
    private func loadBiologicalSex(completion: @escaping (HKBiologicalSex?) -> Void) {
        do {
            let biologicalSex = try healthStore.biologicalSex()
            print("👤 User biological sex: \(biologicalSex.biologicalSex.rawValue)")
            completion(biologicalSex.biologicalSex)
        } catch {
            print("⚠️ Could not load biological sex: \(error)")
            completion(nil)
        }
    }
    
    // MARK: - Heart Rate Recovery for Cold Sessions
    
    /// Attempts to recover missing heart rate data from HealthKit for a cold session
    /// This is used when the watch was out of range during sync but data was saved to HealthKit
    func recoverHeartRateData(for session: ColdSession, completion: @escaping (ColdSession?) -> Void) {
        // Skip if session already has heart rate data
        if session.heartRateAvg != nil && session.heartRateSamples?.isEmpty == false {
            print("ℹ️ Session already has heart rate data, skipping recovery")
            completion(nil)
            return
        }
        
        print("🔍 Attempting to recover heart rate data for session from \(session.date)")
        
        guard HKHealthStore.isHealthDataAvailable() else {
            print("⚠️ HealthKit not available for heart rate recovery")
            completion(nil)
            return
        }
        
        // Request authorization for heart rate reading only - don't request workout type reading
        let typesToRead: Set<HKObjectType> = [
            HKQuantityType.quantityType(forIdentifier: .heartRate)!
        ]
        
        healthStore.requestAuthorization(toShare: nil, read: typesToRead) { [weak self] success, error in
            if let error = error {
                print("❌ HealthKit authorization failed for heart rate recovery: \(error.localizedDescription)")
                completion(nil)
                return
            }
            
            if success {
                self?.queryHeartRateForSession(session: session, completion: completion)
            } else {
                print("❌ HealthKit authorization denied for heart rate recovery")
                completion(nil)
            }
        }
    }
    
    private func queryHeartRateForSession(session: ColdSession, completion: @escaping (ColdSession?) -> Void) {
        guard let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate) else {
            completion(nil)
            return
        }
        
        // Create a time window around the session
        // Look for heart rate data from 1 minute before session start to session end + 1 minute
        let sessionStart = session.date
        let sessionEnd = session.date.addingTimeInterval(session.duration)
        let queryStart = sessionStart.addingTimeInterval(-60) // 1 minute before
        let queryEnd = sessionEnd.addingTimeInterval(60) // 1 minute after
        
        let predicate = HKQuery.predicateForSamples(
            withStart: queryStart,
            end: queryEnd,
            options: .strictStartDate
        )
        
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)
        
        let query = HKSampleQuery(
            sampleType: heartRateType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: [sortDescriptor]
        ) { _, samples, error in
            
            if let error = error {
                print("❌ Failed to query heart rate: \(error.localizedDescription)")
                completion(nil)
                return
            }
            
            guard let samples = samples as? [HKQuantitySample], !samples.isEmpty else {
                print("⚠️ No heart rate data found for session time period")
                completion(nil)
                return
            }
            
            print("💓 Found \(samples.count) heart rate samples for recovery")
            
            // Filter samples to only those that likely belong to our workout
            // Look for samples from our app or during a workout of similar type
            let filteredSamples = self.filterRelevantHeartRateSamples(samples, for: session)
            
            if filteredSamples.isEmpty {
                print("⚠️ No relevant heart rate samples found after filtering")
                completion(nil)
                return
            }
            
            print("✅ Using \(filteredSamples.count) filtered heart rate samples")
            
            // Convert to our format
            let heartRateUnit = HKUnit.count().unitDivided(by: .minute())
            let hrValues = filteredSamples.map { $0.quantity.doubleValue(for: heartRateUnit) }
            
            // Calculate statistics
            let hrMin = Int(hrValues.min() ?? 0)
            let hrMax = Int(hrValues.max() ?? 0)
            let hrAvg = Int(hrValues.reduce(0, +) / Double(hrValues.count))
            
            // Create heart rate samples with timestamps relative to session start
            let hrSamples = filteredSamples.map { sample in
                let timestamp = sample.startDate.timeIntervalSince(sessionStart)
                let bpm = Int(sample.quantity.doubleValue(for: heartRateUnit))
                return HeartRateSample(timestamp: timestamp, bpm: bpm)
            }
            
            // Create updated session with recovered heart rate data
            var updatedSession = session
            updatedSession.heartRateMin = hrMin
            updatedSession.heartRateAvg = hrAvg
            updatedSession.heartRateMax = hrMax
            updatedSession.heartRateSamples = hrSamples
            
            print("📊 Recovered HR data - Min: \(hrMin), Avg: \(hrAvg), Max: \(hrMax), Samples: \(hrSamples.count)")
            
            DispatchQueue.main.async {
                completion(updatedSession)
            }
        }
        
        healthStore.execute(query)
    }
    
    private func filterRelevantHeartRateSamples(_ samples: [HKQuantitySample], for session: ColdSession) -> [HKQuantitySample] {
        let heartRateUnit = HKUnit.count().unitDivided(by: .minute())
        
        // Filter out obviously erroneous readings (too high/low for exercise)
        let validSamples = samples.filter { sample in
            let hr = sample.quantity.doubleValue(for: heartRateUnit)
            return hr >= 40 && hr <= 220 // Reasonable heart rate range for cold exposure
        }
        
        // Look for samples that came from a workout (preferred) or have metadata indicating exercise
        let workoutSamples = validSamples.filter { sample in
            // Check if sample has workout metadata
            if let metadata = sample.metadata {
                // Look for workout-related metadata keys
                return metadata.keys.contains { key in
                    key.localizedCaseInsensitiveContains("workout") ||
                    key.localizedCaseInsensitiveContains("exercise") ||
                    key.localizedCaseInsensitiveContains("session")
                }
            }
            return false
        }
        
        // If we found workout-related samples, use those. Otherwise, use all valid samples
        let finalSamples = workoutSamples.isEmpty ? validSamples : workoutSamples
        
        // Additional filtering: remove samples that are clearly outliers
        // (e.g., sudden spikes that don't make sense in cold exposure context)
        guard finalSamples.count > 3 else { return finalSamples }
        
        let hrValues = finalSamples.map { $0.quantity.doubleValue(for: heartRateUnit) }
        let mean = hrValues.reduce(0, +) / Double(hrValues.count)
        let stdDev = sqrt(hrValues.map { pow($0 - mean, 2) }.reduce(0, +) / Double(hrValues.count))
        
        // Remove samples that are more than 3 standard deviations from the mean
        let filteredFinalSamples = finalSamples.filter { sample in
            let hr = sample.quantity.doubleValue(for: heartRateUnit)
            return abs(hr - mean) <= (3 * stdDev)
        }
        
        return filteredFinalSamples.isEmpty ? finalSamples : filteredFinalSamples
    }
    
    /// Batch recover heart rate data for multiple sessions that are missing HR data
    func recoverHeartRateDataForSessionsMissingHR(sessions: [ColdSession], completion: @escaping ([ColdSession]) -> Void) {
        let sessionsNeedingRecovery = sessions.filter { session in
            return session.heartRateAvg == nil || session.heartRateSamples?.isEmpty != false
        }
        
        guard !sessionsNeedingRecovery.isEmpty else {
            print("ℹ️ No sessions need heart rate recovery")
            completion([])
            return
        }
        
        print("🔄 Starting batch heart rate recovery for \(sessionsNeedingRecovery.count) sessions")
        
        var recoveredSessions: [ColdSession] = []
        let group = DispatchGroup()
        
        for session in sessionsNeedingRecovery {
            group.enter()
            recoverHeartRateData(for: session) { recoveredSession in
                if let recovered = recoveredSession {
                    recoveredSessions.append(recovered)
                }
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            print("✅ Batch recovery completed. Recovered HR data for \(recoveredSessions.count) sessions")
            completion(recoveredSessions)
        }
    }
}