import Foundation

struct MemberDraft {
    var name = ""
    var yearBorn = ""
    var yearPassed = ""
    var isDeceased = false
    var bio = ""

    init(member: FamilyMember? = nil) {
        guard let member else { return }
        name = member.name
        yearBorn = member.yearBorn
        yearPassed = member.yearPassed ?? ""
        isDeceased = member.yearPassed != nil
        bio = member.bio
    }

    var cleanName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    var cleanBirth: String { yearBorn.trimmingCharacters(in: .whitespacesAndNewlines) }
    var cleanDeath: String? { isDeceased ? yearPassed.trimmingCharacters(in: .whitespacesAndNewlines) : nil }

    var validationError: String? {
        if cleanName.isEmpty { return String(localized: "Enter a name to save this person.") }
        let currentYear = Calendar.current.component(.year, from: Date())
        if !cleanBirth.isEmpty && !validYear(cleanBirth, through: currentYear) {
            return String(localized: "Use a birth year between 1 and the current year, or leave it blank.")
        }
        if let death = cleanDeath, !death.isEmpty {
            guard validYear(death, through: currentYear) else {
                return String(localized: "Use a year of death between 1 and the current year, or leave it blank.")
            }
            if let born = Int(cleanBirth), let passed = Int(death), passed < born {
                return String(localized: "The year of death must be the same as or later than the birth year.")
            }
        }
        return nil
    }

    private func validYear(_ value: String, through maximum: Int) -> Bool {
        value.allSatisfy(\.isNumber) && value.count <= 4 && Int(value).map { (1...maximum).contains($0) } == true
    }
}
