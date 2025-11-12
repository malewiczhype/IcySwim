//
//  IcySwimApp.swift
//  IcySwim Watch App
//
//  Created by Michal Malewicz on 08/10/2025.
//

import SwiftUI
import WatchKit

@main
struct ColdExposureTrackerApp: App {
    @WKApplicationDelegateAdaptor(WatchAppDelegate.self) var delegate
    
    var body: some Scene {
        WindowGroup {
            ModeSelectionView()
        }
    }
}


