//
//  ModeSelectionView.swift
//  IcySwim Watch App
//
//  Main screen for selecting Ice Bath, Cold Shower, or Open Water mode
//

import SwiftUI

struct ModeSelectionView: View {
    @State private var showIceBath = false
    @State private var showColdShower = false
    @State private var showOpenWater = false
    @State private var randomBlurb: String = ""
    
    // Random motivational blurbs
    private let blurbs = [
        "Stay Cold",
        "Mmm cold...",
        "You can do it!",
        "Cold is truth",
        "Duck cold!",
        "Chill out!",
        "Cold as duck",
        "Stay cool",
        "Ice Ice Baby!",
        "Time to chill"
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background Image
                Image("watchBG")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Top bar with motivational blurb
                    HStack {
                        Text(randomBlurb)
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.9))
                        
                        Spacer()
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 11)
                    
                    // Top row: Ice Bath and Cold Shower (circular buttons)
                    HStack(spacing: 8) {
                        // Ice Bath Button - Circular
                        Button(action: {
                            showIceBath = true
                        }) {
                            Image("IceBath")
                                .resizable()
                                .frame(width: 48, height: 48)
                                .foregroundStyle(.white)
                                .frame(width: 80, height: 80)
                                .background(
                                    ZStack {
                                        Circle()
                                            .glassEffect(.regular)
                                        
                                        Image("buttonBG")
                                            .resizable()
                                            .scaledToFill()
                                            .blendMode(.softLight)
                                            .clipShape(Circle())
                                            .allowsHitTesting(false)
                                    }
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        // Cold Shower Button - Circular
                        Button(action: {
                            showColdShower = true
                        }) {
                            Image("Shower")
                                .resizable()
                                .frame(width: 48, height: 48)
                                .foregroundStyle(.white)
                                .frame(width: 80, height: 80)
                                .background(
                                    ZStack {
                                        Circle()
                                            .glassEffect(.regular)
                                        
                                        Image("buttonBG")
                                            .resizable()
                                            .scaledToFill()
                                            .blendMode(.softLight)
                                            .clipShape(Circle())
                                            .allowsHitTesting(false)
                                    }
                                )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal, 8)
                    .offset(y: 20)
                    
                    
                    // Open Water Button - Pill shaped
                    Button(action: {
                        showOpenWater = true
                    }) {
                        HStack(spacing: 8) {
                            Image("OpenWater")
                                .resizable()
                                .frame(width: 32, height: 32)
                            
                            Text("Open Water")
                                .font(.custom("Bebas Neue", size: 20))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            ZStack {
                                RoundedRectangle(cornerRadius: 255, style: .continuous)
                                    .glassEffect(.regular)
                                
                                Image("buttonBG")
                                    .resizable()
                                    .scaledToFill()
                                    .blendMode(.softLight)
                                    .clipShape(RoundedRectangle(cornerRadius: 255, style: .continuous))
                                    .allowsHitTesting(false)
                            }
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                    .padding(.top, 48)
                    
                    Spacer()
                }
            }
            .sheet(isPresented: $showIceBath) {
                IceBathSetupView()
            }
            .sheet(isPresented: $showColdShower) {
                ColdShowerSetupView()
            }
            .sheet(isPresented: $showOpenWater) {
                OpenWaterSetupView()
            }
        }
        .onAppear {
            // Pick a random blurb when view appears
            randomBlurb = blurbs.randomElement() ?? "Stay Cold"
        }
    }
}

#Preview {
    ModeSelectionView()
}
