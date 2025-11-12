import SwiftUI
import Combine

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var currentScreen: AppScreen = .history
    @State private var hotScreen: HotScreen = .main
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Cold Tab (formerly History)
            Group {
                switch currentScreen {
                case .history:
                    HistoryView(
                        navigateToProfile: {
                            currentScreen = .profile
                        },
                        navigateToExplore: {
                            currentScreen = .exploreCold
                        }
                    )
                case .profile:
                    UserProfileView(navigateBack: {
                        currentScreen = .history
                    })
                case .exploreCold:
                    ExploreColdView(navigateBack: {
                        currentScreen = .history
                    })
                }
            }
            .tabItem {
                Label("Cold", image: "sessions")
            }
            .tag(0)
            
            // Hot Tab
            Group {
                switch hotScreen {
                case .main:
                    HotView(
                        navigateToProfile: {
                            hotScreen = .profile
                        },
                        navigateToExplore: {
                            hotScreen = .exploreHot
                        }
                    )
                case .profile:
                    UserProfileView(navigateBack: {
                        hotScreen = .main
                    })
                case .exploreHot:
                    ExploreHotView(navigateBack: {
                        hotScreen = .main
                    })
                }
            }
            .tabItem {
                Label("Hot", image: "hot")
            }
            .tag(1)
        }
        .tint(.cyan) // Accent color for selected tab
        .animation(.easeInOut(duration: 0.3), value: currentScreen)
        .animation(.easeInOut(duration: 0.3), value: hotScreen)
        .onChange(of: selectedTab) { oldValue, newValue in
            // Reset to main screen when switching tabs
            if newValue == 0 {
                currentScreen = .history
            } else if newValue == 1 {
                hotScreen = .main
            }
        }
        .onAppear {
            configureTabBarTexture()
        }
    }
    
    private func configureTabBarTexture() {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemChromeMaterial)
        
        if let buttonBGImage = UIImage(named: "buttonBG") {
            // Create the texture with opacity using UIGraphicsImageRenderer
            let renderer = UIGraphicsImageRenderer(size: buttonBGImage.size)
            let textureWithOpacity = renderer.image { context in
                context.cgContext.setAlpha(0.5)
                buttonBGImage.draw(at: .zero)
            }
            
            // Apply resizable image with cap insets
            let texture = textureWithOpacity.resizableImage(
                withCapInsets: .init(top: 24, left: 24, bottom: 24, right: 24),
                resizingMode: .tile
            )
            
            appearance.backgroundImage = texture
        }
        
        appearance.shadowColor = .clear
        
        let tabBar = UITabBar.appearance()
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
    }
}

#Preview {
    ContentView()
}
