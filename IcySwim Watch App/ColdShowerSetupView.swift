//
//  ColdShowerSetupView.swift
//  IcySwim Watch App
//
//  Setup screen for Cold Shower mode with temperature adjustment
//

import SwiftUI

struct ColdShowerSetupView: View {
    @State private var temperature: Double
    @State private var showTimer = false
    @Environment(\.dismiss) var dismiss
    
    init() {
        // Initialize with last saved temperature
        _temperature = State(initialValue: TemperaturePreferences.shared.lastColdShowerTemperature)
    }
    
    var body: some View {
        ZStack {
            // Background Image
            Image("watchBG")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack(spacing: 12) {
                Text("Cold Shower")
                    .font(.headline)
                
                HStack(spacing: 12) {
                    Button(action: {
                        if temperature > 0 {
                            temperature -= 1
                        }
                    }) {
                        Image(systemName: "minus.circle.fill")
                            .font(.title2)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    Text("\(Int(temperature))°C")
                        .font(.custom("Bebas Neue", size: 55))
                        .frame(minWidth: 100)
                    
                    Button(action: {
                        if temperature < 30 {
                            temperature += 1
                        }
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.horizontal)
                
                Button(action: {
                    // Save temperature before starting
                    TemperaturePreferences.shared.lastColdShowerTemperature = temperature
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
                .padding(.horizontal, 24)
                .offset(y: -10)
            }
            .padding()
        }
        .sheet(isPresented: $showTimer, onDismiss: {
            // When timer sheet is dismissed, also dismiss this setup view
            dismiss()
        }) {
            NavigationStack {
                TimerView(
                    mode: .coldShower,
                    waterTemp: temperature,
                    latitude: nil,
                    longitude: nil,
                    autoStart: true
                )
            }
        }
    }
}

#Preview {
    NavigationStack {
        ColdShowerSetupView()
    }
}
