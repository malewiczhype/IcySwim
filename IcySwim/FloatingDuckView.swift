//
//  FloatingDuckView.swift
//  IcySwim
//
//  Delightful floating duck with motion tracking
//  Ready for all the useless delightful features you can dream up!
//

import SwiftUI
import CoreMotion
import Combine

// MARK: - Duck Motion Manager

class DuckMotionManager: ObservableObject {
    private var motionManager: CMMotionManager?
    @Published var rotation: Double = 0.0
    @Published var xOffset: CGFloat = 0.0
    
    private let maxRotation: Double = 3.0
    private let maxOffset: CGFloat = 50.0
    private let driftSpeed: CGFloat = 0.007
    
    private var isActive = false
    
    init() {
        // Lazy initialization - only create when needed
    }
    
    func startMotionUpdates() {
        guard !isActive else { return }
        
        if motionManager == nil {
            motionManager = CMMotionManager()
        }
        
        guard let motionManager = motionManager,
              motionManager.isDeviceMotionAvailable else {
            print("⚠️ Device motion not available")
            return
        }
        
        isActive = true
        motionManager.deviceMotionUpdateInterval = 1.0 / 60.0
        
        DispatchQueue.main.async {
            motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, error in
                guard let motion = motion, let self = self else { return }
                
                let roll = motion.attitude.roll
                let targetRotation = max(-self.maxRotation, min(self.maxRotation, roll * 30))
                
                self.rotation = self.rotation * 0.9 + targetRotation * 0.1
                
                let targetOffset = (self.rotation / self.maxRotation) * self.maxOffset
                self.xOffset += (targetOffset - self.xOffset) * self.driftSpeed
            }
            
            print("🦆 Duck motion started")
        }
    }
    
    func stopMotionUpdates() {
        guard isActive else { return }
        
        motionManager?.stopDeviceMotionUpdates()
        isActive = false
        print("🦆 Duck motion stopped")
    }
    
    deinit {
        stopMotionUpdates()
        motionManager = nil
    }
}

// MARK: - Floating Duck View

struct FloatingDuckView: View {
    @ObservedObject var motionManager: DuckMotionManager
    
    var body: some View {
        VStack {
            Image("Duck")
                .resizable()
                .frame(width: 42, height: 44)
                .scaleEffect(x: motionManager.rotation > 0 ? -1 : 1, y: 1)
                .rotationEffect(.degrees(motionManager.rotation))
                .offset(x: motionManager.xOffset, y: 0)
                .allowsHitTesting(false)
            
            Spacer()
        }
        .padding(.top, 87) // Moved up 4px (from 91 to 87)
        .zIndex(999)
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color.blue.ignoresSafeArea()
        
        FloatingDuckView(motionManager: DuckMotionManager())
            .onAppear {
                let manager = DuckMotionManager()
                manager.startMotionUpdates()
            }
    }
}
