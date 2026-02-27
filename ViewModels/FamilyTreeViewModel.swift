import SwiftUI

@MainActor
class FamilyTreeViewModel: ObservableObject {
    @Published var members: [FamilyMember]
    @Published var selectedMember: FamilyMember?
    @Published var showingOnboarding: Bool
    @Published var showingAddMemberSheet = false
    @Published var addMemberContext: (memberId: UUID, relationType: RelationType)?
    @Published var showingDetailModal = false
    
    @Published var offset: CGSize = .zero
    @Published var scale: CGFloat = 1.0
    
    var positions: [UUID: CGPoint] = [:]
    
    init() {
        let savedMembers = DataManager.shared.load()
        self.members = savedMembers
        self.showingOnboarding = !DataManager.shared.hasCompletedOnboarding() && savedMembers.isEmpty
        recalculateLayout()
    }
    
    func recalculateLayout() {
        positions = TreeLayoutCalculator.calculatePositions(for: members)
    }
    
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
    
    func addMember(name: String, yearBorn: String, yearPassed: String?, bio: String,
                   photo: UIImage?, relatedTo member: FamilyMember, relationType: RelationType)
    {
        var newMember: FamilyMember
        
        var photoFilename: String?
        if let photo = photo {
            photoFilename = DataManager.shared.savePhoto(photo)
        }
        
        switch relationType {
        case .parent:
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
            
            if let index = members.firstIndex(where: { $0.id == member.id }) {
                members[index].parentIds.append(newMember.id)
            }
            
        case .sibling:
            let siblingsInGen = members.filter { $0.generation == member.generation }
            let nextIndex = siblingsInGen.map { $0.horizontalIndex }.max() ?? -1
            
            newMember = FamilyMember(
                name: name,
                yearBorn: yearBorn,
                yearPassed: yearPassed,
                bio: bio,
                parentIds: member.parentIds,
                photoFilename: photoFilename,
                generation: member.generation,
                horizontalIndex: nextIndex + 1
            )
            
        case .child:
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
    
    func save() {
        DataManager.shared.save(members: members)
    }
    
    func completeOnboarding() {
        DataManager.shared.setOnboardingCompleted()
        showingOnboarding = false
    }
    
    func updateMember(_ updatedMember: FamilyMember) {
        if let index = members.firstIndex(where: { $0.id == updatedMember.id }) {
            members[index] = updatedMember
            save()
        }
    }
    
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
    
    func getSiblings(of member: FamilyMember) -> [FamilyMember] {
        members.filter { $0.generation == member.generation && $0.id != member.id }
    }
    
    func getChildren(of member: FamilyMember) -> [FamilyMember] {
        members.filter { $0.parentIds.contains(member.id) }
    }
}