import Foundation

// MARK: - Skill Model
struct SkillModel: Identifiable {
    let id = UUID()
    var name: String
    var count: Int
    var framework: String?
}

// MARK: - Course Model
struct CourseModel: Identifiable {
    let id = UUID()
    var name: String
    var grade: String
}
