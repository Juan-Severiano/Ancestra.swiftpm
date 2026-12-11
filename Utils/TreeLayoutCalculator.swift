import Foundation
import CoreGraphics

class TreeLayoutCalculator {
    static func calculatePositions(for members: [FamilyMember]) -> [UUID: CGPoint] {
        var positions: [UUID: CGPoint] = [:]
        var generations: [Int: [FamilyMember]] = [:]
        
        for member in members {
            generations[member.generation, default: []].append(member)
        }
        
        let verticalSpacing: CGFloat = 280
        let horizontalSpacing: CGFloat = 204
        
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
