//
//  HealthMetricsView.swift
//  IcySwim
//
//  View component for displaying user's health metrics from Apple Health
//

import SwiftUI
import HealthKit

struct HealthMetricsView: View {
    let metrics: HealthMetrics
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Title
            HStack {
                Image(systemName: "heart.text.square.fill")
                    .foregroundColor(.pink)
                    .font(.title3)
                
                Text("Your Health Metrics")
                    .font(.headline)
                
                Spacer()
            }
            .padding(.bottom, 4)
            
            // Health metrics grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                HealthMetricCard(
                    title: "Resting HR",
                    value: formatRestingHR(metrics.restingHeartRate),
                    unit: "BPM",
                    icon: "heart.fill",
                    color: .red,
                    isAvailable: metrics.restingHeartRate != nil
                )
                
                HealthMetricCard(
                    title: "Age",
                    value: formatAge(metrics.age),
                    unit: "YEARS",
                    icon: "calendar",
                    color: .blue,
                    isAvailable: metrics.age != nil
                )
                
                HealthMetricCard(
                    title: "VO₂ Max",
                    value: formatVO2Max(metrics.vo2Max),
                    unit: "mL/kg/min",
                    icon: "lungs.fill",
                    color: .green,
                    isAvailable: metrics.vo2Max != nil
                )
            }
            
            // Data source note
            if metrics.hasAnyData {
                Text("Data from Apple Health")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .padding(.top, 8)
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text("No health data available")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("Grant access in Settings > Privacy & Security > Health > IcySwim")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 8)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.gray.opacity(0.1))
        )
    }
    
    private func formatRestingHR(_ hr: Int?) -> String {
        guard let hr = hr else { return "—" }
        return "\(hr)"
    }
    
    private func formatAge(_ age: Int?) -> String {
        guard let age = age else { return "—" }
        return "\(age)"
    }
    
    private func formatVO2Max(_ vo2Max: Double?) -> String {
        guard let vo2Max = vo2Max else { return "—" }
        return String(format: "%.1f", vo2Max)
    }
}

struct HealthMetricCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color
    let isAvailable: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            // Icon
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(isAvailable ? color : .gray)
            
            // Value
            VStack(spacing: 2) {
                Text(value)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(isAvailable ? .primary : .secondary)
                
                Text(unit)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            // Title
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isAvailable ? color.opacity(0.1) : Color.gray.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isAvailable ? color.opacity(0.3) : Color.gray.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 20) {
            // With data
            HealthMetricsView(
                metrics: HealthMetrics(
                    restingHeartRate: 58,
                    age: 34,
                    vo2Max: 45.3,
                    heartRateVariability: 42.1,
                    biologicalSex: .male
                )
            )
            
            // Without data
            HealthMetricsView(
                metrics: HealthMetrics(
                    restingHeartRate: nil,
                    age: nil,
                    vo2Max: nil,
                    heartRateVariability: nil,
                    biologicalSex: nil
                )
            )
        }
        .padding()
    }
    .background(Color(red: 2/255, green: 13/255, blue: 18/255))
}