import SwiftUI
import TipKit

struct NavigationTip: Tip {
    var title: Text { Text("Navigate the Tree") }
    var message: Text? { Text("Drag to move and pinch to zoom") }
    var image: Image? { Image(systemName: "arrow.up.and.down.and.arrow.left.and.right") }
}

struct AddMemberTip: Tip {
    var title: Text { Text("Add Members") }
    var message: Text? { Text("Tap a member to see arrows and add relatives") }
    var image: Image? { Image(systemName: "arrow.up.circle.fill") }
}

struct ViewDetailsTip: Tip {
    var title: Text { Text("View Details") }
    var message: Text? { Text("Press and hold to see full biography") }
    var image: Image? { Image(systemName: "info.circle.fill") }
}

struct VintageTipViewStyle: TipViewStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 12) {
            if let image = configuration.image {
                image
                    .font(.system(size: 24))
                    .foregroundColor(Color(red: 0.6, green: 0.5, blue: 0.4))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                if let title = configuration.title {
                    title
                        .font(.system(.subheadline, design: .serif, weight: .semibold))
                        .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.2))
                }
                
                if let message = configuration.message {
                    message
                        .font(.system(.caption, design: .serif))
                        .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            
            Spacer()
            
            Button(action: {
                configuration.tip.invalidate(reason: .tipClosed)
            }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.35).opacity(0.6))
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(red: 0.98, green: 0.95, blue: 0.88))
                .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
        )
        .padding(.horizontal, 16)
    }
}