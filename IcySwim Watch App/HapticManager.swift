//
//  HapticManager.swift
//  IcySwim Watch App
//
//  Manages haptic feedback patterns during cold exposure sessions
//  - Single buzz at 30 seconds
//  - Double buzz every minute thereafter
//

import WatchKit
import Foundation

class HapticManager {
    static let shared = HapticManager()
    
    private init() {}
    
    /// Single buzz for 30 seconds
    func playSingleBuzz() {
        WKInterfaceDevice.current().play(.notification)
    }
    
    /// Double buzz for every minute
    func playDoubleBuzz() {
        WKInterfaceDevice.current().play(.notification)
        
        // Delay for second buzz
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            WKInterfaceDevice.current().play(.notification)
        }
    }
}
