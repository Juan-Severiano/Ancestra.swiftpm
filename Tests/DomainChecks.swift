import Foundation
import SwiftUI
import CoreText

// Isolate view-model checks from UIKit and the user's on-device storage.
final class UIImage {}
@MainActor final class DataManager {
    static let shared = DataManager()
    var saved: [FamilyMember] = []
    var photoSaveFails = false
    var deletedPhotos: [String] = []
    func load() -> [FamilyMember] { saved }
    func save(members: [FamilyMember]) { saved = members }
    func hasCompletedOnboarding() -> Bool { false }
    func setOnboardingCompleted() {}
    func savePhoto(_ image: UIImage) -> String? { photoSaveFails ? nil : "new-photo.jpg" }
    func deletePhoto(_ filename: String) { deletedPhotos.append(filename) }
}

@main struct DomainChecks {
    @MainActor static func main() throws {
        var checks = 0
        func check(_ condition: @autoclosure () -> Bool, _ name: String) {
            precondition(condition(), name)
            checks += 1
        }
        var draft = MemberDraft()
        draft.name = " \n "
        check(draft.validationError != nil, "Reject blank names")
        draft.name = "  Helena Oliveira  "
        check(draft.validationError == nil && draft.cleanName == "Helena Oliveira", "Allow unknown dates and trim names")
        for invalid in ["9999", "0", "-1950", "19aa", "19.5"] {
            draft.yearBorn = invalid
            check(draft.validationError != nil, "Reject malformed/future birth year")
        }
        draft.yearBorn = " 1950 "
        check(draft.validationError == nil && draft.cleanBirth == "1950", "Trim valid years")
        draft.isDeceased = true
        draft.yearPassed = "1940"
        check(draft.validationError != nil, "Reject death before birth")
        draft.yearPassed = "1950"
        check(draft.validationError == nil, "Allow equal birth and death years")
        draft.yearPassed = ""
        check(draft.cleanDeath == "", "Keep unknown death distinct from living")
        draft.isDeceased = false
        check(draft.cleanDeath == nil, "Clear death when living")

        let oldID = UUID()
        let legacy = """
        [{"id":"\(oldID)","name":"Legacy","yearBorn":"1940","bio":"Kept","parentIds":[],"generation":0,"horizontalIndex":0}]
        """
        let decoded = try JSONDecoder().decode([FamilyMember].self, from: Data(legacy.utf8))
        check(decoded.first?.id == oldID && decoded.first?.siblingIds == nil, "Decode existing saved trees")
        let roundTrip = try JSONDecoder().decode([FamilyMember].self, from: JSONEncoder().encode(decoded))
        check(roundTrip.first?.bio == "Kept", "Round-trip legacy data")
        DataManager.shared.saved = []
        let model = FamilyTreeViewModel()
        check(model.showingOnboarding, "New installation starts with introduction")
        check(model.saveDraft(draft, photo: nil), "Create root")
        let root = model.members[0]
        model.addMember(name: "Sibling", yearBorn: "1952", yearPassed: nil, bio: "", photo: nil, relatedTo: root, relationType: .sibling)
        let sibling = model.members[1]
        check(model.getSiblings(of: model.members[0]).map(\.id).contains(sibling.id), "Recognize siblings with unknown parents")
        check(model.getSiblings(of: sibling).map(\.id).contains(root.id), "Sibling relationship is symmetric")
        model.addMember(name: "Parent", yearBorn: "1920", yearPassed: nil, bio: "", photo: nil, relatedTo: root, relationType: .parent)
        let parent = model.members[2]
        check(model.members[0].parentIds == [parent.id], "Attach parent to child")
        model.addMember(name: "Child", yearBorn: "1980", yearPassed: nil, bio: "", photo: nil, relatedTo: root, relationType: .child)
        let child = model.members[3]
        check(child.parentIds == [root.id] && child.generation == 1, "Attach child to parent")
        let unrelated = FamilyMember(name: "Unrelated", yearBorn: "1955")
        model.members.append(unrelated)
        check(!model.getSiblings(of: model.members[0]).contains { $0.id == unrelated.id }, "Same generation does not mean sibling")
        model.addMember(name: "Second sibling", yearBorn: "1954", yearPassed: nil, bio: "", photo: nil, relatedTo: model.members[0], relationType: .sibling)
        check(model.getSiblings(of: model.members[1]).count == 2, "Keep sibling group when adding another sibling")
        check(model.getChildren(of: root).map(\.id) == [child.id], "Return only direct children")
        let originalCount = model.members.count
        DataManager.shared.photoSaveFails = true
        check(!model.saveDraft(draft, photo: UIImage()) && model.members.count == originalCount, "Failed photo save does not create partial person")
        DataManager.shared.photoSaveFails = false
        var edit = MemberDraft(member: child)
        edit.name = "Updated child"
        check(model.saveDraft(edit, photo: nil, editing: child), "Edit person")
        check(model.members[3].id == child.id && model.members[3].parentIds == [root.id], "Edits preserve identity and relationships")
        model.recalculateLayout()
        check(model.positions.count == model.members.count, "Position every person")
        check(Set(model.positions.values.map { "\($0.x),\($0.y)" }).count == model.members.count, "No coinciding cards")
        check(model.getConnections().count == model.members.reduce(0) { $0 + $1.parentIds.count }, "Draw all parent connections")
        model.removeMember(model.members[0])
        check(model.members.count == originalCount - 1, "Removal affects only one person")
        check(model.members.allSatisfy { !$0.parentIds.contains(root.id) && !($0.siblingIds ?? []).contains(root.id) }, "Removal cleans up relationships")
        check(model.members.contains { $0.id == child.id }, "Removing parent keeps child")
        model.completeOnboarding()
        check(!model.showingOnboarding, "Finish introduction")
        check(DataManager.shared.saved.count == model.members.count, "Persist mutations")

        let fontURL = URL(fileURLWithPath: CommandLine.arguments[1])
        check(CTFontManagerRegisterFontsForURL(fontURL as CFURL, .process, nil), "Register bundled Fraunces font")
        let font = CTFontCreateWithName("Fraunces-Regular" as CFString, 34, nil)
        check(CTFontCopyFamilyName(font) as String == "Fraunces", "Resolve actual Fraunces instead of fallback")
        print("PASS: \(checks) domain, migration, layout and font checks")
    }
}
