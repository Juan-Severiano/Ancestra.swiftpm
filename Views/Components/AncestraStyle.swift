import SwiftUI

enum AncestraStyle {
    static func title(_ style: Font.TextStyle = .largeTitle) -> Font {
        switch style {
        case .largeTitle: .custom("Fraunces-Regular", size: 34, relativeTo: .largeTitle)
        case .title: .custom("Fraunces-Regular", size: 28, relativeTo: .title)
        case .title2: .custom("Fraunces-Regular", size: 24, relativeTo: .title2)
        default: .custom("Fraunces-SemiBold", size: 18, relativeTo: .headline)
        }
    }
    static let background = adaptive(0xF6F3EB, 0x181E1B)
    static let surface = adaptive(0xFFFDFA, 0x242C27)
    static let ink = adaptive(0x253B31, 0xF1EFE7)
    static let secondary = adaptive(0x61685F, 0xB9C4B9)
    static let accent = adaptive(0x355B46, 0xBCD9B7)
    static let onAccent = adaptive(0xFFFFFF, 0x1C3326)
    static let softAccent = adaptive(0xE5EBDE, 0x344638)
    static let line = adaptive(0xB9C5B5, 0x647A66)
    static let branch = adaptive(0x8D7958, 0x8C9D7D)
    static let foliage = adaptive(0x7C9665, 0x8EAD79)
    static let foliageLight = adaptive(0xABB98B, 0xB7C99A)

    private static func adaptive(_ light: UInt, _ dark: UInt) -> Color {
        Color(uiColor: UIColor { traits in
            let value = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((value >> 16) & 255) / 255,
                           green: CGFloat((value >> 8) & 255) / 255,
                           blue: CGFloat(value & 255) / 255, alpha: 1)
        })
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.headline)
            .frame(maxWidth: .infinity, minHeight: 52)
            .foregroundStyle(AncestraStyle.onAccent)
            .background(AncestraStyle.accent, in: RoundedRectangle(cornerRadius: 16))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

struct MemberAvatar: View {
    let name: String
    var filename: String?
    var image: UIImage?
    var size: CGFloat = 64
    @State private var savedImage: UIImage?

    var body: some View {
        Group {
            if let photo = image ?? savedImage {
                Image(uiImage: photo).resizable().scaledToFill()
            } else {
                Circle().fill(AncestraStyle.softAccent).overlay {
                    Text(name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined())
                        .font(.system(size: size * 0.31, weight: .medium, design: .serif))
                        .foregroundStyle(AncestraStyle.ink)
                }
            }
        }
        .frame(width: size, height: size).clipShape(Circle())
        .overlay(Circle().strokeBorder(.primary.opacity(0.1), lineWidth: 1))
        .accessibilityHidden(true)
        .task(id: filename) { savedImage = filename.flatMap { DataManager.shared.loadPhoto($0) } }
    }
}

struct FamilyIllustration: View {
    var body: some View {
        ZStack {
            Circle().fill(AncestraStyle.softAccent.opacity(0.65)).frame(width: 220, height: 220)
            Path { path in
                path.move(to: CGPoint(x: 78, y: 68))
                path.addLine(to: CGPoint(x: 78, y: 112))
                path.addLine(to: CGPoint(x: 202, y: 112))
                path.addLine(to: CGPoint(x: 202, y: 68))
                path.move(to: CGPoint(x: 140, y: 112))
                path.addLine(to: CGPoint(x: 140, y: 170))
            }.stroke(AncestraStyle.line, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            emblem("leaf", x: 78, y: 68)
            emblem("sun.max", x: 202, y: 68)
            emblem("heart", x: 140, y: 178)
        }.frame(width: 280, height: 250).accessibilityHidden(true)
    }

    private func emblem(_ symbol: String, x: CGFloat, y: CGFloat) -> some View {
        Image(systemName: symbol).font(.system(size: 27))
            .foregroundStyle(AncestraStyle.accent).frame(width: 76, height: 76)
            .background(AncestraStyle.surface, in: Circle())
            .overlay(Circle().strokeBorder(AncestraStyle.line, lineWidth: 1))
            .position(x: x, y: y)
    }
}
