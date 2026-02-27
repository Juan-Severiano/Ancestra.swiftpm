import SwiftUI

struct FamilyNodeView: View {
    let member: FamilyMember
    let isSelected: Bool
    let viewModel: FamilyTreeViewModel
    
    @State private var hasAppeared = false
    @State private var showingActions = false
    @State private var memberPhoto: UIImage?
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.75, green: 0.65, blue: 0.45),
                                Color(red: 0.65, green: 0.55, blue: 0.40),
                                Color(red: 0.70, green: 0.60, blue: 0.45)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 110, height: 110)
                    .shadow(color: Color.black.opacity(0.4), radius: 8, x: 0, y: 4)
                
                RoundedRectangle(cornerRadius: 6)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.95, green: 0.92, blue: 0.85),
                                Color(red: 0.92, green: 0.88, blue: 0.80)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 96, height: 96)
                
                Group {
                    if let photo = memberPhoto {
                        Image(uiImage: photo)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 88, height: 88)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                    } else {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(red: 0.85, green: 0.80, blue: 0.70))
                            .frame(width: 88, height: 88)
                            .overlay(
                                Image(systemName: "person.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3).opacity(0.4))
                            )
                    }
                }
                
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color(red: 0.85, green: 0.75, blue: 0.55).opacity(0.6),
                                Color.clear,
                                Color(red: 0.55, green: 0.45, blue: 0.35).opacity(0.4)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2
                    )
                    .frame(width: 110, height: 110)
                
                if isSelected && showingActions {
                    actionButtons
                }
            }
            .scaleEffect(isSelected ? 1.08 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
            
            ZStack {
                RoundedRectangle(cornerRadius: 4)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.95, green: 0.92, blue: 0.82),
                                Color(red: 0.92, green: 0.88, blue: 0.78)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 110, height: 32)
                    .shadow(color: Color.black.opacity(0.25), radius: 3, x: 0, y: 2)
                
                RoundedRectangle(cornerRadius: 4)
                    .strokeBorder(Color(red: 0.65, green: 0.55, blue: 0.40), lineWidth: 1.5)
                    .frame(width: 110, height: 32)
                
                Text(member.name)
                    .font(.system(size: 12, weight: .semibold, design: .serif))
                    .foregroundColor(Color(red: 0.2, green: 0.15, blue: 0.1))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .frame(width: 100)
            }
            .offset(y: -4)
        }
        .frame(width: 120, height: 150)
        .scaleEffect(hasAppeared ? 1.0 : 0.3)
        .opacity(hasAppeared ? 1.0 : 0.0)
        .onAppear {
            if let photoFilename = member.photoFilename {
                memberPhoto = DataManager.shared.loadPhoto(photoFilename)
            }
            
            let delay = Double.random(in: 0.0...0.2)
            withAnimation(.spring(response: 0.5, dampingFraction: 0.75).delay(delay)) {
                hasAppeared = true
            }
        }
        .onChange(of: isSelected) { _, newValue in
            if newValue {
                withAnimation(.easeInOut(duration: 0.2).delay(0.1)) {
                    showingActions = true
                }
            } else {
                showingActions = false
            }
        }
    }
    
    private var actionButtons: some View {
        ZStack {
            VStack(spacing: 4) {
                Text("Parent")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.2))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill(Color(red: 0.98, green: 0.95, blue: 0.88).opacity(0.95))
                            .shadow(color: Color.black.opacity(0.2), radius: 2, x: 0, y: 1)
                    )
                    .offset(y: -90)
                
                actionButton(icon: "arrow.up.circle.fill", offset: CGPoint(x: 0, y: -90))
                    .onTapGesture {
                        viewModel.addMemberContext = (member.id, .parent)
                        viewModel.showingAddMemberSheet = true
                    }
            }
            
            VStack(spacing: 4) {
                Spacer()
                
                actionButton(icon: "arrow.right.circle.fill", offset: CGPoint(x: 90, y: 0))
                    .onTapGesture {
                        viewModel.addMemberContext = (member.id, .sibling)
                        viewModel.showingAddMemberSheet = true
                    }
                
                Text("Sibling")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.2))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill(Color(red: 0.98, green: 0.95, blue: 0.88).opacity(0.95))
                            .shadow(color: Color.black.opacity(0.2), radius: 2, x: 0, y: 1)
                    )
                    .offset(x: 90)
            }
            
            VStack(spacing: 4) {
                Spacer()
                
                actionButton(icon: "arrow.down.circle.fill", offset: CGPoint(x: 0, y: 90))
                    .onTapGesture {
                        viewModel.addMemberContext = (member.id, .child)
                        viewModel.showingAddMemberSheet = true
                    }
                
                Text("Child")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.2))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill(Color(red: 0.98, green: 0.95, blue: 0.88).opacity(0.95))
                            .shadow(color: Color.black.opacity(0.2), radius: 2, x: 0, y: 1)
                    )
                    .offset(y: 85)
            }
        }
    }
    
    private func actionButton(icon: String, offset: CGPoint) -> some View {
        Image(systemName: icon)
            .font(.system(size: 32, weight: .semibold))
            .foregroundStyle(
                LinearGradient(
                    colors: [
                        Color(red: 0.65, green: 0.55, blue: 0.45),
                        Color(red: 0.55, green: 0.45, blue: 0.35)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .background(
                Circle()
                    .fill(Color(red: 0.98, green: 0.95, blue: 0.88))
                    .frame(width: 36, height: 36)
                    .shadow(color: Color.black.opacity(0.3), radius: 4, x: 0, y: 2)
            )
            .offset(x: offset.x, y: offset.y)
            .transition(.scale.combined(with: .opacity))
    }
}