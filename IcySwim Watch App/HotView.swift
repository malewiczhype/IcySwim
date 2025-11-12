import SwiftUI

struct HotView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                // Same background as other views
                Image("phoneBG")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .ignoresSafeArea()
                
                // Empty for now - content to be added later
                VStack {
                    Text("Hot")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Coming Soon")
                        .font(.headline)
                        .foregroundColor(.gray)
                        .padding(.top, 8)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    HotView()
}