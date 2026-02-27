import SwiftUI

struct VintageDetailCardView: View {
    let member: FamilyMember
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(member.name)
                    .font(.system(.title2, design: .serif, weight: .semibold))
                    .foregroundColor(Color(red: 0.25, green: 0.2, blue: 0.15))
            }
            
            Divider()
                .background(Color(red: 0.6, green: 0.5, blue: 0.4))
            
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(Color(red: 0.6, green: 0.5, blue: 0.4))
                Text(member.lifespan)
                    .font(.system(.subheadline, design: .serif))
                    .foregroundColor(Color(red: 0.35, green: 0.3, blue: 0.25))
            }
            
            if !member.bio.isEmpty {
                Text(member.bio)
                    .font(.system(.body, design: .serif))
                    .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.2))
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Button(action: onDismiss) {
                Text("Close")
                    .font(.system(.footnote, design: .serif, weight: .medium))
                    .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.35))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(red: 0.88, green: 0.83, blue: 0.75))
                    )
            }
        }
        .padding(20)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.98, green: 0.95, blue: 0.88),
                                Color(red: 0.96, green: 0.92, blue: 0.84)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(
                        Color(red: 0.7, green: 0.6, blue: 0.5),
                        lineWidth: 1
                    )
            }
        )
        .shadow(color: Color.black.opacity(0.3), radius: 20, x: 0, y: 10)
        .frame(maxWidth: 320)
        .transition(.scale.combined(with: .opacity))
    }
}