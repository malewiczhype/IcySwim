//
//  ExploreColdView.swift
//  IcySwim
//
//  Explore view for cold exposure content, tips, and resources
//

import SwiftUI
import MapKit

// MARK: - Cold Spot Model
struct ColdSpot: Identifiable {
    let id = UUID()
    let name: String
    let coordinate: CLLocationCoordinate2D
    var isUnlocked: Bool = false
}

// MARK: - Cold Spots Data
extension ColdSpot {
    static let famousSpots: [ColdSpot] = [
        ColdSpot(name: "Rambergstranda", coordinate: CLLocationCoordinate2D(latitude: 68.095611, longitude: 13.240833)),
        ColdSpot(name: "Glacier Lagoon", coordinate: CLLocationCoordinate2D(latitude: 64.062083, longitude: -16.240472)),
        ColdSpot(name: "Klif Orłowski", coordinate: CLLocationCoordinate2D(latitude: 54.484556, longitude: 18.568861)),
        ColdSpot(name: "Wim Hof Waterfall", coordinate: CLLocationCoordinate2D(latitude: 50.803667, longitude: 15.668417)),
        ColdSpot(name: "Forty Foot Pool", coordinate: CLLocationCoordinate2D(latitude: 53.289556, longitude: -6.113583)),
        ColdSpot(name: "Lago Di Braies", coordinate: CLLocationCoordinate2D(latitude: 46.694417, longitude: 12.085444)),
        ColdSpot(name: "Katsura River", coordinate: CLLocationCoordinate2D(latitude: 35.012222, longitude: 135.675139)),
        ColdSpot(name: "Cold Lake", coordinate: CLLocationCoordinate2D(latitude: 54.483528, longitude: -110.186444)),
        ColdSpot(name: "Taggart Lake", coordinate: CLLocationCoordinate2D(latitude: 43.704139, longitude: -110.755250)),
        ColdSpot(name: "Lake Superior", coordinate: CLLocationCoordinate2D(latitude: 46.861528, longitude: -91.099528)),
        ColdSpot(name: "Lake Joutolampi", coordinate: CLLocationCoordinate2D(latitude: 66.697028, longitude: 25.711694)),
        ColdSpot(name: "Akchour Waterfalls", coordinate: CLLocationCoordinate2D(latitude: 35.239333, longitude: -5.177333)),
        ColdSpot(name: "Lake Wakatipu", coordinate: CLLocationCoordinate2D(latitude: -45.059306, longitude: 168.666556))
    ]
}

struct ExploreColdView: View {
    let navigateBack: () -> Void
    
    @StateObject private var store = SessionStore.shared
    @StateObject private var profileManager = UserProfileManager.shared
    
    @State private var cameraPosition: MapCameraPosition = .camera(
        MapCamera(
            centerCoordinate: CLLocationCoordinate2D(latitude: 20, longitude: 0),
            distance: 20_000_000, // Start zoomed out to show globe
            heading: 0,
            pitch: 0
        )
    )
    
    @State private var unlockedSpots: [ColdSpot] = []
    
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
                VStack(spacing: 0) {
                    // Map at the top (square, ignoring safe area)
                    GeometryReader { geometry in
                        Map(position: $cameraPosition) {
                            ForEach(unlockedSpots) { spot in
                                Annotation("", coordinate: spot.coordinate) {
                                    DuckAnnotationView(
                                        spotName: spot.name,
                                        isUnlocked: spot.isUnlocked,
                                        profileImage: profileManager.profile.profileImage
                                    )
                                }
                            }
                        }
                        .mapStyle(.standard(elevation: .realistic))
                        .frame(width: geometry.size.width, height: geometry.size.width)
                    }
                    .frame(height: UIScreen.main.bounds.width)
                    .edgesIgnoringSafeArea(.top)
                    
                    // Content below map
                    VStack(spacing: 24) {
                        // Spacer
                        Color.clear
                            .frame(height: 20)
                        
                        // Section title
                        HStack {
                            Text("Famous Cold Spots")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.white)
                            Spacer()
                        }
                        .padding(.horizontal)
                        
                        // Stats
                        HStack(spacing: 12) {
                            VStack(spacing: 4) {
                                Text("\(unlockedSpots.filter(\.isUnlocked).count)")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(.cyan)
                                
                                Text("Unlocked")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Divider()
                                .frame(height: 40)
                            
                            VStack(spacing: 4) {
                                Text("\(ColdSpot.famousSpots.count)")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                
                                Text("Total Spots")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(red: 8/255, green: 31/255, blue: 44/255).opacity(0.3))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color(red: 8/255, green: 31/255, blue: 44/255), lineWidth: 1)
                                )
                        )
                        .padding(.horizontal)
                        
                        // Placeholder for future content
                        VStack(spacing: 16) {
                            Text("Visit famous cold plunge locations around the world and unlock them by completing sessions within 3km!")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                        .padding(.top, 20)
                        
                        Spacer()
                    }
                    .padding(.bottom, 100)
                }
            }
            .ignoresSafeArea(edges: .top)
        }
        .overlay(alignment: .topLeading) {
            // Back button overlay (with higher z-index to be above map)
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
            .zIndex(1000)
        }
        .preferredColorScheme(.dark)
        .onAppear {
            checkUnlockedSpots()
        }
    }
    
    // MARK: - Check Unlocked Spots
    private func checkUnlockedSpots() {
        var updatedSpots: [ColdSpot] = []
        
        for var spot in ColdSpot.famousSpots {
            // Check if any user session was within 3km of this spot
            let isUnlocked = store.sessions.contains { session in
                guard let lat = session.latitude, let lon = session.longitude else {
                    return false
                }
                
                let sessionLocation = CLLocation(latitude: lat, longitude: lon)
                let spotLocation = CLLocation(latitude: spot.coordinate.latitude, longitude: spot.coordinate.longitude)
                let distance = sessionLocation.distance(from: spotLocation) // meters
                
                return distance <= 3000 // 3km = 3000 meters
            }
            
            spot.isUnlocked = isUnlocked
            updatedSpots.append(spot)
        }
        
        unlockedSpots = updatedSpots
    }
}

// MARK: - Duck Annotation View
struct DuckAnnotationView: View {
    let spotName: String
    let isUnlocked: Bool
    let profileImage: UIImage?
    
    var body: some View {
        VStack(spacing: 4) {
            if isUnlocked, let image = profileImage {
                // Show user's profile photo for unlocked spots
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
            } else {
                // Show duck for locked spots
                Image("Duck")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 32, height: 32)
                    .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
            }
            
            // Location name
            HStack(spacing: 4) {
                if isUnlocked {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption2)
                        .foregroundColor(.white)
                }
                
                Text(spotName)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(
                Capsule()
                    .fill(Color.black.opacity(0.7))
            )
            .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
        }
    }
}

#Preview {
    ExploreColdView(navigateBack: {})
}
