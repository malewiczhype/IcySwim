//
//  SaunaSessionDetailView.swift
//  IcySwim
//
//  Detailed view for a sauna session with visual breakdowns
//

import SwiftUI

struct SaunaSessionDetailView: View {
    let session: HotSession
    @Environment(\.dismiss) var dismiss
    @StateObject private var store = HotSessionStore.shared
    @State private var showingDeleteAlert = false
    
    var body: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 11/255, green: 41/255, blue: 55/255),
                    Color(red: 3/255, green: 11/255, blue: 18/255)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Session Date
                    Text(session.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.title3)
                        .foregroundColor(.secondary)
                        .padding(.top, 8)
                    
                    // Round/Break Timeline Visualization
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Session Timeline")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        RoundBreakTimelineView(session: session)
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
                    
                    // Hydration Impact
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Hydration Impact")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        HydrationImpactView(session: session)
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
                    
                    // Session Stats
                    VStack(alignment: .leading, spacing: 8) {
                        StatRow(label: "Sauna Temperature", value: "\(Int(session.temperature))°C")
                        StatRow(label: "Time in Sauna", value: formatDuration(session.totalSaunaTime))
                        StatRow(label: "Time on Breaks", value: formatDuration(session.totalBreakTime))
                        StatRow(label: "Total Rounds", value: "\(session.rounds.count)")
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
                    .padding(.top, 20)
                    .padding(.bottom, 32)
                }
                .padding()
            }
        }
        .navigationTitle("Session Details")
        .navigationBarTitleDisplayMode(.inline)
        .preferredColorScheme(.dark)
        .alert("Delete Session?", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                store.deleteSession(session)
                dismiss()
            }
        } message: {
            Text("This action cannot be undone.")
        }
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        if minutes == 0 {
            return "< 1 min"
        }
        return "\(minutes) min"
    }
}

// MARK: - Round/Break Timeline View
struct RoundBreakTimelineView: View {
    let session: HotSession
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Timeline bar
            GeometryReader { geometry in
                HStack(spacing: 0) {
                    ForEach(Array(session.rounds.enumerated()), id: \.element.id) { index, round in
                        // Round segment
                        Rectangle()
                            .fill(Color.white)
                            .frame(width: segmentWidth(for: round.duration, totalWidth: geometry.size.width))
                        
                        // Break segment (if exists)
                        if let breakAfter = round.breakAfter {
                            Rectangle()
                                .fill(Color.black)
                                .frame(width: segmentWidth(for: breakAfter.duration, totalWidth: geometry.size.width))
                        }
                    }
                }
                .frame(height: 40)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .frame(height: 40)
            
            // Legend
            HStack(spacing: 20) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 10, height: 10)
                    Text("Round")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                HStack(spacing: 6) {
                    Circle()
                        .fill(Color.black)
                        .frame(width: 10, height: 10)
                    Text("Break")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    private func segmentWidth(for duration: TimeInterval, totalWidth: CGFloat) -> CGFloat {
        let totalDuration = session.totalDuration
        guard totalDuration > 0 else { return 0 }
        return (duration / totalDuration) * totalWidth
    }
}

// MARK: - Hydration Impact View
struct HydrationImpactView: View {
    let session: HotSession
    
    // Water lost: 400ml per round (approx. 2 glasses)
    private var waterLost: Int {
        session.rounds.count * 2
    }
    
    // Water gained: glasses consumed during breaks
    private var waterGained: Int {
        session.totalWaterConsumed
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Hydration bar
            GeometryReader { geometry in
                HStack(spacing: 0) {
                    // Water lost (darker blue)
                    Rectangle()
                        .fill(Color(red: 0.2, green: 0.4, blue: 0.8))
                        .frame(width: waterLostWidth(totalWidth: geometry.size.width))
                    
                    // Water gained (lighter blue)
                    Rectangle()
                        .fill(Color(red: 0.4, green: 0.7, blue: 1.0))
                        .frame(width: waterGainedWidth(totalWidth: geometry.size.width))
                }
                .frame(height: 40)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .frame(height: 40)
            
            // Legend with values
            HStack(spacing: 20) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(Color(red: 0.2, green: 0.4, blue: 0.8))
                        .frame(width: 10, height: 10)
                    Text("Lost: \(waterLost) glasses")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                HStack(spacing: 6) {
                    Circle()
                        .fill(Color(red: 0.4, green: 0.7, blue: 1.0))
                        .frame(width: 10, height: 10)
                    Text("Gained: \(waterGained) glasses")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Net impact
            let netImpact = waterGained - waterLost
            HStack {
                Text("Net Impact:")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("\(netImpact >= 0 ? "+" : "")\(netImpact) glasses")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(netImpact >= 0 ? .green : .red)
            }
            .padding(.top, 4)
        }
    }
    
    private func waterLostWidth(totalWidth: CGFloat) -> CGFloat {
        let total = waterLost + waterGained
        guard total > 0 else { return totalWidth }
        return (CGFloat(waterLost) / CGFloat(total)) * totalWidth
    }
    
    private func waterGainedWidth(totalWidth: CGFloat) -> CGFloat {
        let total = waterLost + waterGained
        guard total > 0 else { return 0 }
        return (CGFloat(waterGained) / CGFloat(total)) * totalWidth
    }
}

// MARK: - Stat Row
struct StatRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.white)
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        SaunaSessionDetailView(session: HotSession(
            date: Date(),
            rounds: [
                SaunaRound(duration: 600, breakAfter: SaunaBreak(duration: 300, glassesOfWater: 1)),
                SaunaRound(duration: 720, breakAfter: SaunaBreak(duration: 300, glassesOfWater: 2)),
                SaunaRound(duration: 600, breakAfter: nil)
            ],
            temperature: 95.0
        ))
    }
}
