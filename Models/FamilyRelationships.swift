import Foundation

enum FamilyRelationships {
    static func siblings(of member: FamilyMember, in members: [FamilyMember]) -> [FamilyMember] {
        members.filter {
            $0.id != member.id && (
                !Set($0.parentIds).isDisjoint(with: member.parentIds)
                || member.siblingIds?.contains($0.id) == true
                || $0.siblingIds?.contains(member.id) == true
            )
        }
    }
}
