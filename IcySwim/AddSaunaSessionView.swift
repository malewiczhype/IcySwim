//
//  AddSaunaSessionView.swift
//  IcySwim
//
//  Form for manually adding past sauna sessions
//

import SwiftUI

struct AddSaunaSessionView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var store = HotSessionStore.shared
    @StateObject private var hydrationManager = HydrationManager.shared
    
    @State private var sessionDate = Date()
    @State private var temperature = 90.0
    @State private var rounds: [EditableRound] = [EditableRound()]
    
    var body: some View {
        NavigationStack {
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
                        // Session Details
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Session Details")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            // Date Picker
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Date & Time")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                
                                DatePicker("", selection: $sessionDate, displayedComponents: [.date, .hourAndMinute])
                                    .datePickerStyle(.compact)
                                    .colorScheme(.dark)
                            }
                            
                            // Temperature
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Sauna Temperature")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                
                                HStack {
                                    Slider(value: $temperature, in: 60...110, step: 5)
                                    Text("\(Int(temperature))°C")
                                        .font(.headline)
                                        .foregroundColor(.orange)
                                        .frame(width: 60)
                                }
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
                        
                        // Rounds
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("Rounds")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Button(action: addRound) {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title2)
                                        .foregroundColor(.orange)
                                }
                            }
                            
                            ForEach($rounds) { $round in
                                RoundEditorView(round: $round, roundNumber: rounds.firstIndex(where: { $0.id == round.id })! + 1, onDelete: {
                                    deleteRound(round)
                                })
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
                        
                        // Save Button
                        Button(action: saveSession) {
                            Text("Save Session")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.orange)
                                )
                        }
                        .padding(.bottom, 32)
                    }
                    .padding()
                }
            }
            .navigationTitle("Add Sauna Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.orange)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    private func addRound() {
        rounds.append(EditableRound())
    }
    
    private func deleteRound(_ round: EditableRound) {
        rounds.removeAll { $0.id == round.id }
        if rounds.isEmpty {
            rounds.append(EditableRound())
        }
    }
    
    private func saveSession() {
        // Convert EditableRounds to SaunaRounds
        let saunaRounds = rounds.map { editableRound -> SaunaRound in
            let breakAfter: SaunaBreak? = editableRound.hasBreak ? SaunaBreak(
                duration: TimeInterval(editableRound.breakDuration * 60),
                glassesOfWater: editableRound.glassesOfWater
            ) : nil
            
            return SaunaRound(
                duration: TimeInterval(editableRound.duration * 60),
                breakAfter: breakAfter
            )
        }
        
        // Create session
        let session = HotSession(
            date: sessionDate,
            rounds: saunaRounds,
            temperature: temperature
        )
        
        // Add to store
        store.addSession(session)
        
        // Update hydration tracking
        // 1. Deduct water lost from each round (400ml per round)
        hydrationManager.recordSaunaRounds(count: rounds.count)
        
        // 2. Add water consumed during breaks (200ml per glass)
        let totalGlasses = rounds.reduce(0) { total, round in
            total + (round.hasBreak ? round.glassesOfWater : 0)
        }
        if totalGlasses > 0 {
            hydrationManager.addWater(glasses: totalGlasses)
        }
        
        dismiss()
    }
}

// MARK: - Editable Round Model
struct EditableRound: Identifiable {
    let id = UUID()
    var duration: Int = 10 // minutes
    var hasBreak: Bool = true
    var breakDuration: Int = 5 // minutes
    var glassesOfWater: Int = 1
}

// MARK: - Round Editor View
struct RoundEditorView: View {
    @Binding var round: EditableRound
    let roundNumber: Int
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Round \(roundNumber)")
                    .font(.headline)
                    .foregroundColor(.orange)
                
                Spacer()
                
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
            
            // Round Duration
            VStack(alignment: .leading, spacing: 4) {
                Text("Duration")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Stepper("\(round.duration) min", value: $round.duration, in: 5...20)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(red: 8/255, green: 31/255, blue: 44/255).opacity(0.5))
                    )
            }
            
            // Break Toggle
            Toggle("Break after round", isOn: $round.hasBreak)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(red: 8/255, green: 31/255, blue: 44/255).opacity(0.5))
                )
            
            if round.hasBreak {
                // Break Duration
                VStack(alignment: .leading, spacing: 4) {
                    Text("Break Duration")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Stepper("\(round.breakDuration) min", value: $round.breakDuration, in: 1...15)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color(red: 8/255, green: 31/255, blue: 44/255).opacity(0.5))
                        )
                }
                
                // Water Consumption
                VStack(alignment: .leading, spacing: 4) {
                    Text("Water Consumed (glasses)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Stepper("\(round.glassesOfWater) glass\(round.glassesOfWater == 1 ? "" : "es")", value: $round.glassesOfWater, in: 0...5)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color(red: 8/255, green: 31/255, blue: 44/255).opacity(0.5))
                        )
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.black.opacity(0.3))
        )
    }
}

#Preview {
    AddSaunaSessionView()
}
