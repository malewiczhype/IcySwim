//
//  UserProfileView.swift
//  IcySwim
//
//  Ultra-lightweight version - no blocking operations
//

import SwiftUI
import PhotosUI

struct UserProfileView: View {
    let navigateBack: () -> Void
    
    @ObservedObject private var profileManager = UserProfileManager.shared
    @ObservedObject private var store = SessionStore.shared
    
    @State private var editedUsername = ""
    @State private var isEditingUsername = false
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var showingImagePicker = false
    @FocusState private var usernameFieldFocused: Bool
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Photo
                    VStack(spacing: 20) {
                        Button(action: { showingImagePicker = true }) {
                            if let image = profileManager.profile.profileImage {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 120, height: 120)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(Color.blue, lineWidth: 3))
                            } else {
                                Circle()
                                    .fill(Color.blue.opacity(0.2))
                                    .frame(width: 120, height: 120)
                                    .overlay(
                                        Image(systemName: "camera.fill")
                                            .font(.system(size: 40))
                                            .foregroundColor(.blue)
                                    )
                            }
                        }
                        
                        Text("Tap to change photo")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        // Username
                        if isEditingUsername {
                            VStack(spacing: 12) {
                                TextField("Username", text: $editedUsername)
                                    .textFieldStyle(.roundedBorder)
                                    .font(.title3)
                                    .multilineTextAlignment(.center)
                                    .focused($usernameFieldFocused)
                                    .onAppear {
                                        // Small delay before focusing to prevent blocking
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                            usernameFieldFocused = true
                                        }
                                    }
                                
                                HStack(spacing: 16) {
                                    Button("Cancel") {
                                        isEditingUsername = false
                                        usernameFieldFocused = false
                                        editedUsername = profileManager.profile.username
                                    }
                                    
                                    Button("Save") {
                                        profileManager.updateUsername(editedUsername)
                                        isEditingUsername = false
                                        usernameFieldFocused = false
                                    }
                                    .disabled(editedUsername.isEmpty)
                                    .buttonStyle(.borderedProminent)
                                }
                            }
                            .padding(.horizontal)
                        } else {
                            Button(action: {
                                editedUsername = profileManager.profile.username
                                isEditingUsername = true
                            }) {
                                HStack {
                                    Text(profileManager.profile.username)
                                        .font(.title2)
                                        .fontWeight(.bold)
                                    Image(systemName: "pencil.circle.fill")
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                    }
                    
                    // Streak
                    VStack(spacing: 16) {
                        HStack {
                            Image(systemName: "flame.fill")
                                .font(.largeTitle)
                                .foregroundColor(.orange)
                            Text("\(profileManager.profile.currentStreak)")
                                .font(.system(size: 50, weight: .bold))
                                .foregroundColor(.orange)
                        }
                        Text("Day Streak")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(16)
                    
                    // Stats
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Statistics")
                            .font(.headline)
                        
                        VStack(spacing: 12) {
                            StatRowSimple(label: "Longest Streak", value: "\(profileManager.profile.longestStreak)")
                            Divider()
                            StatRowSimple(label: "Total Sessions", value: "\(store.totalSessions)")
                            Divider()
                            StatRowSimple(label: "Total Time", value: formatTotalTime(store.totalTime))
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                }
                .padding()
            }
            .navigationTitle("Profile")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Back") {
                        navigateBack()
                    }
                }
            }
        }
        .photosPicker(
            isPresented: $showingImagePicker,
            selection: $selectedPhoto,
            matching: .images
        )
        .onChange(of: selectedPhoto) { oldValue, newValue in
            Task.detached(priority: .userInitiated) {
                guard let item = newValue else { return }
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    await profileManager.updatePhoto(image)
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
}

struct StatRowSimple: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
        }
    }
}

#Preview {
    UserProfileView(navigateBack: {})
}
