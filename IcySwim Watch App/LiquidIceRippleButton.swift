import SwiftUI

// MARK: - Liquid Ice Ripple Button Component
struct LiquidIceRippleButton: View {
    // Required properties
    let title: String
    let action: () -> Void
    
    // Optional customization
    var systemImage: String? = nil
    var textureName: String = "buttonBG"
    var glassOpacity: Double = 0.3
    var textureBlendMode: BlendMode = .softLight
    var cornerRadius: CGFloat = 250
    var height: CGFloat = 88
    var fontSize: CGFloat = 20
    var fontWeight: Font.Weight = .semibold
    var horizontalPadding: CGFloat = 32
    var scaleOnPress: CGFloat = 1.1
    
    // Ripple customization
    var rippleHeight: CGFloat = 88
    var rippleCount: Int = 3
    var rippleDelay: Double = 0.1
    var rippleDuration: Double = 1.2
    var rippleScale: CGFloat = 1.5
    var rippleMaxBlur: CGFloat = 8
    var rippleColor: Color = .white
    var rippleLineWidth: CGFloat = 2
    var rippleOpacity: Double = 0.8
    var enableRipple: Bool = true
    
    // State
    @State private var isPressed = false
    @State private var ripples: [RippleEffect] = []
    
    var body: some View {
        Button(action: {
            if enableRipple {
                triggerRipple()
            }
            action()
        }) {
            HStack(spacing: 8) {
                if let systemImage = systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: fontSize, weight: fontWeight))
                }
                Text(title)
                    .font(.system(size: fontSize, weight: fontWeight))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, horizontalPadding)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 250, style: .continuous)
                        .glassEffect(.regular)
                    
                    // Button texture PNG overlay
                    Image(textureName)
                        .resizable()
                        .scaledToFill()
                        .scaleEffect(isPressed ? scaleOnPress : 1.0)
                        .blendMode(textureBlendMode)
                        .clipShape(RoundedRectangle(cornerRadius: 250, style: .continuous))
                        .allowsHitTesting(false)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
                }
            )
            .overlay(
                // Ripple effects
                ZStack {
                    ForEach(ripples) { ripple in
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(rippleColor.opacity(ripple.opacity), lineWidth: rippleLineWidth)
                            .blur(radius: ripple.blur)
                            .scaleEffect(ripple.scale)
                            .opacity(ripple.opacity)
                            
                    }
                }
            )
        }
        .tint(.clear)
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    isPressed = true
                }
                .onEnded { _ in
                    isPressed = false
                }
        )
    }
    
    private func triggerRipple() {
        // Create multiple ripples with staggered timing
        for i in 0..<rippleCount {
            let ripple = RippleEffect(
                delay: Double(i) * rippleDelay,
                initialOpacity: rippleOpacity
            )
            ripples.append(ripple)
            
            // Animate the ripple
            withAnimation(.easeOut(duration: rippleDuration).delay(Double(i) * rippleDelay)) {
                if let index = ripples.firstIndex(where: { $0.id == ripple.id }) {
                    ripples[index].scale = rippleScale
                    ripples[index].opacity = 0
                    ripples[index].blur = rippleMaxBlur
                }
            }
            
            // Remove ripple after animation
            DispatchQueue.main.asyncAfter(deadline: .now() + rippleDuration + Double(i) * rippleDelay + 0.1) {
                ripples.removeAll { $0.id == ripple.id }
            }
        }
    }
}

// MARK: - Ripple Effect Model
private struct RippleEffect: Identifiable {
    let id = UUID()
    let delay: Double
    var scale: CGFloat = 1.0
    var opacity: Double
    var blur: CGFloat = 0
    
    init(delay: Double, initialOpacity: Double) {
        self.delay = delay
        self.opacity = initialOpacity
    }
}

// MARK: - Platform-Specific Presets
extension LiquidIceRippleButton {
    /// Preset for iPhone
    static func iPhone(
        _ title: String,
        systemImage: String? = nil,
        rippleColor: Color = .white,
        action: @escaping () -> Void
    ) -> LiquidIceRippleButton {
        LiquidIceRippleButton(
            title: title,
            action: action,
            systemImage: systemImage,
            glassOpacity: 0.3,
            cornerRadius: 44,
            height: 88,
            fontSize: 20,
            horizontalPadding: 32,
            rippleColor: rippleColor
        )
    }
    
    /// Preset for Apple Watch
    static func watch(
        _ title: String,
        systemImage: String? = nil,
        rippleColor: Color = .white,
        action: @escaping () -> Void
    ) -> LiquidIceRippleButton {
        LiquidIceRippleButton(
            title: title,
            action: action,
            systemImage: systemImage,
            glassOpacity: 0.3,
            cornerRadius: 22,
            height: 44,
            fontSize: 14,
            fontWeight: Font.Weight.semibold,
            horizontalPadding: 16,
            rippleCount: 3,
            rippleDelay: 0.1,
            rippleDuration: 1.2,
            rippleScale: 1.5,
            rippleColor: rippleColor
        )
    }
}
