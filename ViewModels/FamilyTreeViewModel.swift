import SwiftUI

@MainActor
class FamilyTreeViewModel: ObservableObject {
    @Published var members: [FamilyMember]
    @Published var selectedMember: FamilyMember?
    @Published var showingOnboarding: Bool
    var pendingRelation: (UUID, RelationType)?
    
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
            newMember.siblingIds = [member.id] + (member.siblingIds ?? [])
            for index in members.indices where newMember.siblingIds?.contains(members[index].id) == true {
                members[index].siblingIds = Array(Set((members[index].siblingIds ?? []) + [newMember.id]))
            }
            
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
            if selectedMember?.id == updatedMember.id { selectedMember = updatedMember }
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
        FamilyRelationships.siblings(of: member, in: members)
    }
    
    func getChildren(of member: FamilyMember) -> [FamilyMember] {
        members.filter { $0.parentIds.contains(member.id) }
    }

    func removeMember(_ member: FamilyMember) {
        members.removeAll { $0.id == member.id }
        for index in members.indices {
            members[index].parentIds.removeAll { $0 == member.id }
            members[index].siblingIds?.removeAll { $0 == member.id }
        }
        if selectedMember?.id == member.id { selectedMember = nil }
        recalculateLayout()
        save()
        if let photo = member.photoFilename, !members.contains(where: { $0.photoFilename == photo }) {
            DataManager.shared.deletePhoto(photo)
        }
    }

    @discardableResult
    func saveDraft(_ draft: MemberDraft, photo: UIImage?, editing member: FamilyMember? = nil,
                   relatedTo relative: FamilyMember? = nil, relation: RelationType? = nil) -> Bool {
        guard draft.validationError == nil else { return false }
        var filename = member?.photoFilename
        if let photo {
            guard let saved = DataManager.shared.savePhoto(photo) else { return false }
            filename = saved
        }
        if var updated = member {
            let oldPhoto = updated.photoFilename
            updated.name = draft.cleanName
            updated.yearBorn = draft.cleanBirth
            updated.yearPassed = draft.cleanDeath
            updated.bio = draft.bio.trimmingCharacters(in: .whitespacesAndNewlines)
            updated.photoFilename = filename
            updateMember(updated)
            if let oldPhoto, oldPhoto != filename { DataManager.shared.deletePhoto(oldPhoto) }
        } else {
            if let relative, let relation {
                addMember(name: draft.cleanName, yearBorn: draft.cleanBirth, yearPassed: draft.cleanDeath,
                          bio: draft.bio, photo: nil, relatedTo: relative, relationType: relation)
            } else {
                addRootMember(name: draft.cleanName, yearBorn: draft.cleanBirth, bio: draft.bio)
            }
            if let index = members.indices.last {
                members[index].photoFilename = filename
                members[index].yearPassed = draft.cleanDeath
                save()
            }
        }
        return true
    }
}
