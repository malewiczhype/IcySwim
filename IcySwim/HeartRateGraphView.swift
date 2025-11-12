//
//  HeartRateGraphView.swift
//  IcySwim
//
//  Heart rate graph component for displaying HR over time during a session
//

import SwiftUI
import Charts

struct HeartRateGraphView: View {
    let samples: [HeartRateSample]
    
    // Interpolated samples with first reading extended back to 0
    private var interpolatedSamples: [HeartRateSample] {
        guard !samples.isEmpty else { return [] }
        
        let sortedSamples = samples.sorted { $0.timestamp < $1.timestamp }
        
        // If first sample doesn't start at 0, add a synthetic point at 0 with the same BPM
        if let firstSample = sortedSamples.first, firstSample.timestamp > 0 {
            var result = [HeartRateSample(timestamp: 0, bpm: firstSample.bpm)]
            result.append(contentsOf: sortedSamples)
            return result
        }
        
        return sortedSamples
    }
    
    // X-axis domain to fit only actual data points
    private var xAxisDomain: ClosedRange<Double> {
        guard !interpolatedSamples.isEmpty else { return 0...1 }
        let minTime = interpolatedSamples.first?.timestamp ?? 0
        let maxTime = interpolatedSamples.last?.timestamp ?? 1
        return minTime...maxTime
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Heart Rate Over Time")
                .font(.headline)
                .padding(.bottom, 20) // Add 20px padding under title
            
            if samples.isEmpty {
                Text("No heart rate data available")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 40)
            } else {
                Chart {
                    ForEach(interpolatedSamples.indices, id: \.self) { index in
                        LineMark(
                            x: .value("Time", interpolatedSamples[index].timestamp),
                            y: .value("BPM", interpolatedSamples[index].bpm)
                        )
                        .foregroundStyle(Color.red)
                        .interpolationMethod(.catmullRom)
                        
                        AreaMark(
                            x: .value("Time", interpolatedSamples[index].timestamp),
                            y: .value("BPM", interpolatedSamples[index].bpm)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.red.opacity(0.3), Color.red.opacity(0.0)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .interpolationMethod(.catmullRom)
                    }
                }
                .chartXScale(domain: xAxisDomain)
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisGridLine()
                            .foregroundStyle(Color.primary.opacity(0.1)) // Half opacity
                        AxisValueLabel {
                            if let bpm = value.as(Int.self) {
                                Text("\(bpm)")
                                    .font(.caption2)
                                    .offset(x: -4) // Move Y-axis labels 4px to the left
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks { value in
                        AxisGridLine()
                            .foregroundStyle(Color.primary.opacity(0.1)) // Half opacity
                        AxisValueLabel {
                            if let seconds = value.as(Double.self) {
                                Text(formatTimestamp(seconds))
                                    .font(.caption2)
                                    .offset(y: 4) // Move X-axis labels 4px down
                            }
                        }
                    }
                }
                .frame(height: 200)
                
                // Stats summary
                HStack(spacing: 20) {
                    StatBadge(
                        label: "Min",
                        value: "\(minBPM)",
                        color: .green
                    )
                    
                    StatBadge(
                        label: "Avg",
                        value: "\(avgBPM)",
                        color: .orange
                    )
                    
                    StatBadge(
                        label: "Max",
                        value: "\(maxBPM)",
                        color: .red
                    )
                }
                .padding(.top, 8)
            }
        }
    }
    
    private var minBPM: Int {
        samples.map { $0.bpm }.min() ?? 0
    }
    
    private var avgBPM: Int {
        guard !samples.isEmpty else { return 0 }
        return samples.map { $0.bpm }.reduce(0, +) / samples.count
    }
    
    private var maxBPM: Int {
        samples.map { $0.bpm }.max() ?? 0
    }
    
    private func formatTimestamp(_ seconds: Double) -> String {
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return "\(mins):\(String(format: "%02d", secs))"
    }
}

struct StatBadge: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

#Preview {
    ScrollView {
        HeartRateGraphView(samples: [
            HeartRateSample(timestamp: 11, bpm: 70),
            HeartRateSample(timestamp: 30, bpm: 65),
            HeartRateSample(timestamp: 60, bpm: 58),
            HeartRateSample(timestamp: 90, bpm: 55),
            HeartRateSample(timestamp: 120, bpm: 52),
            HeartRateSample(timestamp: 150, bpm: 50),
            HeartRateSample(timestamp: 180, bpm: 48)
        ])
        .padding()
    }
}
