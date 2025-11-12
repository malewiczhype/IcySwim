//
//  SessionSummaryView.swift
//  IcySwim Watch App
//
//  Displays summary of completed cold exposure session
//

import SwiftUI

struct SessionSummaryView: View {
    let duration: TimeInterval
    let mode: SessionMode
    let waterTemp: Double
    let startTime: Date
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Image("watchBG")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.green)
                    
                    Text("Session Complete!")
                        .font(.headline)
                    
                    VStack(spacing: 12) {
                        SummaryRow(
                            icon: "timer",
                            label: "Duration",
                            value: timeString(from: duration)
                        )
                        
                        SummaryRow(
                            icon: "thermometer.snowflake",
                            label: "Water Temp",
                            value: "\(Int(waterTemp))°C"
                        )
                        
                        SummaryRow(
                            icon: modeIcon,
                            label: "Mode",
                            value: mode.rawValue
                        )
                        
                        SummaryRow(
                            icon: "clock",
                            label: "Time",
                            value: formatTime(startTime)
                        )
                    }
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(10)
                    
                    Button(action: {
                        dismiss()
                    }) {
                        Text("Done")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(100)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.bottom,24)
                    .padding(.horizontal, 16)
                }
                .padding()
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    private var modeIcon: String {
        switch mode {
        case .iceBath:
            return "snowflake"
        case .openWater:
            return "water.waves"
        case .coldShower:
            return "shower.fill"
        }
    }
    
    private func timeString(from timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        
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

struct SummaryRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.secondary)
                .frame(width: 20)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.caption)
                .fontWeight(.semibold)
        }
    }
}

#Preview {
    SessionSummaryView(
        duration: 245,
        mode: .coldShower,
        waterTemp: 15.0,
        startTime: Date()
    )
}
