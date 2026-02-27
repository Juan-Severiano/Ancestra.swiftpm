import Foundation

enum RelationType {
    case parent
    case sibling
    case child
}

struct FamilyMember: Identifiable, Codable {
    let id: UUID
    var name: String
    var yearBorn: String
    var yearPassed: String?
    var bio: String
    var parentIds: [UUID]
    var photoFilename: String?
    
    var generation: Int
    var horizontalIndex: Int
    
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