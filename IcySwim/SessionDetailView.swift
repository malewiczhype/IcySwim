//
//  SessionDetailView.swift
//  IcySwim
//
//  Detailed view with map for Open Water sessions
//

import SwiftUI
import Combine
import MapKit

struct SessionDetailView: View {
    let session: ColdSession
    @Environment(\.dismiss) var dismiss
    @StateObject private var store = SessionStore.shared
    @StateObject private var profileManager = UserProfileManager.shared
    @StateObject private var healthDataManager = HealthDataManager.shared
    @State private var showingDeleteAlert = false
    @State private var region: MKCoordinateRegion
    @State private var isRecoveringHeartRate = false
    @State private var recoveredSession: ColdSession?
    
    init(session: ColdSession) {
        self.session = session
        
        // Initialize map region
        if let lat = session.latitude, let lon = session.longitude {
            _region = State(initialValue: MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: lat, longitude: lon),
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01) // More zoomed out to show city area
            ))
        } else {
            _region = State(initialValue: MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 0, longitude: 0),
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01) // More zoomed out to show city area
            ))
        }
    }
    
    private var currentSession: ColdSession {
        return recoveredSession ?? session
    }
    
    private var needsHeartRateRecovery: Bool {
        let current = currentSession
        return current.heartRateAvg == nil || current.heartRateSamples?.isEmpty != false
    }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                ScrollView {
                    VStack(spacing: 24) {
                        // Hero card - Background image for all modes
                        ZStack(alignment: .bottomLeading) {
                            // Background image (or map for open water)
                            if session.mode == .openWater,
                               let lat = session.latitude,
                               let lon = session.longitude {
                                // Use map snapshot for open water sessions
                                StaticMapView(
                                    region: region,
                                    coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon),
                                    profileImage: profileManager.profile.profileImage, // Show profile photo in hero section
                                    showProfilePhoto: true
                                )
                                .mask(
                                    LinearGradient(
                                        colors: [Color.black, Color.clear],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                            } else {
                                // Use background image for other modes
                                Image(backgroundImageName)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .clipped()
                                    .mask(
                                        LinearGradient(
                                            colors: [Color.black, Color.clear],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                            }
                            
                            // Overlay image on top with Screen blend mode
                            Image("detailTopBG")
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .clipped()
                               // .blendMode(.multiply)
                              /*  .mask(
                                    LinearGradient(
                                        colors: [Color.black, Color.clear],
                                        startPoint: .top,
                                        endPoint: UnitPoint(x: 0.5, y: 0.25) // Fade to clear at 25% height
                                    )
                               ) */
                                .allowsHitTesting(false)
                            
                            // Stats overlay
                            HStack(spacing: 36) { // Reduced spacing from 40 to 36 (4 less)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(Int(session.waterTemp))°C")
                                        .font(.system(size: 22, weight: .medium)) // Increased from 16 to 22 (6px bigger)
                                        .foregroundColor(.white.opacity(1.0))
                                    Text("How cold")
                                        .font(.system(size: 11))
                                        .foregroundColor(.white.opacity(0.5))
                                }
                                .padding(.leading, 16) // Add 20px left padding for better alignment
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(formatDurationShort(session.duration))
                                        .font(.system(size: 22, weight: .medium)) // Increased from 16 to 22 (6px bigger)
                                        .foregroundColor(.white.opacity(1.0))
                                    Text("How long")
                                        .font(.system(size: 11))
                                        .foregroundColor(.white.opacity(0.5))
                                }
                                
                                Spacer()
                            }
                            .padding(16)
                        }
                        .aspectRatio(2.0, contentMode: .fit) // 4:2 aspect ratio (2.0 = 2:1)
                        // .frame(height: 250)
                        .clipped() // Ensure content stays within bounds
                        .offset(y: -100) // Move up
                        .disabled(true)
                        
                        // Heart rate section
                        Group {
                            if needsHeartRateRecovery && !isRecoveringHeartRate {
                                // Show recovery button when heart rate data is missing
                                HeartRateRecoveryView {
                                    recoverHeartRateData()
                                }
                                .padding(.horizontal, 24)
                                .offset(y: -100)
                            } else if isRecoveringHeartRate {
                                // Show loading state
                                HeartRateRecoveryLoadingView()
                                    .padding(.horizontal, 24)
                                    .offset(y: -100)
                            } else {
                                // Show heart rate graph and insights when data is available
                                if let samples = currentSession.heartRateSamples, !samples.isEmpty {
                                    HeartRateGraphView(samples: samples)
                                        .padding(.horizontal, 24)
                                        .offset(y: -100)
                                }
                                
                                if currentSession.heartRateMax != nil || currentSession.heartRateMin != nil || currentSession.heartRateAvg != nil {
                                    if let analysis = SessionInsightsManager.shared.analyzeSession(currentSession) {
                                        SessionInsightsView(analysis: analysis)
                                            .padding(.horizontal, 24)
                                            .offset(y: -100)
                                    } else {
                                        Text("Session insights unavailable")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                            .padding(.horizontal, 24)
                                            .offset(y: -100)
                                    }
                                }
                            }
                        }
                        
                        // Health metrics from Apple Health
                        // HealthMetricsView(metrics: healthDataManager.healthMetrics)
                        //     .padding(.horizontal, 24) // 24px from screen edges
                        //     .offset(y: -100) // Match other components offset
                        
                        // Delete button
                        Button(role: .destructive, action: {
                            showingDeleteAlert = true
                        }) {
                            Label("Delete Session", systemImage: "trash")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red.opacity(0.1))
                                .foregroundColor(.red)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        .padding(.top, 20)
                    }
                    .padding(.vertical)
                }
            }
            .background(Color(red: 2/255, green: 13/255, blue: 18/255))
            .navigationTitle(navigationTitleText)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .alert("Delete Session?", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    store.deleteSession(currentSession)
                    dismiss()
                }
            } message: {
                Text("This action cannot be undone.")
            }
        }
        .presentationBackground(.thickMaterial)
        .presentationBackgroundInteraction(.enabled)
        .onAppear {
            // Load health metrics when view appears
            healthDataManager.loadHealthMetrics()
        }
    }
    
    private func recoverHeartRateData() {
        isRecoveringHeartRate = true
        
        #if os(iOS)
        HealthDataManager.shared.recoverHeartRateData(for: currentSession) { recoveredSession in
            DispatchQueue.main.async {
                self.isRecoveringHeartRate = false
                
                if let recovered = recoveredSession {
                    // Update the store with recovered data
                    self.store.updateSession(recovered)
                    // Update our local state
                    self.recoveredSession = recovered
                    print("✅ Successfully recovered heart rate data for session")
                } else {
                    print("⚠️ No heart rate data could be recovered for this session")
                }
            }
        }
        #else
        // On watchOS, just stop loading since recovery isn't available
        isRecoveringHeartRate = false
        #endif
    }
    
    private var modeIconName: String {
        switch session.mode {
        case .iceBath:
            return "IceBath"
        case .coldShower:
            return "Shower"
        case .openWater:
            return "OpenWater"
        }
    }
    
    private var backgroundImageName: String {
        switch session.mode {
        case .iceBath:
            return "IceBathBG"
        case .coldShower:
            return "ColdShowerBG"
        case .openWater:
            return "OpenWaterBG"
        }
    }
    
    private var navigationTitleText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM yyyy"
        let dateString = formatter.string(from: session.date)
        
        let timeString = formatTimeOnly(session.date)
        return "\(dateString) at \(timeString)"
    }
    
    private var modeColor: Color {
        switch session.mode {
        case .iceBath:
            return .blue
        case .coldShower:
            return .purple
        case .openWater:
            return .cyan
        }
    }
    
    private func formatFullDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func formatDateShort(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d.MM.yyyy"
        return formatter.string(from: date)
    }
    
    private func formatTimeOnly(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        
        if minutes > 0 {
            return "\(minutes) min \(seconds) sec"
        } else {
            return "\(seconds) seconds"
        }
    }
    
    private func formatDurationShort(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        
        return "\(minutes)m \(seconds)s"
    }
}

// MARK: - Static Map View

struct StaticMapView: View {
    let region: MKCoordinateRegion
    let coordinate: CLLocationCoordinate2D
    let profileImage: UIImage?
    let showProfilePhoto: Bool
    
    init(region: MKCoordinateRegion, coordinate: CLLocationCoordinate2D, profileImage: UIImage?, showProfilePhoto: Bool = true) {
        self.region = region
        self.coordinate = coordinate
        self.profileImage = profileImage
        self.showProfilePhoto = showProfilePhoto
    }
    
    @State private var mapSnapshot: UIImage?
    
    var body: some View {
        ZStack {
            if let snapshot = mapSnapshot {
                // Display the desaturated snapshot
                ZStack {
                    Image(uiImage: snapshot)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .clipped()
                        .brightness(-0.2) // Lower brightness
                        .contrast(1.4) // Higher contrast
                    
                    // Apply desaturation overlay
                    Rectangle()
                        .fill(Color.gray)
                        .opacity(1.0)
                        .blendMode(.saturation)
                        .allowsHitTesting(false)
                    
                    // Add profile photo marker on top (conditionally)
                    if showProfilePhoto {
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                if let image = profileImage {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 62, height: 62)
                                        .clipShape(Circle())
                                        .shadow(radius: 8)
                                } else {
                                    ZStack {
                                        Circle()
                                            .fill(Color.cyan)
                                            .frame(width: 62, height: 62)
                                        
                                        Image(systemName: "person.fill")
                                            .font(.system(size: 31))
                                            .foregroundColor(.white)
                                    }
                                    .shadow(radius: 8)
                                }
                                Spacer()
                            }
                            Spacer()
                        }
                    }
                }
            } else {
                // Loading placeholder
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .onAppear {
                        takeMapSnapshot()
                    }
            }
        }
    }
    
    private func takeMapSnapshot() {
        let options = MKMapSnapshotter.Options()
        
        // Adjust region to fit 2:1 aspect ratio properly
        var adjustedRegion = region
        let aspectRatio: Double = 2.0 // width:height
        
        // Calculate span that fits 2:1 aspect ratio
        let latSpan = region.span.latitudeDelta
        let lonSpan = region.span.longitudeDelta
        
        // Ensure the region is properly sized for 2:1 aspect ratio
        // For 2:1, longitude span should be roughly 2x latitude span (adjusted for latitude)
        let latToLonRatio = cos(region.center.latitude * .pi / 180)
        let idealLonSpan = latSpan * aspectRatio * latToLonRatio
        
        // Use the larger span to ensure everything fits
        if idealLonSpan > lonSpan {
            adjustedRegion.span.longitudeDelta = idealLonSpan
        } else {
            adjustedRegion.span.latitudeDelta = lonSpan / (aspectRatio * latToLonRatio)
        }
        
        options.region = adjustedRegion
        options.mapType = .standard
        options.showsBuildings = false
        options.showsPointsOfInterest = false
        
        // Calculate size for 2:1 aspect ratio
        let width: CGFloat = 400  // Increased resolution
        let height: CGFloat = 400 // Increased resolution
        options.size = CGSize(width: width, height: height)
        
        let snapshotter = MKMapSnapshotter(options: options)
        snapshotter.start { snapshot, error in
            if let snapshot = snapshot {
                DispatchQueue.main.async {
                    self.mapSnapshot = snapshot.image
                }
            }
        }
    }
}


// MARK: - Detail Row

struct DetailRow: View {
    let icon: String
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 30)
            
            Text(label)
                .font(.body)
                .foregroundColor(.primary)
            
            Spacer()
            
            Text(value)
                .font(.body)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
        }
    }
}

// MARK: - Heart Rate Recovery Views

struct HeartRateRecoveryView: View {
    let onRecover: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            // Icon and title
            VStack(spacing: 8) {
                Image(systemName: "heart.circle")
                    .font(.system(size: 48))
                    .foregroundColor(.red.opacity(0.7))
                
                Text("Heart Rate Data Missing")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text("This session is missing heart rate data, but it might be available in Apple Health.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            // Recovery button
            Button(action: onRecover) {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 16, weight: .medium))
                    Text("Recover from Apple Health")
                        .font(.system(size: 16, weight: .medium))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.red.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.red, lineWidth: 1)
                        )
                )
                .foregroundColor(.red)
            }
            .buttonStyle(.plain)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(red: 8/255, green: 31/255, blue: 44/255).opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color(red: 8/255, green: 31/255, blue: 44/255), lineWidth: 1)
                )
        )
    }
}

struct HeartRateRecoveryLoadingView: View {
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
                .progressViewStyle(CircularProgressViewStyle(tint: .red))
            
            Text("Recovering Heart Rate Data...")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text("Searching Apple Health for heart rate data from this session.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(red: 8/255, green: 31/255, blue: 44/255).opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color(red: 8/255, green: 31/255, blue: 44/255), lineWidth: 1)
                )
        )
    }
}

#Preview {
    SessionDetailView(
        session: ColdSession(
            date: Date(),
            duration: 245,
            mode: .openWater,
            waterTemp: 8.5,
            airTemp: 12.0,
            windSpeed: 3.2,
            windDirection: "NW",
            locationName: "Baltic Sea",
            latitude: 54.3520,
            longitude: 18.6466,
            heartRateMin: 55,
            heartRateAvg: 62,
            heartRateMax: 70,
            heartRateSamples: [
                HeartRateSample(timestamp: 0, bpm: 70),
                HeartRateSample(timestamp: 30, bpm: 65),
                HeartRateSample(timestamp: 60, bpm: 58),
                HeartRateSample(timestamp: 90, bpm: 55)
            ]
     
        )
    )
}
