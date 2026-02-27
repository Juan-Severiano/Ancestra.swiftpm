import SwiftUI
import TipKit

struct ContentView: View {
    @StateObject private var viewModel = FamilyTreeViewModel()
    
    @GestureState private var magnificationAmount: CGFloat = 1.0
    @GestureState private var dragAmount: CGSize = .zero
    @State private var didCenterTree = false
    @State private var headerScale: CGFloat = 1.0
    @State private var headerOpacity: Double = 1.0
    @State private var hasInteracted = false
    
    var body: some View {
        ZStack {
            if viewModel.showingOnboarding {
                OnboardingView(
                    onComplete: { name, year, bio, photo in
                        viewModel.addRootMember(name: name, yearBorn: year, bio: bio, photo: photo)
                        viewModel.completeOnboarding()
                    },
                    onSkip: {
                        viewModel.completeOnboarding()
                    }
                )
            } else if viewModel.members.isEmpty {
                emptyStateView
            } else {
                mainTreeView
            }
        }
        .sheet(isPresented: $viewModel.showingDetailModal) {
            if let selectedMember = viewModel.selectedMember {
                MemberDetailModalView(member: selectedMember, viewModel: viewModel)
            }
        }
        .sheet(isPresented: $viewModel.showingAddMemberSheet) {
            if let context = viewModel.addMemberContext,
               let member = viewModel.members.first(where: { $0.id == context.memberId })
            {
                AddMemberSheet(relationType: context.relationType) { name, yearBorn, yearPassed, bio, photo in
                    viewModel.addMember(
                        name: name,
                        yearBorn: yearBorn,
                        yearPassed: yearPassed,
                        bio: bio,
                        photo: photo,
                        relatedTo: member,
                        relationType: context.relationType
                    )
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        ZStack {
            VintageBackgroundView()
            VStack(spacing: 30) {
                Image(systemName: "person.crop.circle.badge.plus")
                    .font(.system(size: 80))
                    .foregroundColor(Color(red: 0.6, green: 0.5, blue: 0.4))
                Text("Start Your Tree")
                    .font(.system(.largeTitle, design: .serif, weight: .bold))
                    .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.2))
                Text("Tap to add yourself")
                    .font(.system(.body, design: .serif))
                    .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.35))
            }
        }
    }
    
    private var mainTreeView: some View {
        ZStack {
            VintageBackgroundView()
            
            GeometryReader { geometry in
                ZStack {
                    ConnectionLinesView(
                        connections: viewModel.getConnections(),
                        scale: viewModel.scale * magnificationAmount,
                        offset: CGSize(
                            width: viewModel.offset.width + dragAmount.width,
                            height: viewModel.offset.height + dragAmount.height
                        )
                    )
                    .offset(
                        x: viewModel.offset.width + dragAmount.width,
                        y: viewModel.offset.height + dragAmount.height
                    )
                    .scaleEffect(viewModel.scale * magnificationAmount)
                    
                    ForEach(viewModel.members) { member in
                        if let position = viewModel.positions[member.id] {
                            FamilyNodeView(
                                member: member,
                                isSelected: viewModel.selectedMember?.id == member.id,
                                viewModel: viewModel
                            )
                            .position(position)
                            .offset(
                                x: viewModel.offset.width + dragAmount.width,
                                y: viewModel.offset.height + dragAmount.height
                            )
                            .scaleEffect(viewModel.scale * magnificationAmount)
                            .onTapGesture {
                                handleNodeTap(member)
                            }
                            .onLongPressGesture(minimumDuration: 0.5) {
                                handleNodeLongPress(member)
                            }
                        }
                    }
                }
                .frame(width: geometry.size.width, height: geometry.size.height)
                .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                .onAppear {
                    if !didCenterTree {
                        let positions = viewModel.positions.values
                        if !positions.isEmpty {
                            let minX = positions.map { $0.x }.min() ?? 0
                            let maxX = positions.map { $0.x }.max() ?? 0
                            let minY = positions.map { $0.y }.min() ?? 0
                            let maxY = positions.map { $0.y }.max() ?? 0
                            let treeCenter = CGPoint(x: (minX + maxX) / 2, y: (minY + maxY) / 2)
                            let canvasCenter = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
                            viewModel.offset = CGSize(
                                width: canvasCenter.x - treeCenter.x,
                                height: canvasCenter.y - treeCenter.y
                            )
                        }
                        didCenterTree = true
                    }
                }
            }
            .gesture(
                DragGesture()
                    .updating($dragAmount) { value, state, _ in
                        state = value.translation
                        
                        if !hasInteracted {
                            withAnimation(.easeOut(duration: 0.3)) {
                                hasInteracted = true
                                headerScale = 0.7
                                headerOpacity = 0.8
                            }
                        }
                    }
                    .onEnded { value in
                        viewModel.offset.width += value.translation.width
                        viewModel.offset.height += value.translation.height
                        NavigationTip().invalidate(reason: .actionPerformed)
                    }
            )
            .gesture(
                MagnificationGesture()
                    .updating($magnificationAmount) { value, state, _ in
                        state = value
                        
                        if !hasInteracted {
                            withAnimation(.easeOut(duration: 0.3)) {
                                hasInteracted = true
                                headerScale = 0.7
                                headerOpacity = 0.8
                            }
                        }
                    }
                    .onEnded { value in
                        viewModel.scale *= value
                        viewModel.scale = min(max(viewModel.scale, 0.5), 3.0)
                        NavigationTip().invalidate(reason: .actionPerformed)
                    }
            )
            
            VStack {
                if hasInteracted {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Ancestra")
                                .font(.system(.title3, design: .serif, weight: .bold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.3, green: 0.25, blue: 0.2),
                                            Color(red: 0.4, green: 0.35, blue: 0.3)
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                            
                            Text("Your Family Story")
                                .font(.system(.caption2, design: .serif, weight: .light))
                                .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.35))
                                .italic()
                        }
                        
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .transition(.move(edge: .top).combined(with: .opacity))
                } else {
                    VStack(spacing: 4) {
                        Text("Ancestra")
                            .font(.system(.largeTitle, design: .serif, weight: .bold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Color(red: 0.3, green: 0.25, blue: 0.2),
                                        Color(red: 0.4, green: 0.35, blue: 0.3)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .shadow(color: Color.white.opacity(0.5), radius: 1, x: 0, y: 1)
                        
                        Text("Your Family Story")
                            .font(.system(.subheadline, design: .serif, weight: .light))
                            .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.35))
                            .italic()
                    }
                    .padding(.top, 50)
                    .transition(.opacity)
                }
                
                Spacer()
            }
            .allowsHitTesting(false)
            .animation(.easeInOut(duration: 0.4), value: hasInteracted)
            
            VStack(spacing: 12) {
                Spacer()
                    .frame(height: 120)
                
                TipView(NavigationTip())
                    .tipViewStyle(VintageTipViewStyle())
                    .transition(.move(edge: .top).combined(with: .opacity))
                
                Spacer()
                
                if !viewModel.members.isEmpty {
                    TipView(AddMemberTip())
                        .tipViewStyle(VintageTipViewStyle())
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                
                if !viewModel.members.isEmpty {
                    TipView(ViewDetailsTip())
                        .tipViewStyle(VintageTipViewStyle())
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .padding(.bottom, 20)
                }
            }
        }
    }
    
    private func handleNodeTap(_ member: FamilyMember) {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        
        withAnimation(.easeInOut(duration: 0.3)) {
            if viewModel.selectedMember?.id == member.id {
                viewModel.selectedMember = nil
            } else {
                viewModel.selectedMember = member
                AddMemberTip().invalidate(reason: .actionPerformed)
            }
        }
    }
    
    private func handleNodeLongPress(_ member: FamilyMember) {
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        
        viewModel.selectedMember = member
        viewModel.showingDetailModal = true
        
        ViewDetailsTip().invalidate(reason: .actionPerformed)
    }
    
    private func dismissDetailCard() {
        withAnimation(.easeInOut(duration: 0.3)) {
            viewModel.selectedMember = nil
        }
    }
}
