//
//  Models.swift
//  FYPILOMS
//
//  Created by Malik Zeeshan on 03/12/2025.
//
//
//import Foundation
//import SwiftUI
//
//// MARK: - Models
//
//struct Company: Identifiable, Codable {
//    let id: Int
//    let name: String
//    
//    enum CodingKeys: String, CodingKey {
//        case id = "c_id"
//        case name = "c_name"
//    }
//}
//
//struct JoinedStudent: Identifiable, Codable {
//    let id = UUID()
//    let appId: Int
//    let jobId: Int
//    let regNo: String
//    let joiningStatus: String
//    let joiningDate: String?
//    let expectedEndDate: String?
//    let companyRemarks: String?
//    let studentFeedback: String?
//    let jobTitle: String
//    let jobType: String?
//    let jobLocation: String?
//    let workMode: String?
//    let fullName: String
//    let email: String?
//    let profilePic: String?
//    
//    enum CodingKeys: String, CodingKey {
//        case appId = "app_id"
//        case jobId = "job_id"
//        case regNo = "Reg_No"
//        case joiningStatus = "joining_status"
//        case joiningDate = "joining_date"
//        case expectedEndDate = "expected_end_date"
//        case companyRemarks = "company_remarks"
//        case studentFeedback = "student_feedback"
//        case jobTitle = "jobintern_title"
//        case jobType = "job_type"
//        case jobLocation = "job_location"
//        case workMode = "work_mode"
//        case fullName = "FullName"
//        case email = "s_email"
//        case profilePic = "s_profilepic"
//    }
//}
//
//struct JoinedStudentsAPIResponse: Codable {
//    let success: Bool
//    let message: String
//    let data: [JoinedStudent]
//}
