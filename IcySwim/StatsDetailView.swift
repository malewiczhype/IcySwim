//
//  StatsDetailView.swift
//  IcySwim
//
//  Detailed statistics view showing comprehensive session data
//

import SwiftUI

struct StatsDetailView: View {
    @StateObject private var store = SessionStore.shared
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                // Background image at top
                VStack(spacing: 0) {
                    Image("detailTopBG")
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(maxWidth: .infinity, maxHeight: 500)
                        .clipped()
                        .allowsHitTesting(false)
                    
                    Spacer(minLength: 0)
                }
                .ignoresSafeArea(edges: .top)
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Overall stats
                        VStack(spacing: 20) {
                            Text("All Time")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                                StatCard(
                                    title: "Total Sessions",
                                    value: "\(store.totalSessions)",
                                    icon: "number",
                                    color: .blue
                                )
                                
                                StatCard(
                                    title: "Total Time",
                                    value: formatTotalTime(store.totalTime),
                                    icon: "clock",
                                    color: .green
                                )
                                
                                StatCard(
                                    title: "Avg Temperature",
                                    value: "\(Int(store.averageTemp))°C",
                                    icon: "thermometer",
                                    color: .cyan
                                )
                                
                                StatCard(
                                    title: "Longest Session",
                                    value: formatDuration(store.longestSession),
                                    icon: "star.fill",
                                    color: .orange
                                )
                            }
                        }
                        .padding()
                        
                        Divider()
                            .padding(.horizontal)
                        
                        // This week
                        VStack(spacing: 16) {
                            HStack {
                                Text("This Week")
                                    .font(.headline)
                                Spacer()
                            }
                            
                            let weekSessions = store.sessionsThisWeek()
                            
                            if weekSessions.isEmpty {
                                Text("No sessions this week")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .padding(.vertical)
                            } else {
                                HStack(spacing: 16) {
                                    MiniStatView(
                                        label: "Sessions",
                                        value: "\(weekSessions.count)"
                                    )
                                    
                                    MiniStatView(
                                        label: "Total Time",
                                        value: formatTotalTime(weekSessions.reduce(0) { $0 + $1.duration })
                                    )
                                }
                            }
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
                        
                        // This month
                        VStack(spacing: 16) {
                            HStack {
                                Text("This Month")
                                    .font(.headline)
                                Spacer()
                            }
                            
                            let monthSessions = store.sessionsThisMonth()
                            
                            if monthSessions.isEmpty {
                                Text("No sessions this month")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .padding(.vertical)
                            } else {
                                HStack(spacing: 16) {
                                    MiniStatView(
                                        label: "Sessions",
                                        value: "\(monthSessions.count)"
                                    )
                                    
                                    MiniStatView(
                                        label: "Total Time",
                                        value: formatTotalTime(monthSessions.reduce(0) { $0 + $1.duration })
                                    )
                                }
                            }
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
                        
                        // Mode breakdown
                        VStack(spacing: 16) {
                            HStack {
                                Text("By Mode")
                                    .font(.headline)
                                Spacer()
                            }
                            
                            let iceBathCount = store.sessions.filter { $0.mode == .iceBath }.count
                            let coldShowerCount = store.sessions.filter { $0.mode == .coldShower }.count
                            let openWaterCount = store.sessions.filter { $0.mode == .openWater }.count
                            
                            VStack(spacing: 12) {
                                HStack(spacing: 16) {
                                    ModeStatView(
                                        mode: "Ice Bath",
                                        count: iceBathCount,
                                        icon: "snowflake",
                                        color: .blue
                                    )
                                    
                                    ModeStatView(
                                        mode: "Cold Shower",
                                        count: coldShowerCount,
                                        icon: "shower.fill",
                                        color: .purple
                                    )
                                }
                                
                                ModeStatView(
                                    mode: "Open Water",
                                    count: openWaterCount,
                                    icon: "water.waves",
                                    color: .cyan
                                )
                            }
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
                    .padding(.vertical)
                }
                .background(Color(red: 2/255, green: 13/255, blue: 18/255))
                .navigationTitle("Statistics")
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Done") {
                            dismiss()
                        }
                    }
                }
            }
        }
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
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        
        if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        } else {
            return "\(seconds)s"
        }
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

// MARK: - Mini Stat View

struct MiniStatView: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Mode Stat View

struct ModeStatView: View {
    let mode: String
    let count: Int
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text("\(count)")
                .font(.title)
                .fontWeight(.bold)
            
            Text(mode)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
}

#Preview {
    StatsDetailView()
}
