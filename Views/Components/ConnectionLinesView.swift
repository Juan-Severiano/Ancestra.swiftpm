import SwiftUI

struct TreeBranch: Identifiable {
    let id: String
    let from: CGPoint
    let to: CGPoint
    let width: CGFloat
}

struct GrowingBranchPath: Shape {
    var from: CGPoint
    var to: CGPoint
    var animatableData: AnimatablePair<AnimatablePair<CGFloat, CGFloat>, AnimatablePair<CGFloat, CGFloat>> {
        get { AnimatablePair(AnimatablePair(from.x, from.y), AnimatablePair(to.x, to.y)) }
        set {
            from = CGPoint(x: newValue.first.first, y: newValue.first.second)
            to = CGPoint(x: newValue.second.first, y: newValue.second.second)
        }
    }
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: from)
            let reach = (to.y - from.y) * 0.58
            path.addCurve(to: to, control1: CGPoint(x: from.x, y: from.y + reach),
                          control2: CGPoint(x: to.x, y: to.y - reach * 0.7))
        }
    }
}

struct BotanicalLeaf: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.minY))
            path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.maxY))
        }
    }
}

struct ConnectionLinesView: View {
    let branches: [TreeBranch]
    var body: some View {
        ZStack {
            ForEach(branches) { branch in GrowingBranch(branch: branch) }
        }.accessibilityHidden(true).allowsHitTesting(false)
    }
}

private struct GrowingBranch: View {
    let branch: TreeBranch
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var grown = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            GrowingBranchPath(from: branch.from, to: branch.to)
                .trim(from: 0, to: grown || reduceMotion ? 1 : 0)
                .stroke(AncestraStyle.branch, style: StrokeStyle(lineWidth: branch.width, lineCap: .round))
            ForEach(0..<2) { index in
                let t: CGFloat = index == 0 ? 0.32 : 0.76
                let point = branchPoint(t)
                BotanicalLeaf().fill(index == 0 ? AncestraStyle.foliage : AncestraStyle.foliageLight)
                    .frame(width: 22, height: 12)
                    .rotationEffect(.degrees(index == 0 ? -32 : 118))
                    .scaleEffect(grown || reduceMotion ? 1 : 0.01, anchor: .bottomLeading)
                    .opacity(grown || reduceMotion ? 1 : 0)
                    .position(x: point.x + (index == 0 ? -9 : 9), y: point.y)
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.6).delay(0.45 + Double(index) * 0.18), value: grown)
            }
        }
        .onAppear { grown = true }
        .animation(reduceMotion ? nil : .easeOut(duration: 1.1), value: grown)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.6), value: branch.from)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.6), value: branch.to)
    }

    private func branchPoint(_ t: CGFloat) -> CGPoint {
        let reach = (branch.to.y - branch.from.y) * 0.58
        let c1 = CGPoint(x: branch.from.x, y: branch.from.y + reach)
        let c2 = CGPoint(x: branch.to.x, y: branch.to.y - reach * 0.7)
        let u = 1 - t
        return CGPoint(x: u*u*u*branch.from.x + 3*u*u*t*c1.x + 3*u*t*t*c2.x + t*t*t*branch.to.x,
                       y: u*u*u*branch.from.y + 3*u*u*t*c1.y + 3*u*t*t*c2.y + t*t*t*branch.to.y)
    }
}
