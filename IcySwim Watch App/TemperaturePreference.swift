//
//  TemperaturePreferences.swift
//  IcySwim Watch App
//
//  Manages temperature preferences for Ice Bath and Cold Shower modes
//

import Foundation

class TemperaturePreferences {
    static let shared = TemperaturePreferences()
    
    private let defaults = UserDefaults.standard
    private let iceBathKey = "lastIceBathTemperature"
    private let coldShowerKey = "lastColdShowerTemperature"
    
    private init() {}
    
    // Ice Bath temperature (default: 2°C)
    var lastIceBathTemperature: Double {
        get {
            let value = defaults.double(forKey: iceBathKey)
            return value == 0 ? 2.0 : value // Return default if never set
        }
        set {
            defaults.set(newValue, forKey: iceBathKey)
        }
    }
    
    // Cold Shower temperature (default: 15°C)
    var lastColdShowerTemperature: Double {
        get {
            let value = defaults.double(forKey: coldShowerKey)
            return value == 0 ? 15.0 : value // Return default if never set
        }
        set {
            defaults.set(newValue, forKey: coldShowerKey)
        }
    }
}
