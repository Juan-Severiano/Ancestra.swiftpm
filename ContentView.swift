import SwiftUI
import UIKit
import TipKit

// MARK: - Tips Definition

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

// MARK: - Custom Tip View Style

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

// MARK: - Data Models

/// Tipo de relacionamento para adicionar novo membro
enum RelationType {
    case parent
    case sibling
    case child
}

/// Represents a family member in the tree
struct FamilyMember: Identifiable, Codable {
    let id: UUID
    var name: String
    var yearBorn: String
    var yearPassed: String?
    var bio: String
    var parentIds: [UUID] // IDs of parents to draw connection lines
    var photoFilename: String? // Nome do arquivo da foto salva localmente
    
    // Layout positioning (calculated automatically)
    var generation: Int // 0 = root, negative = ancestors, positive = descendants
    var horizontalIndex: Int // Position within generation
    
    var lifespan: String {
        if let passed = yearPassed {
            return "\(yearBorn) - \(passed)"
        }
        return "Nascido em \(yearBorn)"
    }
    
    init(id: UUID = UUID(),
         name: String,
         yearBorn: String,
         yearPassed: String? = nil,
         bio: String = "",
         parentIds: [UUID] = [],
         photoFilename: String? = nil,
         generation: Int = 0,
         horizontalIndex: Int = 0)
    {
        self.id = id
        self.name = name
        self.yearBorn = yearBorn
        self.yearPassed = yearPassed
        self.bio = bio
        self.parentIds = parentIds
        self.photoFilename = photoFilename
        self.generation = generation
        self.horizontalIndex = horizontalIndex
    }
}

// MARK: - Persistence Manager

@MainActor
class DataManager {
    static let shared = DataManager()
    private let key = "ancestraFamilyTree"
    
    // Directory to save photos
    private var photosDirectory: URL {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        let documentsDirectory = paths[0]
        let photosDir = documentsDirectory.appendingPathComponent("FamilyPhotos")
        
        // Create directory if it doesn't exist
        if !FileManager.default.fileExists(atPath: photosDir.path) {
            try? FileManager.default.createDirectory(at: photosDir, withIntermediateDirectories: true)
        }
        
        return photosDir
    }
    
    func save(members: [FamilyMember]) {
        if let encoded = try? JSONEncoder().encode(members) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }
    
    func load() -> [FamilyMember] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([FamilyMember].self, from: data)
        else {
            return []
        }
        return decoded
    }
    
    func hasCompletedOnboarding() -> Bool {
        UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    }
    
    func setOnboardingCompleted() {
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
    }
    
    // MARK: - Photo Management
    
    /// Saves a photo locally and returns the filename
    func savePhoto(_ image: UIImage) -> String? {
        let filename = UUID().uuidString + ".jpg"
        let fileURL = photosDirectory.appendingPathComponent(filename)
        
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
        
        do {
            try data.write(to: fileURL)
            return filename
        } catch {
            print("Erro ao salvar foto: \(error)")
            return nil
        }
    }
    
    /// Loads a photo by filename
    func loadPhoto(_ filename: String) -> UIImage? {
        let fileURL = photosDirectory.appendingPathComponent(filename)
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return UIImage(data: data)
    }
    
    /// Deletes a photo
    func deletePhoto(_ filename: String) {
        let fileURL = photosDirectory.appendingPathComponent(filename)
        try? FileManager.default.removeItem(at: fileURL)
    }
}

// MARK: - Layout Calculator

class TreeLayoutCalculator {
    /// Calculates automatic positions to organize the tree hierarchically
    static func calculatePositions(for members: [FamilyMember]) -> [UUID: CGPoint] {
        var positions: [UUID: CGPoint] = [:]
        
        // Group members by generation
        var generations: [Int: [FamilyMember]] = [:]
        for member in members {
            generations[member.generation, default: []].append(member)
        }
        
        // Vertical and horizontal spacing
        let verticalSpacing: CGFloat = 280
        let horizontalSpacing: CGFloat = 180
        
        // Position each generation
        for (generation, membersInGen) in generations {
            let sortedMembers = membersInGen.sorted { $0.horizontalIndex < $1.horizontalIndex }
            let totalWidth = CGFloat(sortedMembers.count - 1) * horizontalSpacing
            let startX = -totalWidth / 2
            
            for (index, member) in sortedMembers.enumerated() {
                let x = startX + CGFloat(index) * horizontalSpacing
                let y = CGFloat(generation) * verticalSpacing
                positions[member.id] = CGPoint(x: x, y: y)
            }
        }
        
        return positions
    }
}

// MARK: - View Models

@MainActor
class FamilyTreeViewModel: ObservableObject {
    @Published var members: [FamilyMember]
    @Published var selectedMember: FamilyMember?
    @Published var showingOnboarding: Bool
    @Published var showingAddMemberSheet = false
    @Published var addMemberContext: (memberId: UUID, relationType: RelationType)?
    @Published var showingDetailModal = false // Para controlar o modal de detalhes
    
    // Canvas transformation state
    @Published var offset: CGSize = .zero
    @Published var scale: CGFloat = 1.0
    
    // Automatically calculated positions
    var positions: [UUID: CGPoint] = [:]
    
    init() {
        let savedMembers = DataManager.shared.load()
        members = savedMembers
        showingOnboarding = !DataManager.shared.hasCompletedOnboarding() && savedMembers.isEmpty
        recalculateLayout()
    }
    
    /// Recalculates the tree layout
    func recalculateLayout() {
        positions = TreeLayoutCalculator.calculatePositions(for: members)
    }
    
    /// Adds the first member (yourself)
    func addRootMember(name: String, yearBorn: String, bio: String, photo: UIImage? = nil) {
        var photoFilename: String?
        if let photo = photo {
            photoFilename = DataManager.shared.savePhoto(photo)
        }
        
        let member = FamilyMember(
            name: name,
            yearBorn: yearBorn,
            bio: bio,
            photoFilename: photoFilename,
            generation: 0,
            horizontalIndex: 0
        )
        members.append(member)
        recalculateLayout()
        save()
    }
    
    /// Adds a new related member
    func addMember(name: String, yearBorn: String, yearPassed: String?, bio: String,
                   photo: UIImage?, relatedTo member: FamilyMember, relationType: RelationType)
    {
        var newMember: FamilyMember
        
        // Save photo if provided
        var photoFilename: String?
        if let photo = photo {
            photoFilename = DataManager.shared.savePhoto(photo)
        }
        
        switch relationType {
        case .parent:
            // Parent: generation -1, next horizontal index in generation
            let generation = member.generation - 1
            let siblingsInGen = members.filter { $0.generation == generation }
            let nextIndex = siblingsInGen.map { $0.horizontalIndex }.max() ?? -1
            
            newMember = FamilyMember(
                name: name,
                yearBorn: yearBorn,
                yearPassed: yearPassed,
                bio: bio,
                parentIds: [],
                photoFilename: photoFilename,
                generation: generation,
                horizontalIndex: nextIndex + 1
            )
            
            // Update member to include this parent
            if let index = members.firstIndex(where: { $0.id == member.id }) {
                members[index].parentIds.append(newMember.id)
            }
            
        case .sibling:
            // Sibling: same generation, next index
            let siblingsInGen = members.filter { $0.generation == member.generation }
            let nextIndex = siblingsInGen.map { $0.horizontalIndex }.max() ?? -1
            
            newMember = FamilyMember(
                name: name,
                yearBorn: yearBorn,
                yearPassed: yearPassed,
                bio: bio,
                parentIds: member.parentIds, // Mesmos pais
                photoFilename: photoFilename,
                generation: member.generation,
                horizontalIndex: nextIndex + 1
            )
            
        case .child:
            // Child: generation +1
            let generation = member.generation + 1
            let siblingsInGen = members.filter { $0.generation == generation }
            let nextIndex = siblingsInGen.map { $0.horizontalIndex }.max() ?? -1
            
            newMember = FamilyMember(
                name: name,
                yearBorn: yearBorn,
                yearPassed: yearPassed,
                bio: bio,
                parentIds: [member.id],
                photoFilename: photoFilename,
                generation: generation,
                horizontalIndex: nextIndex + 1
            )
        }
        
        members.append(newMember)
        recalculateLayout()
        save()
    }
    
    /// Saves data
    func save() {
        DataManager.shared.save(members: members)
    }
    
    /// Completes onboarding
    func completeOnboarding() {
        DataManager.shared.setOnboardingCompleted()
        showingOnboarding = false
    }
    
    /// Updates an existing member
    func updateMember(_ updatedMember: FamilyMember) {
        if let index = members.firstIndex(where: { $0.id == updatedMember.id }) {
            members[index] = updatedMember
            save()
        }
    }
    
    /// Get all connections (parent-child relationships) for drawing lines
    func getConnections() -> [(from: CGPoint, to: CGPoint)] {
        var connections: [(from: CGPoint, to: CGPoint)] = []
        
        for member in members {
            for parentId in member.parentIds {
                if let parentPos = positions[parentId],
                   let childPos = positions[member.id]
                {
                    connections.append((from: parentPos, to: childPos))
                }
            }
        }
        
        return connections
    }
    
    /// Get siblings of member
    func getSiblings(of member: FamilyMember) -> [FamilyMember] {
        members.filter { $0.generation == member.generation && $0.id != member.id }
    }
    
    /// Get children of member
    func getChildren(of member: FamilyMember) -> [FamilyMember] {
        members.filter { $0.parentIds.contains(member.id) }
    }
}

// MARK: - Custom Shapes

/// Creates clean, organized connection lines between family members
struct ImprovedConnectionPath: Shape {
    let from: CGPoint
    let to: CGPoint
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: from)
        
        // Criar linhas ortogonais (retas com ângulos de 90°) para melhor organização
        let midY = (from.y + to.y) / 2
        
        // Linha vertical do ponto inicial até o meio
        path.addLine(to: CGPoint(x: from.x, y: midY))
        
        // Linha horizontal até a posição x do destino
        path.addLine(to: CGPoint(x: to.x, y: midY))
        
        // Linha vertical até o ponto final
        path.addLine(to: to)
        
        return path
    }
}

// MARK: - Subviews

/// Onboarding screen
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
                    // Page 1: Welcome
                    welcomePage
                } else if currentPage == 1 {
                    // Page 2: How it works
                    howItWorksPage
                } else {
                    // Page 3: Create profile
                    createProfilePage
                }
                
                Spacer()
                
                // Navigation buttons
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
                    // Button to add photo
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

/// Image Picker to select photos
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.editedImage] as? UIImage {
                parent.image = image
            } else if let image = info[.originalImage] as? UIImage {
                parent.image = image
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

/// Form to add new member
struct AddMemberSheet: View {
    @Environment(\.dismiss) var dismiss
    let relationType: RelationType
    let onAdd: (String, String, String?, String, UIImage?) -> Void
    
    @State private var name = ""
    @State private var yearBorn = ""
    @State private var yearPassed = ""
    @State private var includeYearPassed = false
    @State private var bio = ""
    @State private var selectedPhoto: UIImage?
    @State private var showingImagePicker = false
    
    var title: String {
        switch relationType {
        case .parent: return "Add Parent"
        case .sibling: return "Add Sibling"
        case .child: return "Add Child"
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                VintageBackgroundView()
                
                ScrollView {
                    VStack(spacing: 25) {
                        Text(title)
                            .font(.system(.largeTitle, design: .serif, weight: .bold))
                            .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.2))
                            .padding(.top, 20)
                        
                        // Button to add photo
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
                                    .frame(width: 120, height: 120)
                                
                                if let photo = selectedPhoto {
                                    Image(uiImage: photo)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 120, height: 120)
                                        .clipShape(Circle())
                                } else {
                                    VStack(spacing: 8) {
                                        Image(systemName: "camera.fill")
                                            .font(.system(size: 30))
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
                        
                        VStack(spacing: 20) {
                            inputField(title: "Name *", text: $name, placeholder: "Enter the name")
                            
                            inputField(title: "Year of Birth *", text: $yearBorn,
                                       placeholder: "E.g.: 1950", keyboardType: .numberPad)
                            
                            // Toggle to include year of death
                            Toggle(isOn: $includeYearPassed) {
                                Text("Deceased?")
                                    .font(.system(.body, design: .serif, weight: .medium))
                                    .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3))
                            }
                            .tint(Color(red: 0.6, green: 0.5, blue: 0.4))
                            
                            if includeYearPassed {
                                inputField(title: "Year of Death", text: $yearPassed,
                                           placeholder: "E.g.: 2020", keyboardType: .numberPad)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("About (Optional)")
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
                        .padding(.horizontal, 30)
                        
                        // Add button
                        Button(action: {
                            let passed = includeYearPassed && !yearPassed.isEmpty ? yearPassed : nil
                            onAdd(name, yearBorn, passed, bio, selectedPhoto)
                            dismiss()
                        }) {
                            Text("Add")
                                .font(.system(.body, design: .serif, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(name.isEmpty || yearBorn.isEmpty ?
                                            Color.gray : Color(red: 0.5, green: 0.4, blue: 0.35))
                                )
                        }
                        .disabled(name.isEmpty || yearBorn.isEmpty)
                        .padding(.horizontal, 30)
                        .padding(.top, 10)
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationBarItems(leading: Button("Cancel") {
                dismiss()
            }
            .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.35)))
        }
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(image: $selectedPhoto)
        }
    }
    
    private func inputField(title: String, text: Binding<String>, placeholder: String,
                            keyboardType: UIKeyboardType = .default) -> some View
    {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(.caption, design: .serif, weight: .medium))
                .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3))
            
            TextField(placeholder, text: text)
                .font(.system(.body, design: .serif))
                .keyboardType(keyboardType)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(red: 0.98, green: 0.95, blue: 0.88))
                )
        }
    }
}

/// Vintage paper background with texture effect
struct VintageBackgroundView: View {
    var body: some View {
        ZStack {
            // Base aged paper color
            LinearGradient(
                colors: [
                    Color(red: 0.96, green: 0.92, blue: 0.84),
                    Color(red: 0.94, green: 0.89, blue: 0.79),
                    Color(red: 0.95, green: 0.91, blue: 0.82)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Subtle texture simulation using overlapping gradients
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
            
            // Vignette effect - darker edges for depth and vintage feel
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

/// A family member node displayed as a framed photo with vintage styling
struct FamilyNodeView: View {
    let member: FamilyMember
    let isSelected: Bool
    let viewModel: FamilyTreeViewModel
    
    @State private var hasAppeared = false
    @State private var showingActions = false
    @State private var memberPhoto: UIImage?
    
    var body: some View {
        VStack(spacing: 0) {
            // Moldura com foto
            ZStack {
                // Fundo da moldura - estilo vintage ornamentado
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
                
                // Moldura interna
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
                
                // Foto do membro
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
                
                // Brilho sutil na moldura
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
                
                // Botões de ação aparecem quando selecionado - MAIS PRÓXIMOS
                if isSelected && showingActions {
                    actionButtons
                }
            }
            .scaleEffect(isSelected ? 1.08 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
            
            // Placa com nome - estilo vintage
            ZStack {
                // Fundo da placa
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
                
                // Borda decorativa
                RoundedRectangle(cornerRadius: 4)
                    .strokeBorder(Color(red: 0.65, green: 0.55, blue: 0.40), lineWidth: 1.5)
                    .frame(width: 110, height: 32)
                
                // Nome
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
        // Smooth appearance animation
        .scaleEffect(hasAppeared ? 1.0 : 0.3)
        .opacity(hasAppeared ? 1.0 : 0.0)
        .onAppear {
            // Carrega foto se existir
            if let photoFilename = member.photoFilename {
                memberPhoto = DataManager.shared.loadPhoto(photoFilename)
            }
            
            // Stagger animation
            let delay = Double.random(in: 0.0...0.2)
            withAnimation(.spring(response: 0.5, dampingFraction: 0.75).delay(delay)) {
                hasAppeared = true
            }
        }
        .onChange(of: isSelected) { newValue in
            if newValue {
                withAnimation(.easeInOut(duration: 0.2).delay(0.1)) {
                    showingActions = true
                }
            } else {
                showingActions = false
            }
        }
    }
    
    /// Botões de ação (+) para adicionar membros relacionados - MAIS PRÓXIMOS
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

/// Full member detail modal
struct MemberDetailModalView: View {
    let member: FamilyMember
    let viewModel: FamilyTreeViewModel
    @Environment(\.dismiss) var dismiss
    @State private var memberPhoto: UIImage?
    
    // Editing state
    @State private var isEditing = false
    @State private var editedName = ""
    @State private var editedBio = ""
    @State private var editedYearBorn = ""
    @State private var editedYearPassed = ""
    @State private var includeYearPassed = false
    @State private var showingImagePicker = false
    
    var body: some View {
        NavigationView {
            ZStack {
                VintageBackgroundView()
                
                ScrollView {
                    VStack(spacing: 25) {
                        // Moldura com foto - igual ao da árvore mas maior
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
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
                                .frame(width: 160, height: 160)
                                .shadow(color: Color.black.opacity(0.4), radius: 10, x: 0, y: 5)
                            
                            RoundedRectangle(cornerRadius: 10)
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
                                .frame(width: 144, height: 144)
                            
                            Group {
                                if let photo = memberPhoto {
                                    Image(uiImage: photo)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 136, height: 136)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                } else {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color(red: 0.85, green: 0.80, blue: 0.70))
                                        .frame(width: 136, height: 136)
                                        .overlay(
                                            Image(systemName: "person.fill")
                                                .font(.system(size: 60))
                                                .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3).opacity(0.4))
                                        )
                                }
                            }
                            
                            if isEditing {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.black.opacity(0.4))
                                    .frame(width: 136, height: 136)
                                    .overlay(
                                        VStack {
                                            Image(systemName: "camera.fill")
                                                .font(.system(size: 30))
                                            Text("Change")
                                                .font(.caption)
                                        }
                                        .foregroundColor(.white)
                                    )
                                    .onTapGesture {
                                        showingImagePicker = true
                                    }
                            }
                            
                            RoundedRectangle(cornerRadius: 12)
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
                                .frame(width: 160, height: 160)
                        }
                        .padding(.top, 20)
                        
                        // Nome
                        if isEditing {
                            VStack(spacing: 16) {
                                inputField(title: "Name", text: $editedName, placeholder: "Name")
                                inputField(title: "Year of Birth", text: $editedYearBorn, placeholder: "Year", keyboardType: .numberPad)
                                
                                Toggle(isOn: $includeYearPassed) {
                                    Text("Deceased?")
                                        .font(.system(.body, design: .serif, weight: .medium))
                                        .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3))
                                }
                                .tint(Color(red: 0.6, green: 0.5, blue: 0.4))
                                
                                if includeYearPassed {
                                    inputField(title: "Year of Death", text: $editedYearPassed, placeholder: "Year", keyboardType: .numberPad)
                                }
                                
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("About")
                                        .font(.system(.caption, design: .serif, weight: .medium))
                                        .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3))
                                    
                                    TextField("A brief description...", text: $editedBio, axis: .vertical)
                                        .font(.system(.body, design: .serif))
                                        .lineLimit(3...6)
                                        .padding()
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(Color(red: 0.98, green: 0.95, blue: 0.88))
                                        )
                                }
                            }
                            .padding(.horizontal, 30)
                        } else {
                            Text(member.name)
                                .font(.system(.largeTitle, design: .serif, weight: .bold))
                                .foregroundColor(Color(red: 0.25, green: 0.2, blue: 0.15))
                                .multilineTextAlignment(.center)
                            
                            Divider()
                                .background(Color(red: 0.6, green: 0.5, blue: 0.4))
                                .padding(.horizontal, 40)
                            
                            // Lifespan
                            HStack {
                                Image(systemName: "calendar")
                                    .foregroundColor(Color(red: 0.6, green: 0.5, blue: 0.4))
                                    .font(.system(size: 20))
                                Text(member.lifespan)
                                    .font(.system(.title3, design: .serif))
                                    .foregroundColor(Color(red: 0.35, green: 0.3, blue: 0.25))
                            }
                            .padding(.horizontal, 40)
                            
                            // Biography
                            if !member.bio.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("About")
                                        .font(.system(.headline, design: .serif))
                                        .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.2))
                                    
                                    Text(member.bio)
                                        .font(.system(.body, design: .serif))
                                        .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.2))
                                        .lineSpacing(6)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(20)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(red: 0.98, green: 0.95, blue: 0.88))
                                )
                                .padding(.horizontal, 30)
                            }
                        }
                        
                        Spacer()
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if isEditing {
                        Button("Cancel") {
                            isEditing = false
                        }
                        .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.35))
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    if isEditing {
                        Button("Save") {
                            var updatedMember = member
                            updatedMember.name = editedName
                            updatedMember.bio = editedBio
                            updatedMember.yearBorn = editedYearBorn
                            updatedMember.yearPassed = includeYearPassed && !editedYearPassed.isEmpty ? editedYearPassed : nil
                            
                            if let newPhoto = memberPhoto {
                                // Save new photo
                                if let newFilename = DataManager.shared.savePhoto(newPhoto) {
                                    // Optionally delete old photo if needed
                                    // if let oldFilename = member.photoFilename {
                                    //     DataManager.shared.deletePhoto(oldFilename)
                                    // }
                                    updatedMember.photoFilename = newFilename
                                }
                            }
                            
                            viewModel.updateMember(updatedMember)
                            isEditing = false
                        }
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.35))
                    } else {
                        Menu {
                            Button("Edit") {
                                // Initialize edit state
                                editedName = member.name
                                editedBio = member.bio
                                editedYearBorn = member.yearBorn
                                editedYearPassed = member.yearPassed ?? ""
                                includeYearPassed = member.yearPassed != nil
                                isEditing = true
                            }
                            
                            Button("Close") {
                                dismiss()
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                                .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.35))
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(image: $memberPhoto)
        }
        .onAppear {
            if let photoFilename = member.photoFilename {
                memberPhoto = DataManager.shared.loadPhoto(photoFilename)
            }
        }
    }
    
    private func inputField(title: String, text: Binding<String>, placeholder: String,
                            keyboardType: UIKeyboardType = .default) -> some View
    {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(.caption, design: .serif, weight: .medium))
                .foregroundColor(Color(red: 0.4, green: 0.35, blue: 0.3))
            
            TextField(placeholder, text: text)
                .font(.system(.body, design: .serif))
                .keyboardType(keyboardType)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(red: 0.98, green: 0.95, blue: 0.88))
                )
        }
    }
}

/// Vintage-styled detail card that appears when a node is selected
struct VintageDetailCardView: View {
    let member: FamilyMember
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header with name
            VStack(alignment: .leading, spacing: 4) {
                Text(member.name)
                    .font(.system(.title2, design: .serif, weight: .semibold))
                    .foregroundColor(Color(red: 0.25, green: 0.2, blue: 0.15))
            }
            
            Divider()
                .background(Color(red: 0.6, green: 0.5, blue: 0.4))
            
            // Lifespan
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(Color(red: 0.6, green: 0.5, blue: 0.4))
                Text(member.lifespan)
                    .font(.system(.subheadline, design: .serif))
                    .foregroundColor(Color(red: 0.35, green: 0.3, blue: 0.25))
            }
            
            // Biography (if exists)
            if !member.bio.isEmpty {
                Text(member.bio)
                    .font(.system(.body, design: .serif))
                    .foregroundColor(Color(red: 0.3, green: 0.25, blue: 0.2))
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            // Dismiss button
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
            // Layered paper card effect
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

/// Connection lines between family members - improved and organized
struct ConnectionLinesView: View {
    let connections: [(from: CGPoint, to: CGPoint)]
    let scale: CGFloat
    let offset: CGSize
    
    var body: some View {
        ZStack {
            ForEach(connections.indices, id: \.self) { index in
                let connection = connections[index]
                
                // Linhas organizadas e limpas
                ImprovedConnectionPath(
                    from: connection.from,
                    to: connection.to
                )
                .stroke(
                    LinearGradient(
                        colors: [
                            Color(red: 0.6, green: 0.5, blue: 0.4).opacity(0.7),
                            Color(red: 0.5, green: 0.4, blue: 0.35).opacity(0.6)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    style: StrokeStyle(
                        lineWidth: 2.5 / scale,
                        lineCap: .round,
                        lineJoin: .round
                    )
                )
                .shadow(color: Color.black.opacity(0.1), radius: 1 / scale, x: 0, y: 1 / scale)
            }
        }
    }
}

// MARK: - Main View

struct ContentView: View {
    @StateObject private var viewModel = FamilyTreeViewModel()
    
    // Gesture state for smooth interactions
    @GestureState private var magnificationAmount: CGFloat = 1.0
    @GestureState private var dragAmount: CGSize = .zero
    // Track if initial centering has been done
    @State private var didCenterTree = false
    
    var body: some View {
        ZStack {
            if viewModel.showingOnboarding {
                // Show onboarding on first launch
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
                // If no members but onboarding completed (edge case)
                emptyStateView
            } else {
                // Main tree view
                mainTreeView
            }
        }
        .sheet(isPresented: $viewModel.showingDetailModal) {
            // Detail modal (long press)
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
    
    // MARK: - Empty State
    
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
    
    // MARK: - Main Tree View
    
    private var mainTreeView: some View {
        ZStack {
            // Vintage paper background
            VintageBackgroundView()
            
            // Main canvas with family tree
            GeometryReader { geometry in
                ZStack {
                    // Connection lines layer - drawn behind nodes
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
                    
                    // Family member nodes layer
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
                // Center the initial view in the geometry
                .frame(width: geometry.size.width, height: geometry.size.height)
                .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                .onAppear {
                    // Center the tree only once
                    if !didCenterTree {
                        // Find the center of all member positions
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
                // Drag gesture for panning the canvas
                DragGesture()
                    .updating($dragAmount) { value, state, _ in
                        state = value.translation
                    }
                    .onEnded { value in
                        viewModel.offset.width += value.translation.width
                        viewModel.offset.height += value.translation.height
                        NavigationTip().invalidate(reason: .actionPerformed)
                    }
            )
            .gesture(
                // Magnification gesture for pinch-to-zoom
                MagnificationGesture()
                    .updating($magnificationAmount) { value, state, _ in
                        state = value
                    }
                    .onEnded { value in
                        // Clamp scale between reasonable bounds
                        viewModel.scale *= value
                        viewModel.scale = min(max(viewModel.scale, 0.5), 3.0)
                        NavigationTip().invalidate(reason: .actionPerformed)
                    }
            )
            
            // Title header with vintage styling
            VStack {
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
                    .padding(.top, 50)
                
                Text("Your Family Story")
                    .font(.system(.subheadline, design: .serif, weight: .light))
                    .foregroundColor(Color(red: 0.5, green: 0.4, blue: 0.35))
                    .italic()
                
                Spacer()
            }
            
            // Tips overlay
            VStack(spacing: 12) {
                Spacer()
                    .frame(height: 120)
                
                // Navigation Tip
                TipView(NavigationTip())
                    .tipViewStyle(VintageTipViewStyle())
                    .transition(.move(edge: .top).combined(with: .opacity))
                
                Spacer()
                
                // Add Member Tip (appears near bottom)
                if !viewModel.members.isEmpty {
                    TipView(AddMemberTip())
                        .tipViewStyle(VintageTipViewStyle())
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                
                // View Details Tip
                if !viewModel.members.isEmpty {
                    TipView(ViewDetailsTip())
                        .tipViewStyle(VintageTipViewStyle())
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .padding(.bottom, 20)
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func handleNodeTap(_ member: FamilyMember) {
        // Provide soft haptic feedback for tactile response
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        
        withAnimation(.easeInOut(duration: 0.3)) {
            // Clique simples: mostra/esconde as setas de ação
            if viewModel.selectedMember?.id == member.id {
                // Se já está selecionado, desseleciona
                viewModel.selectedMember = nil
            } else {
                // Seleciona o membro para mostrar as setas
                viewModel.selectedMember = member
                // Esconde o tip de adicionar membro após o primeiro uso
                AddMemberTip().invalidate(reason: .actionPerformed)
            }
        }
    }
    
    private func handleNodeLongPress(_ member: FamilyMember) {
        // Haptic feedback mais forte para long press
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        
        // Long press: mostra o modal com detalhes completos
        viewModel.selectedMember = member
        viewModel.showingDetailModal = true
        
        // Esconde o tip de ver detalhes após o primeiro uso
        ViewDetailsTip().invalidate(reason: .actionPerformed)
    }
    
    private func dismissDetailCard() {
        withAnimation(.easeInOut(duration: 0.3)) {
            viewModel.selectedMember = nil
        }
    }
}
