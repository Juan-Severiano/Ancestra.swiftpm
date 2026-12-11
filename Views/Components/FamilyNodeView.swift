import SwiftUI

struct FamilyNodeView: View {
    let member: FamilyMember
    let isSelected: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle().fill(AncestraStyle.background).frame(width: 92, height: 92)
                Circle().strokeBorder(isSelected ? AncestraStyle.accent : AncestraStyle.branch.opacity(0.55), lineWidth: isSelected ? 2.5 : 1)
                    .frame(width: 88, height: 88)
                MemberAvatar(name: member.name, filename: member.photoFilename, size: 76)
                BotanicalLeaf().fill(AncestraStyle.foliage).frame(width: 21, height: 12)
                    .rotationEffect(.degrees(-20)).offset(x: -38, y: 29)
                BotanicalLeaf().fill(AncestraStyle.foliageLight).frame(width: 18, height: 11)
                    .rotationEffect(.degrees(120)).offset(x: 37, y: 30)
            }
            VStack(spacing: 3) {
                Text(member.name).font(AncestraStyle.title(.headline))
                    .lineLimit(2).fixedSize(horizontal: false, vertical: true).multilineTextAlignment(.center)
                Text(member.shortLifespan).font(.caption).foregroundStyle(AncestraStyle.secondary).lineLimit(1)
            }
            .padding(.horizontal, 6).padding(.vertical, 3)
            .background(AncestraStyle.background.opacity(0.94), in: RoundedRectangle(cornerRadius: 8))
        }
        .frame(width: 172, height: 172, alignment: .top)
        .foregroundStyle(AncestraStyle.ink)
        .scaleEffect(appeared || reduceMotion ? 1 : 0.88, anchor: .top)
        .opacity(appeared || reduceMotion ? 1 : 0)
        .onAppear { appeared = true }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.65).delay(0.25), value: appeared)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(member.name), \(member.lifespan)")
    }
}
