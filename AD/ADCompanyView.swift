//import SwiftUI
//
//// MARK: - Company Card View (Updated with View Students button)
//struct CompanyCard: View {
//    let company: Company
//    let onViewStudents: () -> Void
//
//    var body: some View {
//        VStack(alignment: .leading, spacing: 0) {
//            // Company Info
//            HStack(spacing: 16) {
//                ZStack {
//                    Circle()
//                        .fill(Color.blue.opacity(0.1))
//                        .frame(width: 50, height: 50)
//
//                    Image(systemName: "building.2")
//                        .font(.system(size: 22))
//                        .foregroundColor(.blue)
//                }
//
//                VStack(alignment: .leading, spacing: 4) {
//                    Text(company.name)
//                        .font(.system(size: 16, weight: .semibold))
//                        .foregroundColor(.black)
//
//                    Text("ID: \(company.id)")
//                        .font(.system(size: 13))
//                        .foregroundColor(.gray)
//                }
//
//                Spacer()
//
//                Image(systemName: "chevron.right")
//                    .font(.system(size: 14))
//                    .foregroundColor(.gray)
//            }
//            .padding(16)
//
//            Divider()
//                .padding(.horizontal, 16)
//
//            // View Students Button
//            Button(action: onViewStudents) {
//                HStack {
//                    Image(systemName: "person.3.fill")
//                        .font(.system(size: 14))
//
//                    Text("View Students")
//                        .font(.system(size: 14, weight: .medium))
//
//                    Spacer()
//                }
//                .foregroundColor(.green)
//                .padding(.horizontal, 16)
//                .padding(.vertical, 12)
//            }
//        }
//        .background(Color.white)
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.05), radius: 3, y: 1)
//    }
//}
//
//// MARK: - Joined Students View (Sheet)
//struct JoinedStudentsView: View {
//    let company: Company
//    let students: [JoinedStudent]
//    let isLoading: Bool
//    let error: String?
//    @Environment(\.dismiss) private var dismiss
//
//    var body: some View {
//        NavigationView {
//            VStack(spacing: 0) {
//                // Header
//                HStack {
//                    Button {
//                        dismiss()
//                    } label: {
//                        Image(systemName: "chevron.left")
//                            .font(.system(size: 18, weight: .medium))
//                            .foregroundColor(.black)
//                    }
//
//                    Spacer()
//
//                    Text("Students at \(company.name)")
//                        .font(.system(size: 18, weight: .semibold))
//                        .foregroundColor(.black)
//                        .lineLimit(1)
//                        .minimumScaleFactor(0.8)
//
//                    Spacer()
//
//                    Image(systemName: "chevron.left")
//                        .font(.system(size: 18))
//                        .foregroundColor(.clear)
//                }
//                .padding(.horizontal, 16)
//                .padding(.vertical, 12)
//                .background(Color.white)
//                .shadow(color: Color.black.opacity(0.05), radius: 2, y: 1)
//
//                if isLoading {
//                    Spacer()
//                    ProgressView("Loading Students...")
//                        .font(.system(size: 14))
//                        .foregroundColor(.gray)
//                    Spacer()
//                } else if let error = error {
//                    Spacer()
//                    errorView(error)
//                    Spacer()
//                } else if students.isEmpty {
//                    Spacer()
//                    emptyView
//                    Spacer()
//                } else {
//                    summaryView
//                    studentsListView
//                }
//            }
//            .background(Color(white: 0.97).ignoresSafeArea())
//        }
//    }
//
//    var summaryView: some View {
//        HStack {
//            VStack {
//                Text("\(students.count)")
//                    .font(.system(size: 24, weight: .bold))
//                    .foregroundColor(.green)
//                Text("Students")
//                    .font(.system(size: 12))
//                    .foregroundColor(.gray)
//            }
//            .frame(maxWidth: .infinity)
//
//            Divider()
//                .frame(height: 30)
//
//            VStack {
//                let currentCount = students.filter { student in
//                    if let endDateStr = student.expectedEndDate,
//                       let endDate = ISO8601DateFormatter().date(from: endDateStr) {
//                        return endDate > Date()
//                    }
//                    return true
//                }.count
//                Text("\(currentCount)")
//                    .font(.system(size: 24, weight: .bold))
//                    .foregroundColor(.blue)
//                Text("Active")
//                    .font(.system(size: 12))
//                    .foregroundColor(.gray)
//            }
//            .frame(maxWidth: .infinity)
//        }
//        .padding(12)
//        .background(Color.blue.opacity(0.05))
//        .cornerRadius(8)
//        .padding(.horizontal, 16)
//        .padding(.top, 12)
//    }
//
//    var studentsListView: some View {
//        List {
//            ForEach(students) { student in
//                studentRow(student)
//            }
//        }
//        .listStyle(PlainListStyle())
//    }
//
//    func studentRow(_ student: JoinedStudent) -> some View {
//        VStack(alignment: .leading, spacing: 12) {
//            // Student Info
//            HStack(spacing: 12) {
//                if let profilePic = student.profilePic, !profilePic.isEmpty,
//                   let url = URL(string: "http://10.211.55.6/ILOMSAppWebApi\(profilePic)") {
//                    AsyncImage(url: url) { image in
//                        image.resizable()
//                            .scaledToFill()
//                    } placeholder: {
//                        Image(systemName: "person.circle.fill")
//                            .foregroundColor(.blue)
//                    }
//                    .frame(width: 40, height: 40)
//                    .clipShape(Circle())
//                } else {
//                    Image(systemName: "person.circle.fill")
//                        .font(.system(size: 40))
//                        .foregroundColor(.blue)
//                }
//
//                VStack(alignment: .leading, spacing: 2) {
//                    Text(student.fullName)
//                        .font(.system(size: 16, weight: .semibold))
//                        .foregroundColor(.black)
//
//                    Text(student.regNo)
//                        .font(.system(size: 13))
//                        .foregroundColor(.gray)
//
//                    Text(student.email ?? "No email")
//                        .font(.system(size: 12))
//                        .foregroundColor(.gray)
//                        .lineLimit(1)
//                }
//            }
//
//            // Job Info
//            VStack(alignment: .leading, spacing: 6) {
//                Text(student.jobTitle)
//                    .font(.system(size: 14, weight: .semibold))
//                    .foregroundColor(.blue)
//
//                jobDetails(student)
//
//                // Dates
//                HStack(spacing: 16) {
//                    if let joinDate = student.joiningDate {
//                        Label(joinDate, systemImage: "calendar.badge.plus")
//                            .font(.system(size: 12))
//                            .foregroundColor(.green)
//                    }
//
//                    if let endDate = student.expectedEndDate {
//                        Label(endDate, systemImage: "calendar.badge.minus")
//                            .font(.system(size: 12))
//                            .foregroundColor(.orange)
//                    }
//                }
//            }
//
//            Divider()
//        }
//        .padding(.vertical, 8)
//    }
//
//    func jobDetails(_ student: JoinedStudent) -> some View {
//        HStack(spacing: 12) {
//            if let location = student.jobLocation {
//                Label(location, systemImage: "location.fill")
//                    .font(.system(size: 12))
//                    .foregroundColor(.gray)
//            }
//
//            if let type = student.jobType {
//                Label(type, systemImage: "briefcase.fill")
//                    .font(.system(size: 12))
//                    .foregroundColor(.gray)
//            }
//
//            if let mode = student.workMode {
//                Label(mode, systemImage: "laptopcomputer")
//                    .font(.system(size: 12))
//                    .foregroundColor(.gray)
//            }
//        }
//    }
//
//    func errorView(_ error: String) -> some View {
//        VStack(spacing: 12) {
//            Image(systemName: "exclamationmark.triangle.fill")
//                .font(.system(size: 50))
//                .foregroundColor(.orange)
//
//            Text("Error Loading Students")
//                .font(.system(size: 16, weight: .medium))
//                .foregroundColor(.gray)
//
//            Text(error)
//                .font(.system(size: 14))
//                .foregroundColor(.gray.opacity(0.7))
//                .multilineTextAlignment(.center)
//                .padding(.horizontal, 32)
//        }
//    }
//
//    var emptyView: some View {
//        VStack(spacing: 12) {
//            Image(systemName: "person.3.slash.fill")
//                .font(.system(size: 50))
//                .foregroundColor(.gray)
//
//            Text("No Students Joined")
//                .font(.system(size: 16, weight: .medium))
//                .foregroundColor(.gray)
//
//            Text("No students have joined this company yet")
//                .font(.system(size: 14))
//                .foregroundColor(.gray.opacity(0.7))
//        }
//    }
//}
//
//// MARK: - Companies List View (Sheet)
//struct CompaniesListView: View {
//    let companies: [Company]
//    @Environment(\.dismiss) private var dismiss
//
//    var body: some View {
//        NavigationView {
//            VStack(spacing: 0) {
//                // Header
//                HStack {
//                    Button {
//                        dismiss()
//                    } label: {
//                        Image(systemName: "chevron.left")
//                            .font(.system(size: 18, weight: .medium))
//                            .foregroundColor(.black)
//                    }
//
//                    Spacer()
//
//                    Text("All Companies")
//                        .font(.system(size: 18, weight: .semibold))
//                        .foregroundColor(.black)
//
//                    Spacer()
//
//                    Image(systemName: "chevron.left")
//                        .font(.system(size: 18))
//                        .foregroundColor(.clear)
//                }
//                .padding(.horizontal, 16)
//                .padding(.vertical, 12)
//                .background(Color.white)
//                .shadow(color: Color.black.opacity(0.05), radius: 2, y: 1)
//
//                // List
//                if companies.isEmpty {
//                    Spacer()
//                    VStack(spacing: 12) {
//                        Image(systemName: "building.2")
//                            .font(.system(size: 50))
//                            .foregroundColor(.gray)
//                        Text("No Companies Available")
//                            .font(.system(size: 16, weight: .medium))
//                            .foregroundColor(.gray)
//                    }
//                    Spacer()
//                } else {
//                    List {
//                        ForEach(companies) { company in
//                            HStack(spacing: 12) {
//                                Image(systemName: "building.2.circle.fill")
//                                    .font(.system(size: 24))
//                                    .foregroundColor(.blue)
//
//                                VStack(alignment: .leading, spacing: 4) {
//                                    Text(company.name)
//                                        .font(.system(size: 16, weight: .semibold))
//                                        .foregroundColor(.black)
//
//                                    Text("ID: \(company.id)")
//                                        .font(.system(size: 13))
//                                        .foregroundColor(.gray)
//                                }
//                            }
//                            .padding(.vertical, 4)
//                        }
//                    }
//                    .listStyle(PlainListStyle())
//                }
//            }
//            .background(Color(white: 0.97).ignoresSafeArea())
//        }
//    }
//}
//
//
import SwiftUI

// MARK: - Models for Company View
struct Company: Identifiable, Codable {
    let id: Int
    let name: String
    
    enum CodingKeys: String, CodingKey {
        case id = "c_id"
        case name = "c_name"
    }
}

struct JoinedStudent: Identifiable, Codable {
    let id = UUID()
    let appId: Int
    let jobId: Int
    let regNo: String
    let joiningStatus: String
    let joiningDate: String?
    let expectedEndDate: String?
    let companyRemarks: String?
    let studentFeedback: String?
    let jobTitle: String
    let jobType: String?
    let jobLocation: String?
    let workMode: String?
    let fullName: String
    let email: String?
    let profilePic: String?
    
    enum CodingKeys: String, CodingKey {
        case appId = "app_id"
        case jobId = "job_id"
        case regNo = "Reg_No"
        case joiningStatus = "joining_status"
        case joiningDate = "joining_date"
        case expectedEndDate = "expected_end_date"
        case companyRemarks = "company_remarks"
        case studentFeedback = "student_feedback"
        case jobTitle = "jobintern_title"
        case jobType = "job_type"
        case jobLocation = "job_location"
        case workMode = "work_mode"
        case fullName = "FullName"
        case email = "s_email"
        case profilePic = "s_profilepic"
    }
}

struct JoinedStudentsAPIResponse: Codable {
    let success: Bool
    let message: String
    let data: [JoinedStudent]
}

// MARK: - Main Company View
struct ADCompanyView: View {
    let apiBase: String
    
    @State private var companies: [Company] = []
    @State private var isLoading = false
    @State private var showingCompaniesSheet = false
    @State private var error: String?
    
    // Joined students state
    @State private var showingJoinedStudents = false
    @State private var selectedCompany: Company?
    @State private var joinedStudents: [JoinedStudent] = []
    @State private var isLoadingJoinedStudents = false
    @State private var joinedStudentsError: String?
    
    var body: some View {
        VStack(spacing: 0) {
            // Action buttons
            HStack(spacing: 16) {
                Button(action: fetchCompanies) {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 16))
                        Text("Refresh")
                            .font(.system(size: 15, weight: .medium))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.blue)
                    .cornerRadius(8)
                }
                
                Button(action: {
                    showingCompaniesSheet = true
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "list.bullet")
                            .font(.system(size: 16))
                        Text("View All")
                            .font(.system(size: 15, weight: .medium))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.green)
                    .cornerRadius(8)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 24)
            .padding(.bottom, 16)
            
            if isLoading {
                Spacer()
                ProgressView("Loading Companies...")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                Spacer()
            } else if let error = error {
                Spacer()
                errorView(error)
                Spacer()
            } else if companies.isEmpty {
                Spacer()
                emptyView
                Spacer()
            } else {
                companiesList
            }
        }
        .sheet(isPresented: $showingCompaniesSheet) {
            CompaniesListView(companies: companies)
        }
        .sheet(isPresented: $showingJoinedStudents) {
            if let company = selectedCompany {
                JoinedStudentsView(
                    company: company,
                    students: joinedStudents,
                    isLoading: isLoadingJoinedStudents,
                    error: joinedStudentsError
                )
            }
        }
        .onAppear {
            if companies.isEmpty {
                fetchCompanies()
            }
        }
    }
    
    private var companiesList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(companies) { company in
                    CompanyCard(company: company, onViewStudents: {
                        fetchJoinedStudents(for: company)
                    })
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
        }
    }
    
    private func errorView(_ error: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 50))
                .foregroundColor(.orange)
            
            Text("Error Loading Companies")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.gray)
            
            Text(error)
                .font(.system(size: 14))
                .foregroundColor(.gray.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Button("Try Again") {
                fetchCompanies()
            }
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(Color.blue)
            .cornerRadius(8)
            .padding(.top, 8)
        }
    }
    
    private var emptyView: some View {
        VStack(spacing: 12) {
            Image(systemName: "building.2")
                .font(.system(size: 50))
                .foregroundColor(.gray)
            
            Text("No Companies Found")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.gray)
            
            Text("Tap 'Refresh' to load companies")
                .font(.system(size: 14))
                .foregroundColor(.gray.opacity(0.7))
        }
    }
    
    private func fetchCompanies() {
        isLoading = true
        error = nil
        
        guard let url = URL(string: "\(apiBase)/api/AD/companies/all") else {
            isLoading = false
            error = "Invalid URL"
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
                
                if let error = error {
                    self.error = "Network error: \(error.localizedDescription)"
                    print("Error fetching companies: \(error.localizedDescription)")
                    return
                }
                
                guard let data = data else {
                    self.error = "No data received from server"
                    print("No data received")
                    return
                }
                
                do {
                    let decoded = try JSONDecoder().decode([Company].self, from: data)
                    self.companies = decoded
                    print("Successfully loaded \(decoded.count) companies")
                } catch {
                    self.error = "Error parsing response: \(error.localizedDescription)"
                    print("Error decoding JSON: \(error)")
                    
                    if let responseString = String(data: data, encoding: .utf8) {
                        print("Raw response: \(responseString)")
                    }
                }
            }
        }.resume()
    }
    
    private func fetchJoinedStudents(for company: Company) {
        selectedCompany = company
        isLoadingJoinedStudents = true
        joinedStudentsError = nil
        joinedStudents = []
        
        guard let url = URL(string: "\(apiBase)/api/AD/company/joinedstudents/\(company.id)") else {
            isLoadingJoinedStudents = false
            joinedStudentsError = "Invalid URL"
            showingJoinedStudents = true
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                isLoadingJoinedStudents = false
                
                if let error = error {
                    joinedStudentsError = "Network error: \(error.localizedDescription)"
                    print("Error fetching joined students: \(error.localizedDescription)")
                    showingJoinedStudents = true
                    return
                }
                
                guard let data = data else {
                    joinedStudentsError = "No data received from server"
                    print("No data received")
                    showingJoinedStudents = true
                    return
                }
                
                do {
                    let apiResponse = try JSONDecoder().decode(JoinedStudentsAPIResponse.self, from: data)
                    
                    if apiResponse.success {
                        self.joinedStudents = apiResponse.data
                        print("Successfully loaded \(apiResponse.data.count) joined students for \(company.name)")
                    } else {
                        joinedStudentsError = apiResponse.message
                    }
                    
                } catch {
                    joinedStudentsError = "Error parsing response: \(error.localizedDescription)"
                    print("Error decoding JSON: \(error)")
                    
                    if let responseString = String(data: data, encoding: .utf8) {
                        print("Raw response: \(responseString)")
                    }
                }
                
                showingJoinedStudents = true
            }
        }.resume()
    }
}

// MARK: - Company Card View
struct CompanyCard: View {
    let company: Company
    let onViewStudents: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Company Info
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.1))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: "building.2")
                        .font(.system(size: 22))
                        .foregroundColor(.blue)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(company.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                    
                    Text("ID: \(company.id)")
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            .padding(16)
            
            Divider()
                .padding(.horizontal, 16)
            
            // View Students Button
            Button(action: onViewStudents) {
                HStack {
                    Image(systemName: "person.3.fill")
                        .font(.system(size: 14))
                    
                    Text("View Students")
                        .font(.system(size: 14, weight: .medium))
                    
                    Spacer()
                }
                .foregroundColor(.green)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 3, y: 1)
    }
}

// MARK: - Joined Students View (Sheet)
struct JoinedStudentsView: View {
    let company: Company
    let students: [JoinedStudent]
    let isLoading: Bool
    let error: String?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.black)
                    }
                    
                    Spacer()
                    
                    Text("Students at \(company.name)")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.black)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18))
                        .foregroundColor(.clear)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 2, y: 1)
                
                if isLoading {
                    Spacer()
                    ProgressView("Loading Students...")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    Spacer()
                } else if let error = error {
                    Spacer()
                    errorView(error)
                    Spacer()
                } else if students.isEmpty {
                    Spacer()
                    emptyView
                    Spacer()
                } else {
                    summaryView
                    studentsListView
                }
            }
            .background(Color(white: 0.97).ignoresSafeArea())
        }
    }
    
    var summaryView: some View {
        HStack {
            VStack {
                Text("\(students.count)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.green)
                Text("Students")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity)
            
            Divider()
                .frame(height: 30)
            
            VStack {
                let currentCount = students.filter { student in
                    if let endDateStr = student.expectedEndDate,
                       let endDate = ISO8601DateFormatter().date(from: endDateStr) {
                        return endDate > Date()
                    }
                    return true
                }.count
                Text("\(currentCount)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.blue)
                Text("Active")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(12)
        .background(Color.blue.opacity(0.05))
        .cornerRadius(8)
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }
    
    var studentsListView: some View {
        List {
            ForEach(students) { student in
                studentRow(student)
            }
        }
        .listStyle(PlainListStyle())
    }
    
    func studentRow(_ student: JoinedStudent) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Student Info
            HStack(spacing: 12) {
                if let profilePic = student.profilePic, !profilePic.isEmpty,
                   let url = URL(string: "http://10.211.55.6/ILOMSAppWebApi\(profilePic)") {
                    AsyncImage(url: url) { image in
                        image.resizable()
                            .scaledToFill()
                    } placeholder: {
                        Image(systemName: "person.circle.fill")
                            .foregroundColor(.blue)
                    }
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
                } else {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.blue)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(student.fullName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                    
                    Text(student.regNo)
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                    
                    Text(student.email ?? "No email")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                        .lineLimit(1)
                }
            }
            
            // Job Info
            VStack(alignment: .leading, spacing: 6) {
                Text(student.jobTitle)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.blue)
                
                jobDetails(student)
                
                // Dates
                HStack(spacing: 16) {
                    if let joinDate = student.joiningDate {
                        Label(joinDate, systemImage: "calendar.badge.plus")
                            .font(.system(size: 12))
                            .foregroundColor(.green)
                    }
                    
                    if let endDate = student.expectedEndDate {
                        Label(endDate, systemImage: "calendar.badge.minus")
                            .font(.system(size: 12))
                            .foregroundColor(.orange)
                    }
                }
            }
            
            Divider()
        }
        .padding(.vertical, 8)
    }
    
    func jobDetails(_ student: JoinedStudent) -> some View {
        HStack(spacing: 12) {
            if let location = student.jobLocation {
                Label(location, systemImage: "location.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            
            if let type = student.jobType {
                Label(type, systemImage: "briefcase.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            
            if let mode = student.workMode {
                Label(mode, systemImage: "laptopcomputer")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
        }
    }
    
    func errorView(_ error: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 50))
                .foregroundColor(.orange)
            
            Text("Error Loading Students")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.gray)
            
            Text(error)
                .font(.system(size: 14))
                .foregroundColor(.gray.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
    }
    
    var emptyView: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.3.slash.fill")
                .font(.system(size: 50))
                .foregroundColor(.gray)
            
            Text("No Students Joined")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.gray)
            
            Text("No students have joined this company yet")
                .font(.system(size: 14))
                .foregroundColor(.gray.opacity(0.7))
        }
    }
}

// MARK: - Companies List View (Sheet)
struct CompaniesListView: View {
    let companies: [Company]
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.black)
                    }
                    
                    Spacer()
                    
                    Text("All Companies")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18))
                        .foregroundColor(.clear)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 2, y: 1)
                
                // List
                if companies.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "building.2")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("No Companies Available")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.gray)
                    }
                    Spacer()
                } else {
                    List {
                        ForEach(companies) { company in
                            HStack(spacing: 12) {
                                Image(systemName: "building.2.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.blue)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(company.name)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(.black)
                                    
                                    Text("ID: \(company.id)")
                                        .font(.system(size: 13))
                                        .foregroundColor(.gray)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .background(Color(white: 0.97).ignoresSafeArea())
        }
    }
}

struct ADCompanyView_Previews: PreviewProvider {
    static var previews: some View {
        ADCompanyView(apiBase: "http://10.211.55.6/ILOMSAppWebApi")
    }
}
