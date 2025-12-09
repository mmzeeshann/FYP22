////
////  CompanyInternshipPostingView.swift
////  FYPILOMS
////
////  Created by Malik Zeeshan on 25/11/2025.
////
//
//import SwiftUI
//
//struct CompanyInternshipPostingView: View {
//
//    // MARK: - Form Fields
//    @State private var title = ""
//    @State private var location = ""
//    @State private var durationWeeks = ""
//    @State private var deadline = ""
//    @State private var description = ""
//    @State private var minCGPA = "2.5"
//    @State private var requiredSemester = ""
//
//    // Work Mode Picker
//    @State private var selectedWorkMode = "onsite"
//
//    // Skill inputs
//    @State private var skillName = ""
//    @State private var skillCount = ""
//    @State private var skillFramework = ""
//
//    @State private var totalInternees = 0
//    @State private var addedSkills: [SkillModel] = []
//    @State private var addedCourses: [CourseModel] = []
//
//    @Environment(\.presentationMode) var presentationMode
//    @State private var showSuccessAlert = false
//    @State private var isPosting = false
//
//    var companyId: Int = 1
//    var jfId: Int = 1
//
//    var body: some View {
//        ScrollView {
//            VStack(alignment: .leading, spacing: 20) {
//
//                Text("Internship Posting")
//                    .font(.title2).bold()
//                    .padding(.top)
//
//                postingFieldsSection
//                workModeSection
//                academicRequirementsSection
//                requiredSkillsSection
//                postButton
//            }
//            .padding()
//        }
//        .navigationTitle("Internship Posting")
//        .alert("Internship Posted Successfully!", isPresented: $showSuccessAlert) {
//            Button("OK") {
//                presentationMode.wrappedValue.dismiss()
//            }
//        }
//    }
//
//    // MARK: - DETAILS
//    var postingFieldsSection: some View {
//        Group {
//            Text("Details")
//                .font(.headline)
//
//            Group {
//                TextField("Title", text: $title)
//                TextField("Location", text: $location)
//                TextField("Duration (weeks)", text: $durationWeeks)
//                    .keyboardType(.numberPad)
//                TextField("Deadline (YYYY-MM-DD)", text: $deadline)
//                TextField("Description", text: $description)
//            }
//            .textFieldStyle(RoundedBorderTextFieldStyle())
//        }
//    }
//
//    // MARK: - WORK MODE PICKER
//    var workModeSection: some View {
//        VStack(alignment: .leading, spacing: 10) {
//            Text("Work Mode")
//                .font(.headline)
//
//            Picker("Work Mode", selection: $selectedWorkMode) {
//                Text("Onsite").tag("onsite")
//                Text("Remote").tag("remote")
//                Text("Hybrid").tag("hybrid")
//            }
//            .pickerStyle(SegmentedPickerStyle())
//        }
//    }
//
//    // MARK: - COURSES
//    var academicRequirementsSection: some View {
//        Group {
//            Text("📚 Academic Requirements").font(.headline)
//
//            NavigationLink(destination: CourseSelectionView(selectedCourses: $addedCourses)) {
//                Text("+ Add Course")
//                    .padding()
//                    .frame(maxWidth: .infinity)
//                    .background(Color.blue)
//                    .foregroundColor(.white)
//                    .cornerRadius(8)
//            }
//
//            ForEach(addedCourses) { course in
//                HStack {
//                    Text("\(course.name) (Grade: \(course.grade))")
//                    Spacer()
//                    Button {
//                        addedCourses.removeAll { $0.id == course.id }
//                    } label: {
//                        Image(systemName: "trash.fill").foregroundColor(.red)
//                    }
//                }
//                .padding()
//                .background(Color.blue.opacity(0.1))
//                .cornerRadius(8)
//            }
//
//            TextField("Minimum CGPA (Default 2.5)", text: $minCGPA)
//                .keyboardType(.decimalPad)
//                .textFieldStyle(RoundedBorderTextFieldStyle())
//
//            TextField("Required Semester (optional)", text: $requiredSemester)
//                .keyboardType(.numberPad)
//                .textFieldStyle(RoundedBorderTextFieldStyle())
//        }
//    }
//
//    // MARK: - SKILLS
//    var requiredSkillsSection: some View {
//        VStack(alignment: .leading, spacing: 15) {
//
//            HStack {
//                Image(systemName: "brain.head.profile")
//                    .foregroundColor(.red)
//                Text("Required Skills")
//                    .font(.headline)
//            }
//
//            TextField("Skill / Technology", text: $skillName)
//                .textFieldStyle(RoundedBorderTextFieldStyle())
//
//            TextField("Required Count", text: $skillCount)
//                .keyboardType(.numberPad)
//                .textFieldStyle(RoundedBorderTextFieldStyle())
//
//            TextField("Framework / Language (optional)", text: $skillFramework)
//                .textFieldStyle(RoundedBorderTextFieldStyle())
//
//            Text("Total Internees: \(totalInternees)")
//                .font(.subheadline)
//                .foregroundColor(.gray)
//
//            Button(action: {
//                addSkill()
//            }) {
//                HStack {
//                    Image(systemName: "plus")
//                    Text("Add Skill")
//                        .fontWeight(.medium)
//                }
//                .frame(maxWidth: .infinity)
//                .padding()
//                .background(Color.blue)
//                .foregroundColor(.white)
//                .cornerRadius(10)
//            }
//
//            ForEach(addedSkills) { skill in
//                HStack {
//                    Text("\(skill.name) (\(skill.count))")
//                        .foregroundColor(.white)
//
//                    Spacer()
//
//                    Button {
//                        deleteSkill(skill)
//                    } label: {
//                        Image(systemName: "trash.fill").foregroundColor(.red)
//                    }
//                }
//                .padding()
//                .background(Color.blue)
//                .cornerRadius(10)
//            }
//
//        }
//        .padding()
//        .background(Color.white)
//        .cornerRadius(15)
//        .shadow(radius: 2)
//    }
//
//    func addSkill() {
//        guard !skillName.isEmpty,
//              let count = Int(skillCount),
//              count > 0
//        else { return }
//
//        let newSkill = SkillModel(
//            name: skillName,
//            count: count,
//            framework: skillFramework.isEmpty ? nil : skillFramework
//        )
//
//        addedSkills.append(newSkill)
//        totalInternees = addedSkills.reduce(0) { $0 + $1.count }
//
//        skillName = ""
//        skillCount = ""
//        skillFramework = ""
//    }
//
//    func deleteSkill(_ skill: SkillModel) {
//        addedSkills.removeAll { $0.id == skill.id }
//        totalInternees = addedSkills.reduce(0) { $0 + $1.count }
//    }
//
//    // MARK: - POST BUTTON
//    var postButton: some View {
//        Button {
//            submitPost()
//        } label: {
//            Text(isPosting ? "Posting..." : "Post Internship")
//                .foregroundColor(.white)
//                .frame(maxWidth: .infinity)
//                .padding()
//                .background(isPosting ? Color.gray : Color.green)
//                .cornerRadius(10)
//        }
//        .disabled(isPosting)
//        .padding(.top)
//    }
//
//    // MARK: - API CALL
//    func submitPost() {
//        isPosting = true
//
//        Task {
//            do {
//                let dto = PostInternshipDTO(
//                    c_id: companyId,
//                    jf_id: jfId,
//                    jobintern_title: title,
//                    job_description: description,
//                    job_type: "Internship",
//                    job_location: location,
//                    work_mode: selectedWorkMode,
//                    stipend_amount: 0,
//                    employment_type: "Internship",
//
//                    estimated_duration_weeks: Int(durationWeeks) ?? 0,
//                    min_cgpa: Double(minCGPA) ?? 2.5,
//                    Required_Semester: Int(requiredSemester) ?? 0,
//
//                    deadline: "\(deadline)T00:00:00",   // FIXED
//
//                    image_url: "",
//
//                    skills: addedSkills.map {
//                        SkillDTO(
//                            skill_name: $0.name,
//                            required_count: $0.count,
//                            language_or_framework: $0.framework
//                        )
//                    },
//
//                    courses: addedCourses.map {
//                        CourseDTO(
//                            Course_No: nil,
//                            Course_Desc: $0.name,
//                            Required_Grade: $0.grade
//                        )
//                    }
//                )
//
//                print("\n📤 JSON SENT TO SERVER:")
//                print(String(data: try! JSONEncoder().encode(dto), encoding: .utf8)!)
//
//                let success = try await APIService.shared.postInternship(dto)
//
//                if success {
//                    showSuccessAlert = true
//                }
//
//            } catch {
//                print("❌ Error posting internship:", error.localizedDescription)
//            }
//
//            isPosting = false
//        }
//    }
//}
//
//// MARK: - DTOs
//struct PostInternshipDTO: Encodable {
//    let c_id: Int
//    let jf_id: Int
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
//    let deadline: String?
//    let image_url: String?
//    let skills: [SkillDTO]
//    let courses: [CourseDTO]
//}
//
//struct SkillDTO: Encodable {
//    let skill_name: String
//    let required_count: Int
//    let language_or_framework: String?
//}
//
//struct CourseDTO: Encodable {
//    let Course_No: String?
//    let Course_Desc: String?
//    let Required_Grade: String?
//}
//
//// MARK: - API
//class APIService {
//
//    static let shared = APIService()
//    private let baseURL = "http://10.211.55.6/ILOMSAppWebApi/api/company"
//
//    private init() {}
//
//    func postInternship(_ dto: PostInternshipDTO) async throws -> Bool {
//
//        guard let url = URL(string: "\(baseURL)/post-internship") else {
//            throw URLError(.badURL)
//        }
//
//        var request = URLRequest(url: url)
//        request.httpMethod = "POST"
//        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
//        request.httpBody = try JSONEncoder().encode(dto)
//
//        let (data, response) = try await URLSession.shared.data(for: request)
//
//        if let http = response as? HTTPURLResponse,
//           !(200...299).contains(http.statusCode) {
//
//            print("❌ Server Error:", http.statusCode)
//            print(String(data: data, encoding: .utf8) ?? "")
//            return false
//        }
//
//        return true
//    }
//}
//
//
////
////  CompanyInternshipPostingView.swift
////  FYPILOMS
////
////  Created by Malik Zeeshan on 25/11/2025.
////
////
////  CompanyInternshipPostingView.swift
////  FYPILOMS
////
////  Created by Malik Zeeshan on 25/11/2025.
////
//
//  CompanyInternshipPostingView.swift
//  FYPILOMS
//
//  Created by Malik Zeeshan on 25/11/2025.
//
//
//import SwiftUI
//
//struct CompanyInternshipPostingView: View {
//
//    // MARK: - Form Fields
//    @State private var title = ""
//    @State private var location = ""
//    @State private var durationWeeks = ""
//    @State private var deadline = ""          // format: YYYY-MM-DD
//    @State private var description = ""
//    @State private var minCGPA = "2.5"
//    @State private var requiredSemester = ""
//
//    // Skill inputs
//    @State private var skillName = ""
//    @State private var skillCount = ""
//    @State private var skillFramework = ""
//
//    @State private var totalInternees = 0
//    @State private var addedSkills: [SkillModel] = []
//    @State private var addedCourses: [CourseModel] = []
//
//    @Environment(\.presentationMode) var presentationMode
//    @State private var showSuccessAlert = false
//    @State private var isPosting = false
//
//    // You can set these from outside if needed
//    var companyId: Int = 1
//    var jfId: Int? = 1          // optional to allow null
//
//    var body: some View {
//        ScrollView {
//            VStack(alignment: .leading, spacing: 20) {
//
//                Text("Internship Posting")
//                    .font(.title2).bold()
//                    .padding(.top)
//
//                postingFieldsSection
//                academicRequirementsSection
//                requiredSkillsSection
//                postButton
//            }
//            .padding()
//        }
//        .navigationTitle("Internship Posting")
//        .alert("Internship Posted Successfully!", isPresented: $showSuccessAlert) {
//            Button("OK") {
//                presentationMode.wrappedValue.dismiss()
//            }
//        }
//    }
//
//    // MARK: - DETAILS
//    var postingFieldsSection: some View {
//        Group {
//            Text("Details")
//                .font(.headline)
//
//            Group {
//                TextField("Title", text: $title)
//
//                TextField("Location", text: $location)
//
//                TextField("Duration (weeks)", text: $durationWeeks)
//                    .keyboardType(.numberPad)
//
//                TextField("Deadline (YYYY-MM-DD)", text: $deadline)
//
//                TextField("Description", text: $description)
//            }
//            .textFieldStyle(RoundedBorderTextFieldStyle())
//        }
//    }
//
//    // MARK: - COURSES + ACADEMIC
//    var academicRequirementsSection: some View {
//        Group {
//            Text("📚 Academic Requirements").font(.headline)
//
//            NavigationLink(destination: CourseSelectionView(selectedCourses: $addedCourses)) {
//                Text("+ Add Course")
//                    .padding()
//                    .frame(maxWidth: .infinity)
//                    .background(Color.blue)
//                    .foregroundColor(.white)
//                    .cornerRadius(8)
//            }
//
//            ForEach(addedCourses) { course in
//                HStack {
//                    Text("\(course.name) (Grade: \(course.grade))")
//                    Spacer()
//                    Button {
//                        addedCourses.removeAll { $0.id == course.id }
//                    } label: {
//                        Image(systemName: "trash.fill").foregroundColor(.red)
//                    }
//                }
//                .padding()
//                .background(Color.blue.opacity(0.1))
//                .cornerRadius(8)
//            }
//
//            TextField("Minimum CGPA (Default 2.5)", text: $minCGPA)
//                .keyboardType(.decimalPad)
//                .textFieldStyle(RoundedBorderTextFieldStyle())
//
//            TextField("Required Semester (optional)", text: $requiredSemester)
//                .keyboardType(.numberPad)
//                .textFieldStyle(RoundedBorderTextFieldStyle())
//        }
//    }
//
//    // MARK: - SKILLS
//    var requiredSkillsSection: some View {
//        VStack(alignment: .leading, spacing: 15) {
//
//            HStack {
//                Image(systemName: "brain.head.profile")
//                    .foregroundColor(.red)
//                Text("Required Skills")
//                    .font(.headline)
//            }
//
//            TextField("Skill / Technology", text: $skillName)
//                .textFieldStyle(RoundedBorderTextFieldStyle())
//
//            TextField("Required Count", text: $skillCount)
//                .keyboardType(.numberPad)
//                .textFieldStyle(RoundedBorderTextFieldStyle())
//
//            TextField("Framework / Language (optional)", text: $skillFramework)
//                .textFieldStyle(RoundedBorderTextFieldStyle())
//
//            Text("Total Internees: \(totalInternees)")
//                .font(.subheadline)
//                .foregroundColor(.gray)
//
//            Button(action: {
//                addSkill()
//            }) {
//                HStack {
//                    Image(systemName: "plus")
//                    Text("Add Skill")
//                        .fontWeight(.medium)
//                }
//                .frame(maxWidth: .infinity)
//                .padding()
//                .background(Color.blue)
//                .foregroundColor(.white)
//                .cornerRadius(10)
//            }
//
//            ForEach(addedSkills) { skill in
//                HStack {
//                    Text("\(skill.name) (\(skill.count))")
//                        .foregroundColor(.white)
//
//                    Spacer()
//
//                    Button {
//                        deleteSkill(skill)
//                    } label: {
//                        Image(systemName: "trash.fill").foregroundColor(.red)
//                    }
//                }
//                .padding()
//                .background(Color.blue)
//                .cornerRadius(10)
//            }
//
//        }
//        .padding()
//        .background(Color.white)
//        .cornerRadius(15)
//        .shadow(radius: 2)
//    }
//
//    // MARK: - SKILL LOGIC
//    func addSkill() {
//        guard !skillName.isEmpty,
//              let count = Int(skillCount),
//              count > 0
//        else { return }
//
//        let newSkill = SkillModel(
//            name: skillName,
//            count: count,
//            framework: skillFramework.isEmpty ? nil : skillFramework
//        )
//
//        addedSkills.append(newSkill)
//        totalInternees = addedSkills.reduce(0) { $0 + $1.count }
//
//        skillName = ""
//        skillCount = ""
//        skillFramework = ""
//    }
//
//    func deleteSkill(_ skill: SkillModel) {
//        addedSkills.removeAll { $0.id == skill.id }
//        totalInternees = addedSkills.reduce(0) { $0 + $1.count }
//    }
//
//    // MARK: - POST BUTTON
//    var postButton: some View {
//        Button {
//            submitPost()
//        } label: {
//            Text(isPosting ? "Posting..." : "Post Internship")
//                .foregroundColor(.white)
//                .frame(maxWidth: .infinity)
//                .padding()
//                .background(isPosting ? Color.gray : Color.green)
//                .cornerRadius(10)
//        }
//        .disabled(isPosting)
//        .padding(.top)
//    }
//
//    // MARK: - API CALL
//    func submitPost() {
//        // basic guard – you can add more validation if you want
//        guard !title.isEmpty,
//              !location.isEmpty,
//              !durationWeeks.isEmpty,
//              !deadline.isEmpty else {
//            return
//        }
//
//        isPosting = true
//
//        Task {
//            do {
//                let dto = PostInternshipDTO(
//                    c_id: companyId,
//                    jf_id: jfId,                                  // can be null or 1
//
//                    jobintern_title: title,
//                    job_description: description,
//
//                    // EXACTLY like your Postman JSON:
//                    job_type: "Internship",                       // "Internship"
//                    job_location: location,
//                    work_mode: nil,                               // null from app
//                    stipend_amount: nil,                          // null from app
//                    employment_type: nil,                         // null from app
//
//                    estimated_duration_weeks: Int(durationWeeks),
//                    min_cgpa: Double(minCGPA),
//                    Required_Semester: Int(requiredSemester),
//
//                    // "YYYY-MM-DDT23:59:59" or 00:00:00 – pick one
//                    deadline: "\(deadline)T23:59:59",
//
//                    image_url: nil,                               // null
//
//                    skills: addedSkills.map {
//                        SkillDTO(
//                            skill_name: $0.name,
//                            required_count: $0.count,
//                            language_or_framework: $0.framework
//                        )
//                    },
//
//                    courses: addedCourses.map {
//                        CourseDTO(
//                            Course_No: nil,                        // you’re not storing course no in CourseModel
//                            Course_Desc: $0.name,
//                            Required_Grade: $0.grade
//                        )
//                    }
//                )
//
//                let encoder = JSONEncoder()
//                encoder.outputFormatting = [.prettyPrinted]
//
//                if let jsonString = String(data: try encoder.encode(dto), encoding: .utf8) {
//                    print("\n📤 JSON SENT TO SERVER:")
//                    print(jsonString)
//                }
//
//                let success = try await APIService.shared.postInternship(dto)
//
//                if success {
//                    showSuccessAlert = true
//                }
//
//            } catch {
//                print("❌ Error posting internship:", error.localizedDescription)
//            }
//
//            isPosting = false
//        }
//    }
//}
//
//// MARK: - DTOs (must match ASP.NET DTO)
//
//struct PostInternshipDTO: Encodable {
//    let c_id: Int
//    let jf_id: Int?
//
//    let jobintern_title: String
//    let job_description: String?
//
//    let job_type: String?            // "Internship"
//    let job_location: String?
//    let work_mode: String?           // should be null from app
//    let stipend_amount: Double?      // null
//    let employment_type: String?     // null
//
//    let estimated_duration_weeks: Int?
//    let min_cgpa: Double?
//    let Required_Semester: Int?
//
//    let deadline: String?
//    let image_url: String?
//
//    let skills: [SkillDTO]
//    let courses: [CourseDTO]
//}
//
//struct SkillDTO: Encodable {
//    let skill_name: String
//    let required_count: Int
//    let language_or_framework: String?
//}
//
//struct CourseDTO: Encodable {
//    let Course_No: String?
//    let Course_Desc: String?
//    let Required_Grade: String?
//}
//
//// MARK: - API SERVICE
//
//class APIService {
//
//    static let shared = APIService()
//    private let baseURL = "http://10.211.55.6/ILOMSAppWebApi/api/company"
//
//    private init() {}
//
//    func postInternship(_ dto: PostInternshipDTO) async throws -> Bool {
//
//        guard let url = URL(string: "\(baseURL)/post-internship") else {
//            throw URLError(.badURL)
//        }
//
//        var request = URLRequest(url: url)
//        request.httpMethod = "POST"
//        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
//        request.httpBody = try JSONEncoder().encode(dto)
//
//        let (data, response) = try await URLSession.shared.data(for: request)
//
//        if let http = response as? HTTPURLResponse,
//           !(200...299).contains(http.statusCode) {
//
//            print("❌ Server Error:", http.statusCode)
//            print(String(data: data, encoding: .utf8) ?? "")
//            return false
//        }
//
//        // if you want, decode the response { message, jobintern_id } here
//        print("✅ Internship post response:")
//        print(String(data: data, encoding: .utf8) ?? "")
//
//        return true
//    }
//}
import SwiftUI

struct CompanyInternshipPostingView: View {

    // MARK: - Form Fields
    @State private var title = ""
    @State private var location = ""
    @State private var durationWeeks = ""
    @State private var deadline = ""          // format: YYYY-MM-DD
    @State private var description = ""
    @State private var minCGPA = "2.5"
    @State private var requiredSemester = ""

    // Skill inputs
    @State private var skillName = ""
    @State private var skillCount = ""
    @State private var skillFramework = ""

    @State private var totalInternees = 0
    @State private var addedSkills: [SkillModel] = []
    @State private var addedCourses: [CourseModel] = []

    @Environment(\.presentationMode) var presentationMode
    @State private var showSuccessAlert = false
    @State private var isPosting = false

    // You can set these from outside if needed
    var companyId: Int = 1
    var jfId: Int? = 1          // optional to allow null
    
    // For editing mode
    var internshipToEdit: CompanyInternship? = nil
    var isEditMode: Bool { internshipToEdit != nil }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    Text(isEditMode ? "Edit Internship" : "Internship Posting")
                        .font(.title2).bold()
                        .padding(.top)

                    postingFieldsSection
                    academicRequirementsSection
                    requiredSkillsSection
                    postButton
                }
                .padding()
            }
            .navigationTitle(isEditMode ? "Edit Internship" : "Internship Posting")
        }
        .onAppear {
            if let internship = internshipToEdit {
                loadInternshipData(intership: internship)
            }
        }
        .alert(isEditMode ? "Internship Updated Successfully!" : "Internship Posted Successfully!", isPresented: $showSuccessAlert) {
            Button("OK") {
                presentationMode.wrappedValue.dismiss()
            }
        }
    }
    
    // MARK: - Load Internship Data for Editing
    private func loadInternshipData(intership: CompanyInternship) {
        title = intership.jobintern_title
        location = intership.job_location ?? ""
        durationWeeks = intership.estimated_duration_weeks.map { String($0) } ?? ""
        description = intership.job_description ?? ""
        minCGPA = intership.min_cgpa.map { String($0) } ?? "2.5"
        requiredSemester = intership.Required_Semester.map { String($0) } ?? ""
        
        // Parse deadline date
        if let deadlineStr = intership.deadline {
            let inputFormatter = DateFormatter()
            inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
            inputFormatter.locale = Locale(identifier: "en_US_POSIX")
            
            if let date = inputFormatter.date(from: deadlineStr) {
                let outputFormatter = DateFormatter()
                outputFormatter.dateFormat = "yyyy-MM-dd"
                deadline = outputFormatter.string(from: date)
            } else {
                // Try alternative format
                let altFormatter = DateFormatter()
                altFormatter.dateFormat = "yyyy-MM-dd"
                if altFormatter.date(from: deadlineStr) != nil {
                    deadline = deadlineStr
                }
            }
        }
        
        // Load skills
        addedSkills = intership.Skills.map { skill in
            SkillModel(
                name: skill.skill_name,
                count: skill.required_count ?? 0,
                framework: skill.language_or_framework
            )
        }
        
        // Load courses
        addedCourses = intership.CourseRequirements.map { course in
            CourseModel(
                name: course.Course_Desc ?? "",
                grade: course.Required_Grade ?? ""
            )
        }
    }

    // MARK: - DETAILS
    var postingFieldsSection: some View {
        Group {
            Text("Details")
                .font(.headline)

            Group {
                TextField("Title", text: $title)

                TextField("Location", text: $location)

                TextField("Duration (weeks)", text: $durationWeeks)
                    .keyboardType(.numberPad)

                TextField("Deadline (YYYY-MM-DD)", text: $deadline)

                TextField("Description", text: $description)
            }
            .textFieldStyle(RoundedBorderTextFieldStyle())
        }
    }

    // MARK: - COURSES + ACADEMIC
    var academicRequirementsSection: some View {
        Group {
            Text("📚 Academic Requirements").font(.headline)

            NavigationLink(destination: CourseSelectionView(selectedCourses: $addedCourses)) {
                Text("+ Add Course")
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }

            ForEach(addedCourses) { course in
                HStack {
                    Text("\(course.name) (Grade: \(course.grade))")
                    Spacer()
                    Button {
                        addedCourses.removeAll { $0.id == course.id }
                    } label: {
                        Image(systemName: "trash.fill").foregroundColor(.red)
                    }
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
            }

            TextField("Minimum CGPA (Default 2.5)", text: $minCGPA)
                .keyboardType(.decimalPad)
                .textFieldStyle(RoundedBorderTextFieldStyle())

            TextField("Required Semester (optional)", text: $requiredSemester)
                .keyboardType(.numberPad)
                .textFieldStyle(RoundedBorderTextFieldStyle())
        }
    }

    // MARK: - SKILLS
    var requiredSkillsSection: some View {
        VStack(alignment: .leading, spacing: 15) {

            HStack {
                Image(systemName: "brain.head.profile")
                    .foregroundColor(.red)
                Text("Required Skills")
                    .font(.headline)
            }

            TextField("Skill / Technology", text: $skillName)
                .textFieldStyle(RoundedBorderTextFieldStyle())

            TextField("Required Count", text: $skillCount)
                .keyboardType(.numberPad)
                .textFieldStyle(RoundedBorderTextFieldStyle())

            TextField("Framework / Language (optional)", text: $skillFramework)
                .textFieldStyle(RoundedBorderTextFieldStyle())

            Text("Total Internees: \(totalInternees)")
                .font(.subheadline)
                .foregroundColor(.gray)

            Button(action: {
                addSkill()
            }) {
                HStack {
                    Image(systemName: "plus")
                    Text("Add Skill")
                        .fontWeight(.medium)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
            }

            ForEach(addedSkills) { skill in
                HStack {
                    Text("\(skill.name) (\(skill.count))")
                        .foregroundColor(.white)

                    Spacer()

                    Button {
                        deleteSkill(skill)
                    } label: {
                        Image(systemName: "trash.fill").foregroundColor(.red)
                    }
                }
                .padding()
                .background(Color.blue)
                .cornerRadius(10)
            }

        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(radius: 2)
    }

    // MARK: - SKILL LOGIC
    func addSkill() {
        guard !skillName.isEmpty,
              let count = Int(skillCount),
              count > 0
        else { return }

        let newSkill = SkillModel(
            name: skillName,
            count: count,
            framework: skillFramework.isEmpty ? nil : skillFramework
        )

        addedSkills.append(newSkill)
        totalInternees = addedSkills.reduce(0) { $0 + $1.count }

        skillName = ""
        skillCount = ""
        skillFramework = ""
    }

    func deleteSkill(_ skill: SkillModel) {
        addedSkills.removeAll { $0.id == skill.id }
        totalInternees = addedSkills.reduce(0) { $0 + $1.count }
    }

    // MARK: - POST BUTTON
    var postButton: some View {
        Button {
            submitPost()
        } label: {
            Text(isPosting ? "Posting..." : "Post Internship")
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(isPosting ? Color.gray : Color.green)
                .cornerRadius(10)
        }
        .disabled(isPosting)
        .padding(.top)
    }

    // MARK: - API CALL
    func submitPost() {
        // basic guard – you can add more validation if you want
        guard !title.isEmpty,
              !location.isEmpty,
              !durationWeeks.isEmpty,
              !deadline.isEmpty else {
            return
        }

        isPosting = true

        Task {
            do {
                let dto = PostInternshipDTO(
                    c_id: companyId,
                    jf_id: jfId,                                  // can be null or 1

                    jobintern_title: title,
                    job_description: description,

                    // EXACTLY like your Postman JSON:
                    job_type: "Internship",                       // "Internship"
                    job_location: location,
                    work_mode: nil,                               // null from app
                    stipend_amount: nil,                          // null from app
                    employment_type: nil,                         // null from app

                    estimated_duration_weeks: Int(durationWeeks),
                    min_cgpa: Double(minCGPA),
                    Required_Semester: Int(requiredSemester),

                    deadline: "\(deadline)T23:59:59",
                    image_url: nil,                               // null

                    skills: addedSkills.map {
                        SkillDTO(
                            skill_name: $0.name,
                            required_count: $0.count,
                            language_or_framework: $0.framework
                        )
                    },

                    courses: addedCourses.map {
                        CourseDTO(
                            Course_No: nil,                        // you’re not storing course no in CourseModel
                            Course_Desc: $0.name,
                            Required_Grade: $0.grade
                        )
                    }
                )

                let encoder = JSONEncoder()
                encoder.outputFormatting = [.prettyPrinted]

                if let jsonString = String(data: try encoder.encode(dto), encoding: .utf8) {
                    print("\n📤 JSON SENT TO SERVER:")
                    print(jsonString)
                }

                let success: Bool
                if isEditMode, let internshipId = internshipToEdit?.jobintern_id {
                    success = try await APIService.shared.updateInternship(internshipId: internshipId, dto: dto)
                } else {
                    success = try await APIService.shared.postInternship(dto)
                }

                if success {
                    showSuccessAlert = true
                }

            } catch {
                print("❌ Error posting internship:", error.localizedDescription)
            }

            isPosting = false
        }
    }
}

// MARK: - DTOs (must match ASP.NET DTO)

struct PostInternshipDTO: Encodable {
    let c_id: Int
    let jf_id: Int?

    let jobintern_title: String
    let job_description: String?

    let job_type: String?            // "Internship"
    let job_location: String?
    let work_mode: String?           // should be null from app
    let stipend_amount: Double?      // null
    let employment_type: String?     // null

    let estimated_duration_weeks: Int?
    let min_cgpa: Double?
    let Required_Semester: Int?

    let deadline: String?
    let image_url: String?

    let skills: [SkillDTO]
    let courses: [CourseDTO]
}

struct SkillDTO: Encodable {
    let skill_name: String
    let required_count: Int
    let language_or_framework: String?
}

struct CourseDTO: Encodable {
    let Course_No: String?
    let Course_Desc: String?
    let Required_Grade: String?
}

// MARK: - API SERVICE

class APIService {

    static let shared = APIService()
    private let baseURL = "http://10.211.55.6/ILOMSAppWebApi/api/company"

    private init() {}

    func postInternship(_ dto: PostInternshipDTO) async throws -> Bool {

        guard let url = URL(string: "\(baseURL)/post-internship") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(dto)

        let (data, response) = try await URLSession.shared.data(for: request)

        if let http = response as? HTTPURLResponse,
           !(200...299).contains(http.statusCode) {

            print("❌ Server Error:", http.statusCode)
            print(String(data: data, encoding: .utf8) ?? "")
            return false
        }

        print("✅ Internship post response:")
        print(String(data: data, encoding: .utf8) ?? "")

        return true
    }
    
    func updateInternship(internshipId: Int, dto: PostInternshipDTO) async throws -> Bool {
        guard let url = URL(string: "\(baseURL)/update-internship/\(internshipId)") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(dto)

        let (data, response) = try await URLSession.shared.data(for: request)

        if let http = response as? HTTPURLResponse,
           !(200...299).contains(http.statusCode) {
            print("❌ Server Error:", http.statusCode)
            print(String(data: data, encoding: .utf8) ?? "")
            return false
        }

        print("✅ Internship update response:")
        print(String(data: data, encoding: .utf8) ?? "")

        return true
    }
}
