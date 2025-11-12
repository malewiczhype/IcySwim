import SwiftUI

struct LearnView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                // Same background as History
                Image("phoneBG")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .ignoresSafeArea()
                /*
                ScrollView {
                    VStack(spacing: 24) {
                        // Custom title
                        HStack {
                            Text("Learn")
                                .font(.system(size: 40, weight: .bold))
                            Spacer()
                        }
                        .padding(.horizontal)
                        .padding(.top, 20)
                        
                        // Content sections
                        VStack(spacing: 16) {
                            LearnCardView(
                                icon: "snowflake",
                                title: "Benefits of Cold Exposure",
                                description: "Discover the science-backed benefits of cold water immersion",
                                color: .blue
                            )
                            
                            LearnCardView(
                                icon: "heart.fill",
                                title: "Safety Guidelines",
                                description: "Learn how to practice cold exposure safely and effectively",
                                color: .red
                            )
                            
                            LearnCardView(
                                icon: "figure.pool.swim",
                                title: "Techniques & Methods",
                                description: "Master different cold exposure techniques and protocols",
                                color: .cyan
                            )
                            
                            LearnCardView(
                                icon: "chart.line.uptrend.xyaxis",
                                title: "Progressive Adaptation",
                                description: "Build your cold tolerance gradually and safely",
                                color: .green
                            )
                            
                            LearnCardView(
                                icon: "brain.head.profile",
                                title: "Mental Benefits",
                                description: "Understand the psychological advantages of cold therapy",
                                color: .purple
                            )
                            
                            LearnCardView(
                                icon: "wind",
                                title: "Breathing Techniques",
                                description: "Learn breathing methods to enhance your practice",
                                color: .orange
                            )
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 32)
                    }
                } .padding(.top, 125)
                 */
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .overlay(alignment: .topTrailing) {
                // Unified header component on top right
                UnifiedHeaderView(navigateToProfile: {
                    // TODO: Add navigation to profile for Learn view
                })
                .padding(.horizontal, 16)
                .padding(.top, 60)
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Learn Card Component

struct LearnCardView: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        Button(action: {
            // TODO: Navigate to detailed article
        }) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: 56, height: 56)
                    
                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundColor(color)
                }
                
                // Text content
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer()
                
                // Chevron
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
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
            .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    LearnView()
}
