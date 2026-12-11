import Foundation

enum RelationType: CaseIterable {
    case parent
    case sibling
    case child

    var title: String {
        switch self {
        case .parent: String(localized: "Add parent")
        case .sibling: String(localized: "Add sibling")
        case .child: String(localized: "Add child")
        }
    }

    var symbol: String {
        switch self {
        case .parent: "arrow.up"
        case .sibling: "arrow.left.arrow.right"
        case .child: "arrow.down"
        }
    }
}

struct FamilyMember: Identifiable, Codable {
    let id: UUID
    var name: String
    var yearBorn: String
    var yearPassed: String?
    var bio: String
    var parentIds: [UUID]
    var photoFilename: String?
    var siblingIds: [UUID]?
    
    var generation: Int
    var horizontalIndex: Int
    
    var lifespan: String {
        if let passed = yearPassed {
            if passed.isEmpty {
                return yearBorn.isEmpty ? String(localized: "Deceased · dates unknown") : String(localized: "Born in \(yearBorn) · deceased")
            }
            if yearBorn.isEmpty { return String(localized: "Died in \(passed)") }
            return "\(yearBorn) - \(passed)"
        }
        return yearBorn.isEmpty ? String(localized: "Dates to be discovered") : String(localized: "Born in \(yearBorn)")
    }

    var shortLifespan: String {
        if yearPassed != nil { return lifespan }
        return yearBorn.isEmpty ? String(localized: "Dates unknown") : String(localized: "b. \(yearBorn)")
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
