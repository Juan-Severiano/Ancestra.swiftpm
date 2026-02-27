import SwiftUI

struct VintageBackgroundView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.96, green: 0.92, blue: 0.84),
                    Color(red: 0.94, green: 0.89, blue: 0.79),
                    Color(red: 0.95, green: 0.91, blue: 0.82)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            RadialGradient(
                colors: [
                    Color.black.opacity(0.02),
                    Color.clear
                ],
                center: .topLeading,
                startRadius: 0,
                endRadius: 400
            )
            
            RadialGradient(
                colors: [
                    Color.black.opacity(0.015),
                    Color.clear
                ],
                center: .bottomTrailing,
                startRadius: 0,
                endRadius: 500
            )
            
            Rectangle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.clear,
                            Color.black.opacity(0.15)
                        ],
                        center: .center,
                        startRadius: 200,
                        endRadius: 600
                    )
                )
        }
        .ignoresSafeArea()
    }
}