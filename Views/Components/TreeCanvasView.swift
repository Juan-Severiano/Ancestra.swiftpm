import SwiftUI

struct TreeCanvasView: View {
    @ObservedObject var viewModel: FamilyTreeViewModel
    var selectedID: UUID?
    let onSelect: (FamilyMember) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @GestureState private var drag: CGSize = .zero
    @GestureState private var pinch: CGFloat = 1
    @State private var scale: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var viewport: CGSize = .zero

    private var branches: [TreeBranch] {
        var result: [TreeBranch] = []
        let groups = Dictionary(grouping: viewModel.members.filter { !$0.parentIds.isEmpty }) {
            $0.parentIds.map(\.uuidString).sorted().joined(separator: ":")
        }
        for (key, children) in groups {
            let parents = children[0].parentIds.compactMap { viewModel.positions[$0] }
            let childPoints = children.compactMap { viewModel.positions[$0.id] }
            guard !parents.isEmpty, !childPoints.isEmpty else { continue }
            let parentX = parents.map(\.x).reduce(0, +) / CGFloat(parents.count)
            let childX = childPoints.map(\.x).reduce(0, +) / CGFloat(childPoints.count)
            let junction = CGPoint(x: (parentX + childX) / 2,
                                   y: ((parents.map(\.y).max() ?? 0) + (childPoints.map(\.y).min() ?? 0)) / 2 - 40)
            for child in children {
                if let point = viewModel.positions[child.id] {
                    result.append(TreeBranch(id: "\(child.id)-stem", from: CGPoint(x: point.x, y: point.y - 40), to: junction, width: 7))
                }
            }
            for parentID in children[0].parentIds {
                if let point = viewModel.positions[parentID] {
                    result.append(TreeBranch(id: "\(key)-\(parentID)", from: junction, to: CGPoint(x: point.x, y: point.y - 40), width: 4.5))
                }
            }
        }
        // Explicit siblings remain connected even before their parents are known.
        for member in viewModel.members where member.parentIds.isEmpty {
            for siblingID in member.siblingIds ?? [] where member.id.uuidString < siblingID.uuidString {
                if let from = viewModel.positions[member.id], let to = viewModel.positions[siblingID] {
                    result.append(TreeBranch(id: "sibling-\(member.id)-\(siblingID)",
                                             from: CGPoint(x: from.x, y: from.y - 40), to: CGPoint(x: to.x, y: to.y - 40), width: 4))
                }
            }
        }
        if let lowestGeneration = viewModel.members.map(\.generation).max() {
            let tips = viewModel.members.filter { $0.generation == lowestGeneration }.compactMap { viewModel.positions[$0.id] }
            if !tips.isEmpty {
                let centerX = tips.map(\.x).reduce(0, +) / CGFloat(tips.count)
                let bottomY = tips.map(\.y).max() ?? 0
                let fork = CGPoint(x: centerX, y: bottomY + 65)
                result.insert(TreeBranch(id: "family-trunk", from: CGPoint(x: centerX, y: bottomY + 165), to: fork, width: 15), at: 0)
                for (index, point) in tips.enumerated() {
                    result.append(TreeBranch(id: "root-tip-\(index)", from: fork,
                                             to: CGPoint(x: point.x, y: point.y - 40), width: 7))
                }
            }
        }
        return result
    }

    var body: some View {
        GeometryReader { geometry in
            let liveScale = min(max(scale * pinch, 0.15), 2.5)
            let liveRatio = liveScale / scale
            ZStack(alignment: .topLeading) {
                AncestraStyle.background
                RadialGradient(colors: [AncestraStyle.softAccent.opacity(0.5), .clear], center: .center,
                               startRadius: 20, endRadius: max(geometry.size.width, geometry.size.height) * 0.7)
                    .accessibilityHidden(true)
                ZStack(alignment: .topLeading) {
                    ConnectionLinesView(branches: branches)
                    ForEach(viewModel.members) { member in
                        if let position = viewModel.positions[member.id] {
                            Button { onSelect(member) } label: {
                                FamilyNodeView(member: member, isSelected: selectedID == member.id)
                            }
                            .buttonStyle(.plain).accessibilityHint("Choose this person to add a relative or read their story")
                            .position(position)
                            .animation(reduceMotion ? nil : .easeInOut(duration: 0.6), value: position)
                        }
                    }
                }
                .frame(width: geometry.size.width, height: geometry.size.height, alignment: .topLeading)
                .dynamicTypeSize(.medium)
                .scaleEffect(liveScale, anchor: .topLeading)
                .offset(x: geometry.size.width / 2 - (geometry.size.width / 2 - offset.width) * liveRatio + drag.width,
                        y: geometry.size.height / 2 - (geometry.size.height / 2 - offset.height) * liveRatio + drag.height)
            }
            .contentShape(Rectangle()).clipped()
            .gesture(DragGesture().updating($drag) { value, state, _ in state = value.translation }
                .onEnded { offset.width += $0.translation.width; offset.height += $0.translation.height })
            .simultaneousGesture(MagnificationGesture().updating($pinch) { value, state, _ in state = value }
                .onEnded { zoom(to: scale * $0) })
            .onAppear { viewport = geometry.size; fit() }
            .onChange(of: geometry.size) { _, size in viewport = size; fit() }
            .onChange(of: viewModel.members.count) {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.6)) { fit() }
            }
            .onChange(of: selectedID) { _, id in
                guard let id, let point = viewModel.positions[id] else { return }
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.45)) {
                    scale = max(scale, 0.85)
                    offset = CGSize(width: viewport.width / 2 - point.x * scale,
                                    height: viewport.height * 0.4 - point.y * scale)
                }
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if selectedID == nil { controls.padding(20) }
        }
    }

    private var controls: some View {
        HStack(spacing: 0) {
            Button { zoom(to: scale / 1.25) } label: { Image(systemName: "minus").frame(width: 44, height: 44) }
                .accessibilityLabel("Zoom out")
            Button(action: fit) { Image(systemName: "scope").frame(width: 44, height: 44) }
                .accessibilityLabel("Fit tree on screen")
            Button { zoom(to: scale * 1.25) } label: { Image(systemName: "plus").frame(width: 44, height: 44) }
                .accessibilityLabel("Zoom in")
        }
        .background(.regularMaterial, in: Capsule())
        .overlay(Capsule().strokeBorder(AncestraStyle.line.opacity(0.4)))
    }

    private func zoom(to proposed: CGFloat) {
        let next = min(max(proposed, 0.15), 2.5)
        let ratio = next / scale
        offset = CGSize(width: viewport.width / 2 - (viewport.width / 2 - offset.width) * ratio,
                        height: viewport.height / 2 - (viewport.height / 2 - offset.height) * ratio)
        scale = next
    }

    private func fit() {
        let points = Array(viewModel.positions.values)
        guard let first = points.first, viewport.width > 0, viewport.height > 0 else { return }
        let minX = points.map(\.x).min() ?? first.x
        let maxX = points.map(\.x).max() ?? first.x
        let minY = points.map(\.y).min() ?? first.y
        let maxY = points.map(\.y).max() ?? first.y
        let top: CGFloat = 88
        let bottom: CGFloat = 100
        let availableHeight = max(100, viewport.height - top - bottom)
        scale = max(0.15, min(1, min((viewport.width - 32) / (maxX - minX + 172), availableHeight / (maxY - minY + 230))))
        offset = CGSize(width: viewport.width / 2 - (minX + maxX) / 2 * scale,
                        height: top + availableHeight / 2 - (minY + maxY + 58) / 2 * scale)
    }
}
