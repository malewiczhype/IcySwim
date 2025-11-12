//
//  HistoryView.swift
//  IcySwim
//
//  Main history view for iPhone showing all cold exposure sessions
//  Duck motion now handled in FloatingDuckView.swift
//

import SwiftUI
import Combine

struct HistoryView: View {
    let navigateToProfile: () -> Void
    let navigateToExplore: () -> Void
    
    @StateObject private var store = SessionStore.shared
    @StateObject private var duckMotion = DuckMotionManager()
    @StateObject private var profileManager = UserProfileManager.shared
    @State private var selectedSession: ColdSession?
    @State private var showingStats = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background image
                Image("phoneBG")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .ignoresSafeArea()
                
                // 🦆 Floating Duck
                FloatingDuckView(motionManager: duckMotion)
                
                // Water level overlay
                VStack {
                    Image("WaterOverlay")
                        .resizable()
                        .frame(height: 171) // Adjusted for proper duck/water alignment
                        .frame(maxWidth: .infinity)
                        .allowsHitTesting(false)
                        .ignoresSafeArea()
                    
                    Spacer()
                }
                .zIndex(1000)
                
                // Content container that starts below the duck
                VStack(spacing: 0) {
                    // Duck area spacer
                    Color.clear
                        .frame(height: 160) // Reduced from 171 to 160
                    
                    // Content area
                    Group {
                        if store.sessions.isEmpty {
                            EmptyStateView()
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else {
                            ScrollView {
                                VStack(spacing: 20) {
                                    // Custom title
                                    HStack {
                                        Text("Cold sessions")
                                            .font(.system(size: 24, weight: .medium))
                                        Spacer()
                                    }
                                    .padding(.horizontal)
                                    .padding(.top, 20)
                                    
                                    // Stats card
                                    StatsCardView()
                                        .padding(.horizontal)
                                        .onTapGesture {
                                            showingStats = true
                                        }
                                    
                                    // Sessions list
                                    VStack(spacing: 12) {
                                        ForEach(groupedSessions.keys.sorted(by: >), id: \.self) { date in
                                            Section {
                                                ForEach(groupedSessions[date] ?? []) { session in
                                                    SessionRowView(session: session)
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
                                    .padding(.bottom, 125) // Extra bottom padding to ensure last item is fully visible
                                }
                            }
                            .mask(
                                // Gradient mask for fade effect
                                LinearGradient(
                                    gradient: Gradient(stops: [
                                        .init(color: .clear, location: 0), // Fade in from top
                                        .init(color: .black, location: 0.05),
                                        .init(color: .black, location: 0.95),
                                        .init(color: .clear, location: 1) // Fade out at bottom
                                    ]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .clipShape(Rectangle())
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.clear)
                    
                    // Bottom area spacer (empty container at bottom)
                    Color.clear
                        .frame(height: 80) // Reduced from 120 to 80px
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .overlay(alignment: .topLeading) {
                // Explore button on top left
                ExploreButtonView(action: navigateToExplore)
                    .padding(.horizontal, 16)
                    .padding(.top, 60)
                    .zIndex(2000)
            }
            .overlay(alignment: .topTrailing) {
                // Unified header component on top right
                UnifiedHeaderView(navigateToProfile: navigateToProfile)
                .padding(.horizontal, 16)
                .padding(.top, 60)
                .zIndex(2000)
            }
            .sheet(item: $selectedSession) { session in
                SessionDetailView(session: session)
            }
            .sheet(isPresented: $showingStats) {
                StatsDetailView()
            }
        }
        .preferredColorScheme(.dark)
        .task {
            // Delayed start to prevent blocking on view load
            try? await Task.sleep(nanoseconds: 500_000_000)
            duckMotion.startMotionUpdates()
        }
        .onDisappear {
            duckMotion.stopMotionUpdates()
        }
        .onChange(of: showingStats) { oldValue, newValue in
            if newValue {
                duckMotion.stopMotionUpdates()
            } else {
                Task {
                    try? await Task.sleep(nanoseconds: 300_000_000)
                    duckMotion.startMotionUpdates()
                }
            }
        }
        .onChange(of: selectedSession != nil) { oldValue, newValue in
            if newValue {
                duckMotion.stopMotionUpdates()
            } else {
                Task {
                    try? await Task.sleep(nanoseconds: 300_000_000)
                    duckMotion.startMotionUpdates()
                }
            }
        }
    }
    
    private var groupedSessions: [Date: [ColdSession]] {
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

// MARK: - Empty State

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "snowflake")
                .font(.system(size: 60))
                .foregroundColor(.cyan)
            
            Text("No Sessions Yet")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Complete your first cold exposure session on your Apple Watch to see it here")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

// MARK: - Stats Card

struct StatsCardView: View {
    @StateObject private var store = SessionStore.shared
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Statistics")
                    .font(.headline)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            HStack(spacing: 20) {
                HistoryStatItemView(
                    value: "\(store.totalSessions)",
                    label: "Sessions",
                    icon: "number"
                )
                
                Divider()
                
                HistoryStatItemView(
                    value: formatTotalTime(store.totalTime),
                    label: "Total Time",
                    icon: "clock"
                )
                
                Divider()
                
                HistoryStatItemView(
                    value: "\(Int(store.averageTemp))°C",
                    label: "Avg Temp",
                    icon: "thermometer"
                )
            }
            .frame(height: 60)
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

struct HistoryStatItemView: View {
    let value: String
    let label: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                Text(value)
                    .font(.title3)
                    .fontWeight(.bold)
            }
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Session Row

struct SessionRowView: View {
    let session: ColdSession
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.2))
                    .frame(width: 50, height: 50)
                    .glassEffect()
                    .overlay(
                        // ButtonBG image overlay with blend mode, clipped to circle
                        Image("buttonBG")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 50, height: 50)
                            .clipShape(Circle())
                            .blendMode(.overlay)
                            .opacity(0.5)
                            .allowsHitTesting(false)
                    )
                
                Image(iconName)
                    .resizable()
                    .frame(width: 32, height: 32)
            }
            
            // Details
            VStack(alignment: .leading, spacing: 4) {
                Text(session.mode.rawValue)
                    .font(.headline)
                
                HStack(spacing: 12) {
                    Label(formatDuration(session.duration), systemImage: "timer")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Label("\(Int(session.waterTemp))°C", systemImage: "thermometer.snowflake")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if let avgHR = session.heartRateAvg {
                        Label("\(avgHR)", systemImage: "heart.fill")
                            .font(.caption)
                            .foregroundColor(.red)
                    } else {
                        Label("--", systemImage: "heart")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .opacity(0.6)
                    }
                }
            }
            
            Spacer()
            
            Text(formatTime(session.date))
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(red: 8/255, green: 31/255, blue: 44/255).opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(red: 8/255, green: 31/255, blue: 44/255), lineWidth: 1)
                )
        )
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
        .padding(.horizontal)
    }
    
    private var iconColor: Color {
        switch session.mode {
        case .iceBath:
            return .blue
        case .coldShower:
            return .purple
        case .openWater:
            return .cyan
        }
    }
    
    private var iconName: String {
        switch session.mode {
        case .iceBath:
            return "IceBath"
        case .coldShower:
            return "Shower"
        case .openWater:
            return "OpenWater"
        }
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        
        if minutes > 0 {
            return "\(minutes)m \(seconds)s"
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

// MARK: - Unified Header Component

struct UnifiedHeaderView: View {
    let navigateToProfile: () -> Void
    let needsHeartRateRecovery: Bool = false
    let isRecoveringHeartRate: Bool = false
    let onHeartRateRecovery: () -> Void = {}
    
    @StateObject private var profileManager = UserProfileManager.shared
    
    var body: some View {
        HStack(spacing: 2) {
            // Streak pill
            HStack(spacing: 3) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.orange)
                
                Text("\(profileManager.profile.currentStreak)")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.primary)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            
            // Profile button
            Group {
                if let image = profileManager.profile.profileImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 28, height: 28)
                        .clipShape(Circle())
                } else {
                    Circle()
                        .fill(Color.cyan.opacity(0.2))
                        .frame(width: 28, height: 28)
                        .overlay(
                            Image(systemName: "person.fill")
                                .font(.system(size: 14))
                                .foregroundColor(.cyan)
                        )
                }
            }
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 4)
        .glassEffect()
        .colorScheme(.light)
        .overlay(
            Image("buttonBG")
                .resizable()
                .scaledToFill()
                .frame(height: 36)
                .clipShape(Capsule())
                .blendMode(.overlay)
                .allowsHitTesting(false)
        )
        .scaleEffect(1.2)
        .offset(y: 32)
        .contentShape(Capsule())
        .onTapGesture {
            navigateToProfile()
        }
    }
}

#Preview {
    HistoryView(navigateToProfile: {}, navigateToExplore: {})
}

// MARK: - Custom Toolbar Views

struct StreakPillView: View {
    let streak: Int
    let action: () -> Void
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "flame.fill")
                .font(.system(size: 14))
                .foregroundColor(.orange)
            
            Text("\(streak)")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.primary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .glassEffect()
        .overlay(
            // ButtonBG image overlay with blend mode
            Image("buttonBG")
                .resizable()
                .scaledToFill()
                .clipShape(Capsule())
                .blendMode(.overlay)
                .allowsHitTesting(false)
        )
        .contentShape(Capsule())
        .onTapGesture {
            action()
        }
    }
}

struct ProfileButtonView: View {
    let profileImage: UIImage?
    let action: () -> Void
    
    var body: some View {
        Group {
            if let image = profileImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 32, height: 32)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(Color.cyan.opacity(0.5), lineWidth: 2)
                    )
            } else {
                Circle()
                    .fill(Color.cyan.opacity(0.2))
                    .frame(width: 32, height: 32)
                    .overlay(
                        Image(systemName: "person.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.cyan)
                    )
            }
        }
        .contentShape(Circle())
        .onTapGesture {
            action()
        }
    }
}
