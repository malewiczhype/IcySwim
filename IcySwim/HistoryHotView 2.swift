//
//  HistoryHotView.swift
//  IcySwim
//
//  Main hot view for iPhone showing all sauna sessions
//

import SwiftUI
import Combine

struct HotView: View {
    let navigateToProfile: () -> Void
    let navigateToExplore: () -> Void
    
    @StateObject private var store = HotSessionStore.shared
    @StateObject private var profileManager = UserProfileManager.shared
    @State private var showingAddSession = false
    @State private var selectedSession: HotSession?
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                // Hot tab uses sauna background
                Image("saunaBG")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Snow particles component at the very top
                    SnowParticlesView()
                        .frame(height: 196)
                        .frame(maxWidth: .infinity)
                        .ignoresSafeArea(edges: .top)
                    
                    // Content area
                    Group {
                        if store.sessions.isEmpty {
                            EmptySaunaStateView()
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else {
                            ScrollView {
                                VStack(spacing: 20) {
                                    // Custom title with Add button
                                    HStack {
                                        Text("Sauna Sessions")
                                            .font(.system(size: 24, weight: .medium))
                                            .foregroundColor(.white)
                                        
                                        Spacer()
                                        
                                        Button(action: { showingAddSession = true }) {
                                            HStack(spacing: 6) {
                                                Image(systemName: "plus")
                                                    .font(.system(size: 14, weight: .semibold))
                                                Text("Add")
                                                    .font(.system(size: 14, weight: .semibold))
                                            }
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 8)
                                            .background(
                                                Capsule()
                                                    .fill(Color.orange)
                                            )
                                        }
                                    }
                                    .padding(.horizontal)
                                    .padding(.top, 8)
                                    
                                    // Stats card
                                    SaunaStatsCardView()
                                        .padding(.horizontal)
                                    
                                    // Sessions list
                                    VStack(spacing: 12) {
                                        ForEach(groupedSaunaSessions.keys.sorted(by: >), id: \.self) { date in
                                            Section {
                                                ForEach(groupedSaunaSessions[date] ?? []) { session in
                                                    SaunaSessionRowView(session: session)
                                                        .onTapGesture {
                                                            selectedSession = session
                                                        }
                                                }
                                            } header: {
                                                Text(formatSectionDate(date))
                                                    .font(.subheadline)
                                                    .fontWeight(.semibold)
                                                    .foregroundColor(.primary)
                                                    .frame(maxWidth: .infinity, alignment: .leading)
                                                    .padding(.horizontal)
                                                    .padding(.top, 8)
                                            }
                                        }
                                    }
                                    .padding(.bottom, 125)
                                }
                            }
                            .mask(
                                LinearGradient(
                                    gradient: Gradient(stops: [
                                        .init(color: .clear, location: 0),
                                        .init(color: .black, location: 0.05),
                                        .init(color: .black, location: 0.95),
                                        .init(color: .clear, location: 1)
                                    ]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .clipShape(Rectangle())
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.top, 50)
                    
                    // Bottom area spacer
                    Color.clear
                        .frame(height: 80)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .overlay(alignment: .topLeading) {
                // Explore button on top left
                ExploreButtonView(action: navigateToExplore)
                    .padding(.horizontal, 16)
                    .padding(.top, 60)
            }
            .overlay(alignment: .topTrailing) {
                // Unified header component on top right
                UnifiedHeaderView(navigateToProfile: navigateToProfile)
                    .padding(.horizontal, 16)
                    .padding(.top, 60)
            }
            .sheet(isPresented: $showingAddSession) {
                AddSaunaSessionView()
            }
            .sheet(item: $selectedSession) { session in
                SaunaSessionDetailView(session: session)
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private var groupedSaunaSessions: [Date: [HotSession]] {
        Dictionary(grouping: store.sessions) { session in
            Calendar.current.startOfDay(for: session.date)
        }
    }
    
    private func formatSectionDate(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
    }
}

// MARK: - Snow Particles Component
struct SnowParticlesView: View {
    @State private var particles: [SnowParticle] = []
    private let particleCount = 36 // 3x more particles (was 12, now 36)
    private let animationTimer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(Color.white.opacity(particle.opacity))
                        .frame(width: particle.size, height: particle.size)
                        .blur(radius: particle.blurRadius)
                        .position(x: particle.x, y: particle.y)
                        .animation(.linear(duration: 0.1), value: particle.y)
                }
            }
            .onAppear {
                initializeParticles(in: geometry.size)
            }
            .onReceive(animationTimer) { _ in
                updateParticles(in: geometry.size)
            }
        }
    }
    
    private func initializeParticles(in size: CGSize) {
        particles = (0..<particleCount).map { i in
            SnowParticle(
                x: Double.random(in: 0...size.width),
                y: Double.random(in: -200...(size.height + 50)), // Spread particles throughout the entire fall zone
                size: Double.random(in: 2...12), // More varied sizes: from tiny 2px to larger 12px
                speed: Double.random(in: 0.6...3.0), // Slightly wider speed range for size variation
                opacity: Double.random(in: 0.2...0.9), // Wider opacity range for more variety
                blurRadius: Double.random(in: 0.3...2.5) // Adjusted blur range for varied sizes
            )
        }
    }
    
    private func updateParticles(in size: CGSize) {
        for i in particles.indices {
            // Move particle down with slight horizontal drift for natural movement
            particles[i].y += particles[i].speed
            particles[i].x += Double.random(in: -0.3...0.3) // Slight horizontal drift
            
            // Keep particles within screen bounds horizontally
            if particles[i].x < 0 {
                particles[i].x = 0
            } else if particles[i].x > size.width {
                particles[i].x = size.width
            }
            
            // Calculate fade effect as particle approaches bottom
            let fadeZone = size.height * 0.3 // Bottom 30% for fade effect
            let fadeStart = size.height - fadeZone
            
            if particles[i].y > fadeStart {
                let fadeProgress = (particles[i].y - fadeStart) / fadeZone
                particles[i].opacity = max(0, particles[i].originalOpacity * (1 - fadeProgress))
                particles[i].blurRadius = particles[i].originalBlurRadius + (fadeProgress * 3)
            }
            
            // Reset particle when it goes below the container
            if particles[i].y > size.height + 10 {
                particles[i] = SnowParticle(
                    x: Double.random(in: 0...size.width), // New random X position
                    y: Double.random(in: -100...(-20)), // Staggered respawn heights
                    size: Double.random(in: 2...12), // More varied sizes: from tiny 2px to larger 12px
                    speed: Double.random(in: 0.6...3.0), // Slightly wider speed range for size variation
                    opacity: Double.random(in: 0.2...0.9), // Wider opacity range for more variety
                    blurRadius: Double.random(in: 0.3...2.5) // Adjusted blur range for varied sizes
                )
            }
        }
    }
}

// MARK: - Snow Particle Model
struct SnowParticle: Identifiable {
    let id = UUID()
    var x: Double
    var y: Double
    let size: Double
    let speed: Double
    var opacity: Double
    var blurRadius: Double
    let originalOpacity: Double
    let originalBlurRadius: Double
    
    init(x: Double, y: Double, size: Double, speed: Double, opacity: Double, blurRadius: Double) {
        self.x = x
        self.y = y
        self.size = size
        self.speed = speed
        self.opacity = opacity
        self.blurRadius = blurRadius
        self.originalOpacity = opacity
        self.originalBlurRadius = blurRadius
    }
}

// MARK: - Empty Sauna State
struct EmptySaunaStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "flame.fill")
                .font(.system(size: 60))
                .foregroundColor(.orange)
            
            Text("No Sauna Sessions Yet")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            Text("Tap the + button to add your first sauna session")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

// MARK: - Sauna Stats Card
struct SaunaStatsCardView: View {
    @StateObject private var store = HotSessionStore.shared
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Statistics")
                    .font(.headline)
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            HStack(spacing: 20) {
                SaunaStatItemView(
                    value: "\(store.totalSessions)",
                    label: "Sessions",
                    icon: "flame"
                )
                
                Divider()
                
                SaunaStatItemView(
                    value: formatTotalTime(store.totalSaunaTime),
                    label: "Total Time",
                    icon: "clock"
                )
                
                Divider()
                
                SaunaStatItemView(
                    value: "\(Int(store.averageTemperature))°C",
                    label: "Avg Temp",
                    icon: "thermometer"
                )
            }
            .frame(height: 60)
        }
        .padding()
        .background(.ultraThinMaterial)
        .environment(\.colorScheme, .dark)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: Color.white.opacity(0.3), location: 0),
                            .init(color: Color.white.opacity(0.0), location: 1)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.5
                )
        )
    }
    
    private func formatTotalTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = (Int(time) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

struct SaunaStatItemView: View {
    let value: String
    let label: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                    .foregroundColor(.orange)
                Text(value)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Sauna Session Row
struct SaunaSessionRowView: View {
    let session: HotSession
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.2))
                    .frame(width: 50, height: 50)
                    .glassEffect()
                    .overlay(
                        Image("buttonBG")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 50, height: 50)
                            .clipShape(Circle())
                            .blendMode(.overlay)
                            .opacity(0.5)
                            .allowsHitTesting(false)
                    )
                
                Image(systemName: "flame.fill")
                    .font(.title2)
                    .foregroundColor(.orange)
            }
            
            // Details
            VStack(alignment: .leading, spacing: 4) {
                Text("Sauna Session")
                    .font(.headline)
                    .foregroundColor(.white)
                
                HStack(spacing: 12) {
                    Label(formatDuration(session.totalSaunaTime), systemImage: "timer")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Label("\(Int(session.temperature))°C", systemImage: "thermometer")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Label("\(session.rounds.count) rounds", systemImage: "arrow.clockwise")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Text(formatTime(session.date))
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(.ultraThinMaterial)
        .environment(\.colorScheme, .dark)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: Color.white.opacity(0.3), location: 0),
                            .init(color: Color.white.opacity(0.0), location: 1)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.5
                )
        )
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
        .padding(.horizontal)
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        
        if minutes > 0 {
            return "\(minutes)m"
        } else {
            return "\(seconds)s"
        }
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

#Preview {
    HotView(navigateToProfile: {}, navigateToExplore: {})
}
