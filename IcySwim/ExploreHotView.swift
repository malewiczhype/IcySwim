//
//  ExploreHotView.swift
//  IcySwim
//
//  Explore view for heat exposure content, tips, and resources
//

import SwiftUI

struct ExploreHotView: View {
    let navigateBack: () -> Void
    
    var body: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 11/255, green: 41/255, blue: 55/255), // #0B2937
                    Color(red: 3/255, green: 11/255, blue: 18/255)   // #030B12
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Content
            ScrollView {
                VStack(spacing: 24) {
                    // Spacer for top area
                    Color.clear
                        .frame(height: 120)
                    
                    // Placeholder content
                    VStack(spacing: 16) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.orange)
                        
                        Text("Coming Soon")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        
                        Text("Discover the benefits of heat exposure, sauna protocols, and safety tips")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    .padding(.top, 60)
                    
                    Spacer()
                }
            }
        }
        .overlay(alignment: .topLeading) {
            // Back button overlay
            Button(action: navigateBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                    .frame(width: 36, height: 36)
                    .background(
                        Circle()
                            .fill(.ultraThinMaterial)
                    )
                    .overlay(
                        Image("buttonBG")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 36, height: 36)
                            .clipShape(Circle())
                            .blendMode(.overlay)
                            .allowsHitTesting(false)
                    )
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.leading, 16)
            .padding(.top, 60)
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ExploreHotView(navigateBack: {})
}
