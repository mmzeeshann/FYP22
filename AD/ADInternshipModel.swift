//import Foundation
//
//struct ADInternshipModel: Identifiable, Decodable {
//    var id: Int { jobintern_id }
//
//    let jobintern_id: Int
//    let jobintern_title: String
//    let job_description: String?
//    let job_type: String?
//    let job_location: String?
//    let work_mode: String?
//    let stipend_amount: Double?
//    let employment_type: String?
//    let estimated_duration_weeks: Int?
//    let min_cgpa: Double?
//    let Required_Semester: Int?
//    let status: String?
//    let post_date: String?
//    let deadline: String?
//
//    // Company Info
//    let c_id: Int
//    let CompanyName: String?
//    let CompanyEmail: String?
//    let CompanyAddress: String?
//    let CompanyLogo: String?
//
//    // Skills
//    let Skills: [AD_SkillItem]?
//
//    // Courses
//    let CourseRequirements: [AD_CourseItem]?
//}
//
//
//// MARK: - SKILLS
//struct AD_SkillItem: Decodable {
//    let skill_name: String
//    let required_count: Int
//    let language_or_framework: String?
//}
//
//
//// MARK: - COURSES
//struct AD_CourseItem: Decodable {
//    let Course_No: String?
//    let Course_Desc: String?
//    let Required_Grade: String?
//}
import Foundation

//struct ADInternshipModel: Identifiable, Decodable {
//    var id: Int { jobintern_id }
//
//    let jobintern_id: Int
//    let jobintern_title: String
//    let job_description: String?
//    let job_type: String?
//    let job_location: String?
//    let work_mode: String?
//    let stipend_amount: Double?
//    let employment_type: String?
//    let estimated_duration_weeks: Int?
//    let min_cgpa: Double?
//    let Required_Semester: Int?
//    let status: String?
//    let post_date: String?
//    let deadline: String?
//
//    // Company Info
//    let c_id: Int
//    let CompanyName: String?
//    let CompanyEmail: String?
//    let CompanyAddress: String?
//    let CompanyLogo: String?
//
//    // Skills
//    let Skills: [AD_SkillItem]?
//
//    // Courses
//    let CourseRequirements: [AD_CourseItem]?
//
//    // New fields for approval status
//    let approval_status: String?  // "approved" or "rejected"
//    let approval_date: String?
//    let rejection_reason: String?  // Reason if rejected
//}
//
//// MARK: - SKILLS
//struct AD_SkillItem: Decodable {
//    let skill_name: String
//    let required_count: Int
//    let language_or_framework: String?
//}
//
//// MARK: - COURSES
//struct AD_CourseItem: Decodable {
//    let Course_No: String?
//    let Course_Desc: String?
//    let Required_Grade: String?
//}
//


struct ADInternshipModel: Identifiable, Decodable {
    var id: Int { jobintern_id }

    let jobintern_id: Int
    let jobintern_title: String
    let job_description: String?
    let job_type: String?
    let job_location: String?
    let work_mode: String?
    let stipend_amount: Double?
    let employment_type: String?
    let estimated_duration_weeks: Int?
    let min_cgpa: Double?
    let Required_Semester: Int?
    let status: String?
    let post_date: String?
    let deadline: String?

    // Company Info
    let c_id: Int
    let CompanyName: String?
    let CompanyEmail: String?
    let CompanyAddress: String?
    let CompanyLogo: String?

    // Skills
    let Skills: [AD_SkillItem]?

    // Courses
    let CourseRequirements: [AD_CourseItem]?
    
    // New fields for approval status (make these mutable)
    var approval_status: String?  // Change from let to var to make it mutable
    var approval_date: String?
    var rejection_reason: String?  // Change from let to var to make it mutable
}

// MARK: - SKILLS
struct AD_SkillItem: Decodable {
    let skill_name: String
    let required_count: Int
    let language_or_framework: String?
}

// MARK: - COURSES
struct AD_CourseItem: Decodable {
    let Course_No: String?
    let Course_Desc: String?
    let Required_Grade: String?
}
