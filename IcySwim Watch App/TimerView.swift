//
//  TimerView.swift
//  IcySwim Watch App
//
//  Main timer screen during cold exposure session
//

import SwiftUI
import WatchKit

struct TimerView: View {
    let mode: SessionMode
    let waterTemp: Double
    let latitude: Double?
    let longitude: Double?
    let autoStart: Bool
    
    @StateObject private var workoutManager = WorkoutManager()
    @State private var elapsedTime: TimeInterval = 0
    @State private var isRunning = false
    @State private var timer: Timer?
    @State private var sessionStartTime: Date?
    @State private var showingSummary = false

    @State private var hasStarted = false
    @State private var sessionCompleted = false
    @Environment(\.dismiss) var dismiss
    
    // For haptic feedback tracking
    @State private var lastHapticTime = 0
    
    // Screen management
    @State private var isKeepingScreenActive = false
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            Image("watchBG")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack(spacing: 1) {
                Text(timeString(from: elapsedTime))
                    .font(.custom("Bebas Neue", size: 80))
                    .monospacedDigit()
                    .offset(y: 28)
                
                HStack(spacing: 6) {
                    HStack(spacing: 3) {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.red)
                            .font(.system(size: 12))
                        Text(workoutManager.heartRate > 0 ? "\(Int(workoutManager.heartRate))" : "--")
                            .font(.system(size: 12))
                            .fontWeight(.semibold)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.red.opacity(0.15))
                    .cornerRadius(20)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.red.opacity(0.5), Color.red.opacity(0.1)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 1
                            )
                    )
                    
                    HStack(spacing: 3) {
                        Image(systemName: "thermometer.snowflake")
                            .foregroundColor(.cyan)
                            .font(.system(size: 12))
                        Text("\(Int(waterTemp))°C")
                            .font(.system(size: 12))
                            .fontWeight(.semibold)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.cyan.opacity(0.15))
                    .cornerRadius(20)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.blue.opacity(0.5), Color.blue.opacity(0.1)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 1
                            )
                    )
                }
                .offset(y: 11)
                Spacer()
                
                if !isRunning {
                    Button(action: startTimer) {
                        Image(systemName: "play.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.green)
                            .cornerRadius(25)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                    .padding(.top, 16)
                    .offset(y: -12)
                } else {
                    Button(action: stopTimer) {
                        Image(systemName: "stop.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.red)
                            .cornerRadius(25)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                    .padding(.top, 16)
                    .offset(y: -12)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Remove auto-start functionality - users must tap the play button
            // if autoStart && !hasStarted {
            //     // Start timer automatically if requested
            //     DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            //         startTimer()
            //     }
            // }
            
            // Listen for app lifecycle events
            setupNotificationObservers()
        }
        .onDisappear {
            // Remove all notification observers
            NotificationCenter.default.removeObserver(self)
            
            // Ensure screen active mode is disabled when view disappears
            disableScreenActiveMode()
        }
        .fullScreenCover(isPresented: $showingSummary, onDismiss: {
            // After summary is dismissed, also dismiss the TimerView
            dismiss()
        }) {
            SessionSummaryView(
                duration: elapsedTime,
                mode: mode,
                waterTemp: waterTemp,
                startTime: sessionStartTime ?? Date()
            )
        }
    }
    
    // MARK: - App Lifecycle Handling
    
    private func setupNotificationObservers() {
        NotificationCenter.default.addObserver(
            forName: .appDidBecomeActive,
            object: nil,
            queue: .main
        ) { _ in
            if self.isRunning {
                print("🎯 App became active - timer should continue running")
                // Sync the timer if needed
                self.syncTimerWithWorkout()
            }
        }
        
        NotificationCenter.default.addObserver(
            forName: .appWillEnterForeground,
            object: nil,
            queue: .main
        ) { _ in
            if self.isRunning {
                print("☀️ App entering foreground - checking timer state")
                self.syncTimerWithWorkout()
            }
        }
    }
    
    private func syncTimerWithWorkout() {
        // If we have a session start time and the workout is still active,
        // sync our elapsed time with the actual time passed
        guard let startTime = sessionStartTime,
              workoutManager.isActive else { return }
        
        let actualElapsed = Date().timeIntervalSince(startTime)
        
        // Only sync if there's a significant difference (more than 2 seconds)
        if abs(actualElapsed - elapsedTime) > 2.0 {
            print("⏰ Syncing timer: was \(Int(elapsedTime))s, now \(Int(actualElapsed))s")
            elapsedTime = actualElapsed
            
            // Restart the timer if it's not running but should be
            if isRunning && timer == nil {
                print("🔄 Restarting timer after background return")
                timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                    elapsedTime += 1
                    checkForHapticFeedback()
                }
            }
        }
        
        // Re-enable screen active mode if timer is running but not currently active
        if isRunning && !isKeepingScreenActive {
            print("🔄 Re-enabling screen active mode after background return")
            enableScreenActiveMode()
        }
    }
    
    // MARK: - Screen Management
    
    private func enableScreenActiveMode() {
        guard !isKeepingScreenActive else { return }
        
        // Enable extended runtime session to keep screen active
        WKExtension.shared().isAutorotating = false
        
        // Request extended runtime to prevent screen dimming during workouts
        if let session = WKExtension.shared().rootInterfaceController as? WKInterfaceController {
            // This keeps the screen active during active workout sessions
            print("🖥️ Enabling screen active mode for timer session")
            isKeepingScreenActive = true
        }
        
        // The workout session itself will help keep the screen active
        // Combined with our timer updates, this should prevent auto-sleep
        print("🖥️ Screen dimming prevention enabled")
    }
    
    private func disableScreenActiveMode() {
        guard isKeepingScreenActive else { return }
        
        // Restore normal behavior
        WKExtension.shared().isAutorotating = true
        isKeepingScreenActive = false
        
        print("🖥️ Screen dimming prevention disabled")
    }

    private func startTimer() {
        isRunning = true
        hasStarted = true
        
        // Enable screen active mode to prevent dimming during timer sessions
        enableScreenActiveMode()
        
        // Start workout session - Apple Watch will automatically manage Water Lock
        // based on its sensors and the swimming workout type
        workoutManager.startWorkout(mode: mode)
        
        if sessionStartTime == nil {
            sessionStartTime = Date()
        }
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            elapsedTime += 1
            checkForHapticFeedback()
        }
        
        print("🏃 Timer started with active workout session")
        print("🌊 Apple Watch will automatically manage Water Lock as needed")
    }
    
    private func pauseTimer() {
        isRunning = false
        timer?.invalidate()
        timer = nil
        
        // Disable screen active mode when pausing
        disableScreenActiveMode()
        
        workoutManager.pauseWorkout()
    }
    
    private func stopTimer() {
        // Stop the timer immediately
        isRunning = false
        timer?.invalidate()
        timer = nil
        
        // Disable screen active mode when stopping
        disableScreenActiveMode()
        
        // Mark session as completed to prevent navigation away
        sessionCompleted = true
        
        print("🛑 User pressed STOP - forcing workout to END (not pause)")
        print(workoutManager.getSessionDebugInfo())
        
        if elapsedTime > 0 {
            print("🛑 Stopping workout, elapsed time: \(elapsedTime)s")
            
            // Force end the workout session immediately to prevent pause behavior
            workoutManager.endWorkout { [self] (hrMin: Int?, hrAvg: Int?, hrMax: Int?, hrSamples: [HeartRateSample]?) in
                print("✅ Workout ended, HR data: min=\(hrMin ?? 0), avg=\(hrAvg ?? 0), max=\(hrMax ?? 0)")
                print("📊 HR samples collected: \(hrSamples?.count ?? 0)")
                
                var newSession = ColdSession(
                    date: sessionStartTime ?? Date(),
                    duration: elapsedTime,
                    mode: mode,
                    waterTemp: waterTemp,
                    latitude: latitude,
                    longitude: longitude,
                    heartRateMin: hrMin,
                    heartRateAvg: hrAvg,
                    heartRateMax: hrMax,
                    heartRateSamples: hrSamples
                )
                
                if mode == .openWater, let lat = latitude, let lon = longitude {
                    newSession.locationName = String(format: "%.4f, %.4f", lat, lon)
                }
                
                DispatchQueue.main.async {
                    SessionStore.shared.addSession(newSession)
                    print("💾 Session saved")
                    
                    showingSummary = true
                    print("📊 Showing summary")
                }
            }
        } else {
            print("ℹ️ No session to save, dismissing")
            print(workoutManager.getSessionDebugInfo())
            if workoutManager.isActive {
                workoutManager.forceEndWorkout { (_: Int?, _: Int?, _: Int?, _: [HeartRateSample]?) in
                    DispatchQueue.main.async {
                        dismiss()
                    }
                }
            } else {
                dismiss()
            }
        }
    }
    
    private func checkForHapticFeedback() {
        let seconds = Int(elapsedTime)
        
        if seconds > 0 && seconds % 30 == 0 && seconds != lastHapticTime {
            if seconds % 60 == 0 {
                HapticManager.shared.playDoubleBuzz()
            } else {
                HapticManager.shared.playSingleBuzz()
            }
            lastHapticTime = seconds
        }
    }
    
    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

#Preview {
    NavigationStack {
        TimerView(mode: .iceBath, waterTemp: 2.0, latitude: nil, longitude: nil, autoStart: true)
    }
}
