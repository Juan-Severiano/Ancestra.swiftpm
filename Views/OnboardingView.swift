import SwiftUI

struct OnboardingView: View {
    let onComplete: (String, String, String, UIImage?) -> Void
    let onSkip: () -> Void
    
    @State private var currentPage = 0
    @State private var name = ""
    @State private var yearBorn = ""
    @State private var bio = ""
    @State private var selectedPhoto: UIImage?
    @State private var showingImagePicker = false
    
    var body: some View {
        ZStack {
            VintageBackgroundView()
            
            VStack(spacing: 30) {
                if currentPage == 0 {
                    welcomePage
                } else if currentPage == 1 {
                    howItWorksPage
                } else {
                    createProfilePage
                }
                
                Spacer()
                
                HStack(spacing: 20) {
                    if currentPage > 0 {
                        Button("Back") {
                            withAnimation {
                                currentPage -= 1
                            }
                        }
                        .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.35))
                    }
                    
                    Spacer()
                    
                    if currentPage < 2 {
                        Button("Next") {
                            withAnimation {
                                currentPage += 1
                            }
                        }
                        .font(.system(.body, design: .serif, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .fill(Color(red: 0.5, green: 0.4, blue: 0.35))
                        )
                    } else {
                        Button("Get Started") {
                            if !name.isEmpty && !yearBorn.isEmpty {
                                onComplete(name, yearBorn, bio, selectedPhoto)
                            }
                        }
                        .font(.system(.body, design: .serif, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .fill(name.isEmpty || yearBorn.isEmpty ?
                                    Color.gray : Color(red: 0.5, green: 0.4, blue: 0.35))
                        )
                        .disabled(name.isEmpty || yearBorn.isEmpty)
                    }
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            }
            .padding(.top, 80)
        }
        .transition(.opacity)
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(image: $selectedPhoto)
        }
    }
    
    private var welcomePage: some View {
        VStack(spacing: 25) {
            Text("Ancestra")
                .font(.system(size: 56, weight: .bold, design: .serif))
                .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.2))
            
            Text("Your Family Story")
                .font(.system(.title2, design: .serif, weight: .light))
                .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.35))
                .italic()
            
            Image(systemName: "tree.fill")
                .font(.system(size: 80))
                .foregroundColor(Color(red: 0.6, green: 0.5, blue: 0.4))
                .padding(.vertical, 30)
            
            Text("Create and explore your family tree visually and interactively")
                .font(.system(.title3, design: .serif))
                .foregroundColor(Color(red: 0.35, green: 0.3, blue: 0.25))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
    
    private var howItWorksPage: some View {
        VStack(spacing: 30) {
            Text("How It Works")
                .font(.system(.largeTitle, design: .serif, weight: .bold))
                .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.2))
            
            VStack(alignment: .leading, spacing: 25) {
                featureRow(icon: "person.crop.circle.badge.plus",
                           title: "Add Members",
                           description: "Start with yourself and add parents, siblings, and children")
                
                featureRow(icon: "arrow.up.and.down.and.arrow.left.and.right",
                           title: "Navigate Freely",
                           description: "Drag to move, pinch to zoom")
                
                featureRow(icon: "hand.tap",
                           title: "Explore Stories",
                           description: "Tap any member to see details")
            }
            .padding(.horizontal, 40)
        }
    }
    
    private var createProfilePage: some View {
        VStack(spacing: 25) {
            Text("Create Your Profile")
                .font(.system(.largeTitle, design: .serif, weight: .bold))
                .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.2))
            
            Text("You will be the root of your family tree")
                .font(.system(.body, design: .serif))
                .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.35))
                .italic()
            
            ScrollView {
                VStack(spacing: 20) {
                    Button(action: {
                        showingImagePicker = true
                    }) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.9, green: 0.85, blue: 0.75),
                                            Color(red: 0.85, green: 0.78, blue: 0.68)
                                        ],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: 100, height: 100)
                            
                            if let photo = selectedPhoto {
                                Image(uiImage: photo)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 100, height: 100)
                                    .clipShape(Circle())
                            } else {
                                VStack(spacing: 8) {
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 24))
                                    Text("Add Photo")
                                        .font(.system(.caption, design: .serif))
                                }
                                .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3).opacity(0.6))
                            }
                            
                            Circle()
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.7, green: 0.6, blue: 0.5),
                                            Color(red: 0.6, green: 0.5, blue: 0.4)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 3
                                )
                        }
                    }
                    .shadow(color: Color.black.opacity(0.2), radius: 6, x: 0, y: 3)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your Name *")
                            .font(.system(.caption, design: .serif, weight: .medium))
                            .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3))
                        
                        TextField("Enter your name", text: $name)
                            .font(.system(.body, design: .serif))
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color(red: 0.98, green: 0.95, blue: 0.88))
                            )
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Year of Birth *")
                            .font(.system(.caption, design: .serif, weight: .medium))
                            .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3))
                        
                        TextField("E.g.: 1990", text: $yearBorn)
                            .font(.system(.body, design: .serif))
                            .keyboardType(.numberPad)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color(red: 0.98, green: 0.95, blue: 0.88))
                            )
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("About You (Optional)")
                            .font(.system(.caption, design: .serif, weight: .medium))
                            .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3))
                        
                        TextField("A brief description...", text: $bio, axis: .vertical)
                            .font(.system(.body, design: .serif))
                            .lineLimit(3...6)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color(red: 0.98, green: 0.95, blue: 0.88))
                            )
                    }
                }
                .padding(.horizontal, 40)
            }
        }
    }
    
    private func featureRow(icon: String, title: String, description: String) -> some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundColor(Color(red: 0.6, green: 0.5, blue: 0.4))
                .frame(width: 50)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(.headline, design: .serif))
                    .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.2))
                
                Text(description)
                    .font(.system(.subheadline, design: .serif))
                    .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.35))
            }
        }
    }
}