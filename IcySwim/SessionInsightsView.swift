//
//  SessionInsightsView.swift
//  IcySwim
//
//  View component for displaying session analysis and insights
//

import SwiftUI

struct SessionInsightsView: View {
    let analysis: SessionAnalysis
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Title
            Text("Session Insights")
                .font(.system(size: 21, weight: .light))
                .padding(.bottom, 4)
            
            // User Health Context (if available)
            if let context = analysis.userHealthContext {
                UserHealthContextView(context: context)
                    .padding(.bottom, 8)
            }
            
            // Temperature context
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "thermometer")
                        .foregroundColor(.blue)
                        .font(.title3)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Temperature Range: \(analysis.temperatureCategory)")
                            .font(.subheadline)
                            .fontWeight(.light)
                        
                        Text(analysis.temperatureDescription)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    
                    Spacer()
                }
                .padding(.bottom, 8)
            }
            
            // Heart rate analyses
            VStack(spacing: 12) {
                HRInsightCard(analysis: analysis.maxHRAnalysis)
                HRInsightCard(analysis: analysis.minHRAnalysis)
                HRInsightCard(analysis: analysis.avgHRAnalysis)
            }
        }
        .padding(20)
    }
}

struct HRInsightCard: View {
    let analysis: HRAnalysis
    
    private var levelColor: Color {
        switch analysis.level.lowercased() {
        case "super elite", "elite":
            return .green
        case "advanced":
            return .green
        case "good":  // Changed from "intermediate" to "good"
            return .green
        case "beginner":
            return .orange  // Changed from yellow to orange
        case "poor":
            return .red
        case "dangerous":
            return .purple
        default:
            return .gray
        }
    }
    
    private var categoryIcon: String {
        switch analysis.category {
        case "Max":
            return "arrow.up.circle.fill"
        case "Min":
            return "arrow.down.circle.fill"
        case "Avg":
            return "minus.circle.fill"
        default:
            return "heart.fill"
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header with HR value and level
            HStack {
                Image(systemName: categoryIcon)
                    .foregroundColor(levelColor)
                    .font(.title3)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(analysis.category) HR: \(analysis.value) BPM")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    HStack(spacing: 4) {
                        Text(analysis.level)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(levelColor)
                        
                        Text("Level")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
            }
            
            // Recommendation text
            Text(analysis.recommendation)
                .font(.caption)
                .foregroundColor(.primary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            
            // Personalized insight (if available)
            if let personalizedInsight = analysis.personalizedInsight {
                Text(personalizedInsight)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .italic()
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(levelColor.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(levelColor.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

// MARK: - User Health Context View

struct UserHealthContextView: View {
    let context: UserHealthContext
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Your Health Profile")
                .font(.system(size: 17, weight: .light))
                .foregroundColor(.primary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 8) {
                
                if let rhr = context.restingHeartRate {
                    HealthMetricChip(icon: "heart", title: "RHR", value: "\(rhr)", unit: "BPM", color: .red)
                }
                
                if let age = context.age {
                    HealthMetricChip(icon: "calendar", title: "Age", value: "\(age)", unit: "years", color: .blue)
                }
                
                if let vo2 = context.vo2Max, let category = context.vo2MaxCategory {
                    HealthMetricChip(icon: "lungs", title: "VO2 Max", value: String(format: "%.1f", vo2), unit: category, color: .green)
                }
                
                if let hrv = context.heartRateVariability, let category = context.hrvCategory {
                    HealthMetricChip(icon: "waveform.path.ecg", title: "HRV", value: String(format: "%.0f", hrv), unit: "\(category) ms", color: .purple)
                }
            }
        }
    }
}

struct HealthMetricChip: View {
    let icon: String
    let title: String
    let value: String
    let unit: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(color)
            
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 2) {
                    Text(value)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Text(unit)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(color.opacity(0.1))
        )
    }
}

#Preview {
    ScrollView {
        SessionInsightsView(
            analysis: SessionAnalysis(
                temperatureCategory: "5-10C",
                temperatureDescription: "Intense cold; significant shock possible but less extreme than full ice.",
                maxHRAnalysis: HRAnalysis(
                    level: "Advanced",
                    recommendation: "Controlled shock; strong training background.",
                    value: 125,
                    category: "Max",
                    personalizedInsight: "Your max HR was only 65% of your heart rate reserve - excellent control!"
                ),
                minHRAnalysis: HRAnalysis(
                    level: "Elite",
                    recommendation: "Deep relaxation achieved; top-tier training.",
                    value: 52,
                    category: "Min",
                    personalizedInsight: "Your minimum HR was only 8 BPM above your resting rate - exceptional recovery!"
                ),
                avgHRAnalysis: HRAnalysis(
                    level: "Advanced",
                    recommendation: "Well-managed; effective adaptation.",
                    value: 72,
                    category: "Avg",
                    personalizedInsight: "Your excellent fitness and good recovery combine well for cold exposure training."
                ),
                userHealthContext: UserHealthContext(
                    restingHeartRate: 44,
                    age: 35,
                    vo2Max: 52.3,
                    heartRateVariability: 45.2,
                    biologicalSex: "Male"
                )
            )
        )
        .padding()
    }
    .background(Color(red: 2/255, green: 13/255, blue: 18/255))
}