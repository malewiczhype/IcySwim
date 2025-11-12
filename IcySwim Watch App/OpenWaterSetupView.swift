//
//  OpenWaterSetupView.swift
//  IcySwim Watch App
//
//  Setup screen for Open Water mode with live location and weather data
//

import SwiftUI
import CoreLocation

struct OpenWaterSetupView: View {
    @State private var locationManager: LocationManager?
    @State private var waterData: WaterData?
    @State private var currentLocation: CLLocation?
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showTimer = false
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            // Background Image
            Image("watchBG")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    
                    if isLoading {
                        VStack(spacing: 12) {
                            Spacer()
                                .frame(height: 30)
                            Image("OpenWater")
                                .resizable()
                                .frame(width: 40, height: 40)
                                .foregroundStyle(.white)
                                .rotationEffect(.degrees(isLoading ? 360 : 0))
                                .animation(.linear(duration: 2).repeatForever(autoreverses: false), value: isLoading)
                            
                            Text("Finding you...")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding()
                    } else if let error = errorMessage {
                        VStack {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 30))
                                .foregroundColor(.orange)
                            
                            ScrollView {
                                Text(error)
                                    .font(.caption2)
                                    .multilineTextAlignment(.center)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal)
                            }
                            .frame(height: 80)
                            
                            Button("Try Again") {
                                fetchData()
                            }
                            .font(.caption)
                            .padding(.top, 5)
                        }
                    } else if let data = waterData {
                        // Show fetched data - simplified layout
                        VStack(spacing: 24) {
                            Spacer()
                                .frame(height: 16)
                            // Temperature display
                            HStack(spacing: 40) {
                                VStack(spacing: 4) {
                                    Text("\(Int(data.waterTemp))°")
                                        .font(.custom("Bebas Neue", size: 52))
                                        .foregroundColor(.white)
                                    
                                    Text("Water")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .offset(y: -12)
                                }
                                
                                if let airTemp = data.airTemp {
                                    VStack(spacing: 4) {
                                        Text("\(Int(airTemp))°")
                                            .font(.custom("Bebas Neue", size: 52))
                                            .foregroundColor(.white)
                                        
                                        Text("Air")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                            .offset(y: -12)
                                    }
                                }
                            }
                            
                            Button(action: {
                                showTimer = true
                            }) {
                                Text("Start")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 40)
                                    .padding()
                                    .background(Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(70)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .padding(.horizontal, 16)
                        }
                        
                    } else {
                        VStack {
                            Spacer()
                                .frame(height: 60)
                            
                            Text("Get location at the water's edge for best accuracy")
                                .font(.caption2)
                                .multilineTextAlignment(.center)
                                .foregroundColor(.secondary)
                                .padding(.horizontal)
                                .padding(.bottom, 20)
                            
                            Button("Find me!") {
                                fetchData()
                            }
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .frame(height: 40)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(70)
                            .buttonStyle(PlainButtonStyle())
                            .padding(.horizontal, 24)
                        }
                    }
                }
                .padding()
            }
        }
        .fullScreenCover(isPresented: $showTimer, onDismiss: {
            // When timer sheet is dismissed, also dismiss this setup view
            dismiss()
        }) {
            if let data = waterData {
                TimerView(
                    mode: .openWater,
                    waterTemp: data.waterTemp,
                    latitude: currentLocation?.coordinate.latitude,
                    longitude: currentLocation?.coordinate.longitude,
                    autoStart: true
                )
            }
        }
    }
    
    private func fetchData() {
        // Initialize location manager only when needed
        if locationManager == nil {
            locationManager = LocationManager()
        }
        
        guard let manager = locationManager else { return }
        
        isLoading = true
        errorMessage = nil
        
        // Request location
        manager.requestLocation()
        
        // Wait for location update (longer timeout for watch GPS)
        DispatchQueue.main.asyncAfter(deadline: .now() + 10.0) {
            guard let location = manager.location else {
                if let error = manager.error {
                    errorMessage = "Location error: \(error)"
                } else if manager.authorizationStatus == .denied {
                    errorMessage = "Location access denied. Enable in iPhone Settings > Privacy > Location Services > IcySwim"
                } else if manager.authorizationStatus == .notDetermined {
                    errorMessage = "Location permission not granted. Please allow location access."
                } else {
                    errorMessage = "Unable to get GPS signal. Make sure you're outside with clear sky view. Auth status: \(manager.authorizationStatus.rawValue)"
                }
                isLoading = false
                return
            }
            
            // Store location for passing to TimerView
            self.currentLocation = location
            
            // Fetch water data from Stormglass
            Task {
                do {
                    let data = try await StormglassService.shared.fetchWaterData(
                        latitude: location.coordinate.latitude,
                        longitude: location.coordinate.longitude
                    )
                    
                    await MainActor.run {
                        self.waterData = data
                        self.isLoading = false
                    }
                } catch {
                    await MainActor.run {
                        self.errorMessage = "Error: \(error.localizedDescription)"
                        self.isLoading = false
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        OpenWaterSetupView()
    }
}
