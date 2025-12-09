//import SwiftUI
//
//// MARK: - API Models for Internees
//
//struct HiredStudentsResponse: Codable {
//    let success: Bool
//    let message: String
//    let data: [JobInternshipGroup]?
//}
//
//struct JobInternshipGroup: Codable, Identifiable {
//    var id: Int { JobID }
//
//    let JobID: Int
//    let JobTitle: String
//    let JobType: String?
//    var Students: [HiredStudent]
//}
//
//struct HiredStudent: Codable, Identifiable {
//    var id: Int { app_id }
//
//    let app_id: Int
//    let status: String
//    let joining_date: String?
//    var joining_status: String?
//    let expected_end_date: String?
//    let company_remarks: String?
//    let student_feedback: String?
//    let jobintern_id: Int
//    let jobintern_title: String
//    let job_type: String?
//    let job_location: String?
//    let work_mode: String?
//    let employment_type: String?
//    let deadline: String?
//    let Reg_No: String
//    let FullName: String
//    let s_email: String
//    let s_profilepic: String?
//
//    // Computed properties for easier access
//    var formattedJoiningDate: String {
//        guard let dateString = joining_date else { return "Not set" }
//        let inputFormatter = DateFormatter()
//        inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
//        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
//
//        if let date = inputFormatter.date(from: dateString) {
//            let outputFormatter = DateFormatter()
//            outputFormatter.dateFormat = "MMM d, yyyy"
//            return outputFormatter.string(from: date)
//        } else {
//            // Try alternative format
//            let altFormatter = DateFormatter()
//            altFormatter.dateFormat = "yyyy-MM-dd"
//            if let date = altFormatter.date(from: dateString) {
//                let outputFormatter = DateFormatter()
//                outputFormatter.dateFormat = "MMM d, yyyy"
//                return outputFormatter.string(from: date)
//            }
//        }
//        return dateString
//    }
//
//    var statusColor: Color {
//        switch status.lowercased() {
//        case "selected":
//            return .blue
//        case "hired":
//            return .green
//        case "joined":
//            return .green
//        case "rejected":
//            return .red
//        default:
//            return .gray
//        }
//    }
//
//    var joiningStatusColor: Color {
//        guard let status = joining_status else { return .gray }
//        switch status.lowercased() {
//        case "joined":
//            return .green
//        case "pending":
//            return .orange
//        case "not_joined":
//            return .red
//        default:
//            return .gray
//        }
//    }
//}
//
//struct MarkAsJoinedRequest: Codable {
//    let AppId: Int
//}
//
//struct JoinUpdateResponse: Codable {
//    let success: Bool
//    let message: String
//}
//
//// MARK: - Main View
//
//struct CompanyInternees: View {
//    let companyId: Int
//    let userId: Int
//
//    @State private var isLoading = false
//    @State private var errorMessage: String?
//    @State private var jobGroups: [JobInternshipGroup] = []
//    @State private var searchText = ""
//    @State private var selectedStatusFilter = "All"
//    @State private var selectedJobFilter = "All Jobs"
//    @State private var showingFilterSheet = false
//
//    @State private var showingMarkAsJoinedAlert = false
//    @State private var studentToMarkAsJoined: HiredStudent?
//    @State private var markAsJoinedLoading = false
//
//    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
//
//    // Status filter options
//    private let statusFilters = ["All", "Selected", "Joined", "Pending", "Not Joined"]
//
//    var body: some View {
//        VStack(spacing: 0) {
//            // Header
//            headerView
//
//            // Filter Bar
//            filterBarView
//
//            // Main Content
//            if isLoading {
//                Spacer()
//                ProgressView("Loading internees...")
//                Spacer()
//            } else if let errorMessage = errorMessage {
//                Spacer()
//                VStack(spacing: 12) {
//                    Image(systemName: "exclamationmark.triangle")
//                        .font(.system(size: 40))
//                        .foregroundColor(.orange)
//
//                    Text(errorMessage)
//                        .font(.system(size: 14))
//                        .foregroundColor(.gray)
//                        .multilineTextAlignment(.center)
//                        .padding(.horizontal)
//
//                    Button("Retry") {
//                        Task {
//                            await fetchHiredStudents()
//                        }
//                    }
//                    .buttonStyle(.bordered)
//                    .tint(.blue)
//                }
//                Spacer()
//            } else if jobGroups.isEmpty {
//                Spacer()
//                VStack(spacing: 12) {
//                    Image(systemName: "person.3")
//                        .font(.system(size: 40))
//                        .foregroundColor(.gray)
//
//                    Text("No internees found")
//                        .font(.system(size: 16, weight: .medium))
//                        .foregroundColor(.gray)
//
//                    Text("Students you hire will appear here")
//                        .font(.system(size: 14))
//                        .foregroundColor(.gray.opacity(0.8))
//                }
//                Spacer()
//            } else {
//                // Content List
//                contentListView
//            }
//        }
//        .background(Color(.systemGroupedBackground).ignoresSafeArea())
//        .task {
//            await fetchHiredStudents()
//        }
//        .alert(isPresented: $showingMarkAsJoinedAlert) {
//            Alert(
//                title: Text("Mark as Joined"),
//                message: Text("Mark \(studentToMarkAsJoined?.FullName ?? "this student") as 'Joined'?\nThis will update their joining status and set joining date to today."),
//                primaryButton: .default(Text("Mark as Joined")) {
//                    if let student = studentToMarkAsJoined {
//                        Task {
//                            await markStudentAsJoined(appId: student.app_id)
//                        }
//                    }
//                },
//                secondaryButton: .cancel()
//            )
//        }
//        .sheet(isPresented: $showingFilterSheet) {
//            filterSheetView
//        }
//    }
//
//    // MARK: - Header View
//
//    private var headerView: some View {
//        HStack {
//            VStack(alignment: .leading, spacing: 4) {
//                Text("Internees")
//                    .font(.system(size: 24, weight: .bold))
//                    .foregroundColor(.primary)
//
//                Text("Manage hired students")
//                    .font(.system(size: 14))
//                    .foregroundColor(.gray)
//            }
//
//            Spacer()
//
//            Button(action: {
//                Task {
//                    await fetchHiredStudents()
//                }
//            }) {
//                Image(systemName: "arrow.clockwise")
//                    .font(.system(size: 18))
//                    .foregroundColor(.blue)
//            }
//            .disabled(isLoading)
//        }
//        .padding(.horizontal, 16)
//        .padding(.vertical, 12)
//        .background(Color.white)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    // MARK: - Filter Bar
//
//    private var filterBarView: some View {
//        HStack(spacing: 12) {
//            // Search Bar
//            HStack {
//                Image(systemName: "magnifyingglass")
//                    .foregroundColor(.gray)
//                    .font(.system(size: 14))
//
//                TextField("Search by name or reg no...", text: $searchText)
//                    .font(.system(size: 14))
//                    .textFieldStyle(PlainTextFieldStyle())
//
//                if !searchText.isEmpty {
//                    Button(action: { searchText = "" }) {
//                        Image(systemName: "xmark.circle.fill")
//                            .foregroundColor(.gray)
//                            .font(.system(size: 14))
//                    }
//                }
//            }
//            .padding(.horizontal, 12)
//            .frame(height: 36)
//            .background(Color.white)
//            .cornerRadius(8)
//
//            // Filter Button
//            Button(action: { showingFilterSheet = true }) {
//                Image(systemName: "line.3.horizontal.decrease.circle")
//                    .font(.system(size: 18))
//                    .foregroundColor(.blue)
//            }
//        }
//        .padding(.horizontal, 16)
//        .padding(.vertical, 12)
//        .background(Color.white)
//    }
//
//    // MARK: - Content List View
//
//    private var contentListView: some View {
//        ScrollView {
//            LazyVStack(spacing: 16) {
//                ForEach(filteredJobGroups) { group in
//                    jobGroupCard(group)
//                }
//            }
//            .padding(.horizontal, 16)
//            .padding(.vertical, 16)
//        }
//    }
//
//    // MARK: - Job Group Card
//
//    private func jobGroupCard(_ group: JobInternshipGroup) -> some View {
//        VStack(alignment: .leading, spacing: 12) {
//            // Job Header
//            HStack {
//                VStack(alignment: .leading, spacing: 4) {
//                    Text(group.JobTitle)
//                        .font(.system(size: 16, weight: .semibold))
//                        .foregroundColor(.primary)
//
//                    if let jobType = group.JobType {
//                        Text(jobType)
//                            .font(.system(size: 13))
//                            .foregroundColor(.gray)
//                    }
//                }
//
//                Spacer()
//
//                Text("\(group.Students.count) student\(group.Students.count == 1 ? "" : "s")")
//                    .font(.system(size: 13, weight: .medium))
//                    .padding(.horizontal, 10)
//                    .padding(.vertical, 4)
//                    .background(Color.blue.opacity(0.1))
//                    .foregroundColor(.blue)
//                    .cornerRadius(12)
//            }
//            .padding(.bottom, 4)
//
//            // Students List
//            ForEach(filteredStudents(from: group.Students)) { student in
//                studentCard(student)
//                    .padding(.vertical, 4)
//            }
//        }
//        .padding(16)
//        .background(Color.white)
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    // MARK: - Student Card
//
//    private func studentCard(_ student: HiredStudent) -> some View {
//        VStack(alignment: .leading, spacing: 8) {
//            HStack(alignment: .top, spacing: 12) {
//                // Profile Image
//                profileImageView(student: student)
//                    .frame(width: 50, height: 50)
//
//                // Student Info
//                VStack(alignment: .leading, spacing: 4) {
//                    Text(student.FullName)
//                        .font(.system(size: 15, weight: .semibold))
//                        .foregroundColor(.primary)
//
//                    Text(student.Reg_No)
//                        .font(.system(size: 13))
//                        .foregroundColor(.gray)
//
//                    Text(student.s_email)
//                        .font(.system(size: 12))
//                        .foregroundColor(.gray)
//                }
//
//                Spacer()
//
//                // Status Badge
//                VStack(alignment: .trailing, spacing: 4) {
//                    statusBadge(text: student.status, color: student.statusColor)
//
//                    if let joiningStatus = student.joining_status {
//                        statusBadge(text: joiningStatus, color: student.joiningStatusColor)
//                    }
//                }
//            }
//
//            Divider()
//
//            // Job Details
//            HStack {
//                VStack(alignment: .leading, spacing: 4) {
//                    HStack {
//                        Image(systemName: "briefcase")
//                            .font(.system(size: 12))
//                            .foregroundColor(.gray)
//                        Text(student.jobintern_title)
//                            .font(.system(size: 13))
//                            .foregroundColor(.gray)
//                    }
//
//                    // Replace the problematic line (line 385) with:
//                    if let joiningDateString = student.joining_date,
//                       !joiningDateString.isEmpty {
//                        // Option 1: Store it if you need it later
//                        // let joiningDate = student.joining_date // This is now used
//
//                        // Option 2: Just use the string directly
//                        HStack {
//                            Image(systemName: "calendar")
//                                .font(.system(size: 12))
//                                .foregroundColor(.gray)
//                            Text("Joined: \(student.formattedJoiningDate)")
//                                .font(.system(size: 12))
//                                .foregroundColor(.gray)
//                        }
//                    }
//                }
//
//                Spacer()
//
//                // Action Buttons
//                if student.joining_status?.lowercased() == "pending" {
//                    Button(action: {
//                        studentToMarkAsJoined = student
//                        showingMarkAsJoinedAlert = true
//                    }) {
//                        Text("Mark Joined")
//                            .font(.system(size: 12, weight: .medium))
//                            .foregroundColor(.white)
//                            .padding(.horizontal, 12)
//                            .padding(.vertical, 6)
//                            .background(Color.green)
//                            .cornerRadius(6)
//                    }
//                    .disabled(markAsJoinedLoading)
//                }
//            }
//
//            // Company Remarks
//            if let remarks = student.company_remarks, !remarks.isEmpty {
//                Divider()
//
//                VStack(alignment: .leading, spacing: 4) {
//                    Text("Company Remarks:")
//                        .font(.system(size: 12, weight: .medium))
//                        .foregroundColor(.gray)
//
//                    Text(remarks)
//                        .font(.system(size: 12))
//                        .foregroundColor(.primary)
//                        .multilineTextAlignment(.leading)
//                }
//            }
//        }
//        .padding(12)
//        .background(Color(.systemGray6))
//        .cornerRadius(8)
//    }
//
//    private func profileImageView(student: HiredStudent) -> some View {
//        Group {
//            if let profilePicPath = student.s_profilepic,
//               !profilePicPath.isEmpty,
//               let url = URL(string: apiBase + profilePicPath) {
//                AsyncImage(url: url) { phase in
//                    switch phase {
//                    case .empty:
//                        ProgressView()
//                            .frame(width: 50, height: 50)
//                    case .success(let image):
//                        image
//                            .resizable()
//                            .scaledToFill()
//                            .frame(width: 50, height: 50)
//                            .clipShape(Circle())
//                    case .failure:
//                        placeholderProfileImage(student: student)
//                    @unknown default:
//                        placeholderProfileImage(student: student)
//                    }
//                }
//            } else {
//                placeholderProfileImage(student: student)
//            }
//        }
//    }
//
//    private func placeholderProfileImage(student: HiredStudent) -> some View {
//        Circle()
//            .fill(Color.blue.opacity(0.2))
//            .overlay(
//                Text(getInitials(from: student.FullName))
//                    .font(.system(size: 14, weight: .bold))
//                    .foregroundColor(.blue)
//            )
//            .frame(width: 50, height: 50)
//    }
//
//    private func statusBadge(text: String, color: Color) -> some View {
//        Text(text.capitalized)
//            .font(.system(size: 11, weight: .medium))
//            .padding(.horizontal, 8)
//            .padding(.vertical, 2)
//            .background(color.opacity(0.1))
//            .foregroundColor(color)
//            .cornerRadius(4)
//    }
//
//    // MARK: - Filter Sheet
//
//    private var filterSheetView: some View {
//        NavigationView {
//            List {
//                Section("Status Filter") {
//                    ForEach(statusFilters, id: \.self) { filter in
//                        HStack {
//                            Text(filter)
//                            Spacer()
//                            if selectedStatusFilter == filter {
//                                Image(systemName: "checkmark")
//                                    .foregroundColor(.blue)
//                            }
//                        }
//                        .contentShape(Rectangle())
//                        .onTapGesture {
//                            selectedStatusFilter = filter
//                        }
//                    }
//                }
//
//                Section("Job Filter") {
//                    HStack {
//                        Text("All Jobs")
//                        Spacer()
//                        if selectedJobFilter == "All Jobs" {
//                            Image(systemName: "checkmark")
//                                    .foregroundColor(.blue)
//                        }
//                    }
//                    .contentShape(Rectangle())
//                    .onTapGesture {
//                        selectedJobFilter = "All Jobs"
//                    }
//
//                    ForEach(jobGroups, id: \.JobID) { group in
//                        HStack {
//                            Text(group.JobTitle)
//                                .lineLimit(1)
//                            Spacer()
//                            if selectedJobFilter == group.JobTitle {
//                                Image(systemName: "checkmark")
//                                    .foregroundColor(.blue)
//                            }
//                        }
//                        .contentShape(Rectangle())
//                        .onTapGesture {
//                            selectedJobFilter = group.JobTitle
//                        }
//                    }
//                }
//            }
//            .navigationTitle("Filters")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarLeading) {
//                    Button("Reset") {
//                        selectedStatusFilter = "All"
//                        selectedJobFilter = "All Jobs"
//                    }
//                }
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    Button("Done") {
//                        showingFilterSheet = false
//                    }
//                }
//            }
//        }
//    }
//
//    // MARK: - Filtered Data
//
//    private var filteredJobGroups: [JobInternshipGroup] {
//        var filtered = jobGroups
//
//        // Apply job filter
//        if selectedJobFilter != "All Jobs" {
//            filtered = filtered.filter { $0.JobTitle == selectedJobFilter }
//        }
//
//        // Apply status filter to students within groups
//        if selectedStatusFilter != "All" {
//            filtered = filtered.compactMap { group in
//                var modifiedGroup = group
//                modifiedGroup.Students = group.Students.filter { student in
//                    if selectedStatusFilter == "Selected" {
//                        return student.status.lowercased() == "selected"
//                    } else if selectedStatusFilter == "Joined" {
//                        return student.joining_status?.lowercased() == "joined"
//                    } else if selectedStatusFilter == "Pending" {
//                        return student.joining_status?.lowercased() == "pending"
//                    } else if selectedStatusFilter == "Not Joined" {
//                        return student.joining_status?.lowercased() == "not_joined"
//                    }
//                    return true
//                }
//                return modifiedGroup.Students.isEmpty ? nil : modifiedGroup
//            }
//        }
//
//        // Apply search filter
//        if !searchText.isEmpty {
//            let query = searchText.lowercased()
//            filtered = filtered.compactMap { group in
//                var modifiedGroup = group
//                modifiedGroup.Students = group.Students.filter { student in
//                    student.FullName.lowercased().contains(query) ||
//                    student.Reg_No.lowercased().contains(query) ||
//                    student.s_email.lowercased().contains(query)
//                }
//                return modifiedGroup.Students.isEmpty ? nil : modifiedGroup
//            }
//        }
//
//        return filtered
//    }
//
//    private func filteredStudents(from students: [HiredStudent]) -> [HiredStudent] {
//        guard !searchText.isEmpty else { return students }
//
//        let query = searchText.lowercased()
//        return students.filter {
//            $0.FullName.lowercased().contains(query) ||
//            $0.Reg_No.lowercased().contains(query) ||
//            $0.s_email.lowercased().contains(query)
//        }
//    }
//
//    // MARK: - Helper Methods
//
//    private func getInitials(from name: String) -> String {
//        let components = name.split(separator: " ").prefix(2)
//        let initials = components.compactMap { $0.first }.map { String($0) }
//        return initials.joined().uppercased()
//    }
//
//    // MARK: - API Calls
//
//    @MainActor
//    private func fetchHiredStudents() async {
//        isLoading = true
//        errorMessage = nil
//
//        defer { isLoading = false }
//
//        guard let url = URL(string: "\(apiBase)/api/company/hiredstudents/\(companyId)") else {
//            errorMessage = "Invalid URL"
//            return
//        }
//
//        do {
//            let (data, response) = try await URLSession.shared.data(from: url)
//
//            if let httpResponse = response as? HTTPURLResponse {
//                print("Response status: \(httpResponse.statusCode)")
//
//                if let responseString = String(data: data, encoding: .utf8) {
//                    print("Response: \(responseString)")
//                }
//
//                if !(200...299).contains(httpResponse.statusCode) {
//                    errorMessage = "Server error: \(httpResponse.statusCode)"
//                    return
//                }
//            }
//
//            // Try to decode response
//            let decoder = JSONDecoder()
//
//            // First try to decode as the expected structure
//            do {
//                let response = try decoder.decode(HiredStudentsResponse.self, from: data)
//
//                if response.success {
//                    jobGroups = response.data ?? []
//                    if jobGroups.isEmpty {
//                        errorMessage = "No hired students found"
//                    }
//                } else {
//                    errorMessage = response.message
//                }
//            } catch let decodeError {
//                // If decoding fails, try to read as plain text or different structure
//                print("Decode error: \(decodeError)")
//
//                // Try to see if it's a simple message
//                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
//                   let message = json["message"] as? String {
//                    errorMessage = message
//                } else {
//                    errorMessage = "Failed to parse server response"
//                }
//            }
//
//        } catch {
//            print("Network error: \(error)")
//            errorMessage = "Network error: \(error.localizedDescription)"
//        }
//    }
//
//    @MainActor
//    private func markStudentAsJoined(appId: Int) async {
//        markAsJoinedLoading = true
//
//        defer { markAsJoinedLoading = false }
//
//        guard let url = URL(string: "\(apiBase)/api/company/markjoined") else {
//            errorMessage = "Invalid URL"
//            return
//        }
//
//        var request = URLRequest(url: url)
//        request.httpMethod = "POST"
//        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
//
//        let requestBody = MarkAsJoinedRequest(AppId: appId)
//
//        do {
//            request.httpBody = try JSONEncoder().encode(requestBody)
//
//            let (data, response) = try await URLSession.shared.data(for: request)
//
//            if let httpResponse = response as? HTTPURLResponse {
//                print("Mark joined response: \(httpResponse.statusCode)")
//            }
//
//            let decoder = JSONDecoder()
//            let responseData = try decoder.decode(JoinUpdateResponse.self, from: data)
//
//            if responseData.success {
//                // Update the local state instead of refreshing
//                updateStudentJoiningStatus(appId: appId)
//            } else {
//                errorMessage = responseData.message
//            }
//
//        } catch {
//            print("Mark joined error: \(error)")
//            errorMessage = "Failed to update status: \(error.localizedDescription)"
//        }
//    }
//
//    private func updateStudentJoiningStatus(appId: Int) {
//        // Find and update the student locally
//        for groupIndex in 0..<jobGroups.count {
//            for studentIndex in 0..<jobGroups[groupIndex].Students.count {
//                if jobGroups[groupIndex].Students[studentIndex].app_id == appId {
//                    // Since HiredStudent is a struct with let properties,
//                    // we need to replace the entire student object
//                    var updatedStudent = jobGroups[groupIndex].Students[studentIndex]
//                    updatedStudent.joining_status = "joined"
//                    jobGroups[groupIndex].Students[studentIndex] = updatedStudent
//                    return
//                }
//            }
//        }
//    }
//}
//
//// MARK: - Preview
//
//struct CompanyInternees_Previews: PreviewProvider {
//    static var previews: some View {
//        CompanyInternees(companyId: 1, userId: 1)
//    }
//}








import SwiftUI

// MARK: - API Models for Internees

struct HiredStudentsResponse: Codable {
    let success: Bool
    let message: String
    let data: [JobInternshipGroup]?
}

struct JobInternshipGroup: Codable, Identifiable {
    var id: Int { JobID }
    
    let JobID: Int
    let JobTitle: String
    let JobType: String?
    var Students: [HiredStudent]
}

struct HiredStudent: Codable, Identifiable {
    var id: Int { app_id }
    
    let app_id: Int
    let status: String
    let joining_date: String?
    var joining_status: String?
    let expected_end_date: String?
    let company_remarks: String?
    let student_feedback: String?
    let jobintern_id: Int
    let jobintern_title: String
    let job_type: String?
    let job_location: String?
    let work_mode: String?
    let employment_type: String?
    let deadline: String?
    let Reg_No: String
    let FullName: String
    let s_email: String
    let s_profilepic: String?
    
    // Computed property for formatted joining date display
    var formattedJoiningDate: String? {
        guard let dateString = joining_date, !dateString.isEmpty else { return nil }
        
        // Try ISO format first
        let isoFormatter = ISO8601DateFormatter()
        if let date = isoFormatter.date(from: dateString) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "MMM d, yyyy"
            return outputFormatter.string(from: date)
        }
        
        // Try other common formats
        let dateFormats = [
            "yyyy-MM-dd'T'HH:mm:ss",
            "yyyy-MM-dd'T'HH:mm:ss.SSS",
            "yyyy-MM-dd'T'HH:mm:ssZ",
            "yyyy-MM-dd HH:mm:ss",
            "yyyy-MM-dd"
        ]
        
        for format in dateFormats {
            let formatter = DateFormatter()
            formatter.dateFormat = format
            if let date = formatter.date(from: dateString) {
                let outputFormatter = DateFormatter()
                outputFormatter.dateFormat = "MMM d, yyyy"
                return outputFormatter.string(from: date)
            }
        }
        
        return dateString
    }
    
    var statusColor: Color {
        switch status.lowercased() {
        case "selected":
            return .blue
        case "hired":
            return .green
        case "joined":
            return .green
        case "rejected":
            return .red
        default:
            return .gray
        }
    }
    
    var joiningStatusColor: Color {
        guard let status = joining_status else { return .gray }
        switch status.lowercased() {
        case "joined":
            return .green
        case "pending":
            return .orange
        case "not_joined":
            return .red
        default:
            return .gray
        }
    }
}

struct MarkAsJoinedRequest: Codable {
    let AppId: Int
}

struct JoinUpdateResponse: Codable {
    let success: Bool
    let message: String
}

// MARK: - Main View

struct CompanyInternees: View {
    let companyId: Int
    let userId: Int
    
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var jobGroups: [JobInternshipGroup] = []
    @State private var searchText = ""
    @State private var selectedStatusFilter = "All"
    @State private var selectedJobFilter = "All Jobs"
    @State private var showingFilterSheet = false
    
    @State private var showingMarkAsJoinedAlert = false
    @State private var studentToMarkAsJoined: HiredStudent?
    @State private var markAsJoinedLoading = false
    
    // Use your actual API base URL
    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi" // Replace with your actual API URL
    
    // Status filter options
    private let statusFilters = ["All", "Selected", "Joined", "Pending", "Not Joined"]
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerView
            
            // Search/Filter Bar (moved below header)
            searchFilterBarView
            
            // Main Content
            if isLoading {
                Spacer()
                ProgressView("Loading internees...")
                Spacer()
            } else if let errorMessage = errorMessage {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 40))
                        .foregroundColor(.orange)
                    
                    Text(errorMessage)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Button("Retry") {
                        Task {
                            await fetchHiredStudents()
                        }
                    }
                    .buttonStyle(.bordered)
                    .tint(.blue)
                }
                Spacer()
            } else if jobGroups.isEmpty || filteredJobGroups.isEmpty {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "person.3")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                    
                    Text("No internees found")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.gray)
                    
                    if !searchText.isEmpty || selectedStatusFilter != "All" || selectedJobFilter != "All Jobs" {
                        Text("Try changing your filters or search")
                            .font(.system(size: 14))
                            .foregroundColor(.gray.opacity(0.8))
                        
                        Button("Clear All Filters") {
                            searchText = ""
                            selectedStatusFilter = "All"
                            selectedJobFilter = "All Jobs"
                        }
                        .font(.system(size: 14))
                        .foregroundColor(.blue)
                    } else {
                        Text("Students you hire will appear here")
                            .font(.system(size: 14))
                            .foregroundColor(.gray.opacity(0.8))
                    }
                }
                Spacer()
            } else {
                // Content List
                contentListView
            }
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .task {
            await fetchHiredStudents()
        }
        .alert(isPresented: $showingMarkAsJoinedAlert) {
            Alert(
                title: Text("Mark as Joined"),
                message: Text("Mark \(studentToMarkAsJoined?.FullName ?? "this student") as 'Joined'?\nThis will update their joining status."),
                primaryButton: .default(Text("Mark as Joined")) {
                    if let student = studentToMarkAsJoined {
                        Task {
                            await markStudentAsJoined(appId: student.app_id)
                        }
                    }
                },
                secondaryButton: .cancel()
            )
        }
        .sheet(isPresented: $showingFilterSheet) {
            filterSheetView
        }
        .refreshable {
            await fetchHiredStudents()
        }
    }
    
    // MARK: - Header View
    private var headerView: some View {
        ZStack {
            Text("Internees")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.primary)
            
            HStack {
                Spacer()
                
                Button(action: {
                    Task {
                        await fetchHiredStudents()
                    }
                }) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 18))
                        .foregroundColor(.blue)
                }
                .disabled(isLoading)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    // MARK: - Search/Filter Bar
    private var searchFilterBarView: some View {
        HStack(spacing: 12) {
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                    .font(.system(size: 14))
                
                TextField("Search internees...", text: $searchText)
                    .font(.system(size: 14))
                    .textFieldStyle(PlainTextFieldStyle())
                    .submitLabel(.search)
                
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                            .font(.system(size: 14))
                    }
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 36)
            .background(Color.white)
            .cornerRadius(8)
            
            // Filter Button
            Button(action: { showingFilterSheet = true }) {
                Image(systemName: "line.3.horizontal.decrease.circle")
                    .font(.system(size: 18))
                    .foregroundColor(.blue)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white)
    }
    
    // MARK: - Content List View
    private var contentListView: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(filteredJobGroups) { group in
                    jobGroupCard(group)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
    }
    
    // MARK: - Job Group Card
    private func jobGroupCard(_ group: JobInternshipGroup) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Job Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(group.JobTitle)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    if let jobType = group.JobType {
                        Text(jobType)
                            .font(.system(size: 13))
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                Text("\(group.Students.count) student\(group.Students.count == 1 ? "" : "s")")
                    .font(.system(size: 13, weight: .medium))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.1))
                    .foregroundColor(.blue)
                    .cornerRadius(12)
            }
            .padding(.bottom, 4)
            
            // Students List
            ForEach(filteredStudents(from: group.Students)) { student in
                studentCard(student)
                    .padding(.vertical, 4)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    // MARK: - Student Card
    private func studentCard(_ student: HiredStudent) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 12) {
                // Profile Image
                profileImageView(student: student)
                    .frame(width: 50, height: 50)
                
                // Student Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(student.FullName)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text(student.Reg_No)
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                    
                    Text(student.s_email)
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                // Status Badge
                VStack(alignment: .trailing, spacing: 4) {
                    statusBadge(text: student.status, color: student.statusColor)
                    
                    if let joiningStatus = student.joining_status {
                        statusBadge(text: joiningStatus, color: student.joiningStatusColor)
                    }
                }
            }
            
            Divider()
            
            // Job Details
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Image(systemName: "briefcase")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                        Text(student.jobintern_title)
                            .font(.system(size: 13))
                            .foregroundColor(.gray)
                    }
                    
                    if let formattedDate = student.formattedJoiningDate {
                        HStack {
                            Image(systemName: "calendar")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                            Text("Joined: \(formattedDate)")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                    }
                }
                
                Spacer()
                
                // Action Buttons
                if student.joining_status?.lowercased() == "pending" {
                    Button(action: {
                        studentToMarkAsJoined = student
                        showingMarkAsJoinedAlert = true
                    }) {
                        Text("Mark Joined")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.green)
                            .cornerRadius(6)
                    }
                    .disabled(markAsJoinedLoading)
                }
            }
            
            // Company Remarks
            if let remarks = student.company_remarks, !remarks.isEmpty {
                Divider()
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Company Remarks:")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                    
                    Text(remarks)
                        .font(.system(size: 12))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                }
            }
        }
        .padding(12)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
    
    private func profileImageView(student: HiredStudent) -> some View {
        Group {
            if let profilePicPath = student.s_profilepic,
               !profilePicPath.isEmpty,
               let url = URL(string: apiBase + profilePicPath) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(width: 50, height: 50)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 50, height: 50)
                            .clipShape(Circle())
                    case .failure:
                        placeholderProfileImage(student: student)
                    @unknown default:
                        placeholderProfileImage(student: student)
                    }
                }
            } else {
                placeholderProfileImage(student: student)
            }
        }
    }
    
    private func placeholderProfileImage(student: HiredStudent) -> some View {
        Circle()
            .fill(Color.blue.opacity(0.2))
            .overlay(
                Text(getInitials(from: student.FullName))
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.blue)
            )
            .frame(width: 50, height: 50)
    }
    
    private func statusBadge(text: String, color: Color) -> some View {
        Text(text.replacingOccurrences(of: "_", with: " ").capitalized)
            .font(.system(size: 11, weight: .medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(color.opacity(0.1))
            .foregroundColor(color)
            .cornerRadius(4)
    }
    
    // MARK: - Filter Sheet
    private var filterSheetView: some View {
        NavigationView {
            List {
                Section("Status Filter") {
                    ForEach(statusFilters, id: \.self) { filter in
                        HStack {
                            Text(filter)
                            Spacer()
                            if selectedStatusFilter == filter {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedStatusFilter = filter
                        }
                    }
                }
                
                Section("Job Filter") {
                    HStack {
                        Text("All Jobs")
                        Spacer()
                        if selectedJobFilter == "All Jobs" {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedJobFilter = "All Jobs"
                    }
                    
                    ForEach(jobGroups, id: \.JobID) { group in
                        HStack {
                            Text(group.JobTitle)
                                .lineLimit(1)
                            Spacer()
                            if selectedJobFilter == group.JobTitle {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedJobFilter = group.JobTitle
                        }
                    }
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Reset") {
                        selectedStatusFilter = "All"
                        selectedJobFilter = "All Jobs"
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        showingFilterSheet = false
                    }
                }
            }
        }
    }
    
    // MARK: - Filtered Data
    private var filteredJobGroups: [JobInternshipGroup] {
        var filtered = jobGroups
        
        // Apply job filter
        if selectedJobFilter != "All Jobs" {
            filtered = filtered.filter { $0.JobTitle == selectedJobFilter }
        }
        
        // Apply status filter to students within groups
        if selectedStatusFilter != "All" {
            filtered = filtered.compactMap { group in
                var modifiedGroup = group
                modifiedGroup.Students = group.Students.filter { student in
                    if selectedStatusFilter == "Selected" {
                        return student.status.lowercased() == "selected"
                    } else if selectedStatusFilter == "Joined" {
                        return student.joining_status?.lowercased() == "joined"
                    } else if selectedStatusFilter == "Pending" {
                        return student.joining_status?.lowercased() == "pending"
                    } else if selectedStatusFilter == "Not Joined" {
                        return student.joining_status?.lowercased() == "not_joined"
                    }
                    return true
                }
                return modifiedGroup.Students.isEmpty ? nil : modifiedGroup
            }
        }
        
        // Apply search filter
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            filtered = filtered.compactMap { group in
                var modifiedGroup = group
                modifiedGroup.Students = group.Students.filter { student in
                    student.FullName.lowercased().contains(query) ||
                    student.Reg_No.lowercased().contains(query) ||
                    student.s_email.lowercased().contains(query)
                }
                return modifiedGroup.Students.isEmpty ? nil : modifiedGroup
            }
        }
        
        return filtered
    }
    
    private func filteredStudents(from students: [HiredStudent]) -> [HiredStudent] {
        guard !searchText.isEmpty else { return students }
        
        let query = searchText.lowercased()
        return students.filter {
            $0.FullName.lowercased().contains(query) ||
            $0.Reg_No.lowercased().contains(query) ||
            $0.s_email.lowercased().contains(query)
        }
    }
    
    // MARK: - Helper Methods
    private func getInitials(from name: String) -> String {
        let components = name.split(separator: " ").prefix(2)
        let initials = components.compactMap { $0.first }.map { String($0) }
        return initials.joined().uppercased()
    }
    
    // MARK: - API Calls
    @MainActor
    private func fetchHiredStudents() async {
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        // Updated URL - make sure this matches your API endpoint
        let urlString = "\(apiBase)/api/Company/HiredStudents/\(companyId)"
        print("Fetching from: \(urlString)")
        
        guard let url = URL(string: urlString) else {
            errorMessage = "Invalid URL: \(urlString)"
            return
        }
        
        do {
            var request = URLRequest(url: url)
            request.timeoutInterval = 30
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                print("Response status: \(httpResponse.statusCode)")
                
                if let responseString = String(data: data, encoding: .utf8) {
                    print("Raw Response: \(responseString)")
                }
                
                if !(200...299).contains(httpResponse.statusCode) {
                    errorMessage = "Server error: \(httpResponse.statusCode)"
                    return
                }
            }
            
            // First, try to decode as a generic JSON to see the structure
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                print("JSON Structure: \(json.keys)")
                
                // Check if we have data field
                if let dataArray = json["data"] as? [Any] {
                    print("Data array count: \(dataArray.count)")
                }
            }
            
            // Try to decode the response
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .useDefaultKeys
            
            do {
                let response = try decoder.decode(HiredStudentsResponse.self, from: data)
                
                if response.success {
                    if let data = response.data {
                        jobGroups = data
                        print("Loaded \(data.count) job groups with \(data.flatMap { $0.Students }.count) total students")
                        
                        if jobGroups.isEmpty {
                            errorMessage = "No hired students found"
                        }
                    } else {
                        errorMessage = "No data received from server"
                    }
                } else {
                    errorMessage = response.message
                }
            } catch let decodeError {
                print("Decode error details: \(decodeError)")
                
                // Try alternative decoding strategy
                let altDecoder = JSONDecoder()
                altDecoder.keyDecodingStrategy = .convertFromSnakeCase
                
                if let altResponse = try? altDecoder.decode(HiredStudentsResponse.self, from: data) {
                    if altResponse.success, let data = altResponse.data {
                        jobGroups = data
                    } else {
                        errorMessage = altResponse.message
                    }
                } else {
                    // Try to see if it's a simple message
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let message = json["message"] as? String {
                        errorMessage = message
                    } else if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                              let msg = json["Message"] as? String {
                        errorMessage = msg
                    } else {
                        errorMessage = "Failed to parse server response. Please check the API endpoint."
                    }
                }
            }
            
        } catch let urlError as URLError {
            print("URL Error: \(urlError)")
            switch urlError.code {
            case .timedOut:
                errorMessage = "Request timed out. Please check your connection."
            case .notConnectedToInternet:
                errorMessage = "No internet connection"
            case .cannotConnectToHost:
                errorMessage = "Cannot connect to server. Please check the API URL."
            default:
                errorMessage = "Network error: \(urlError.localizedDescription)"
            }
        } catch {
            print("Network error: \(error)")
            errorMessage = "Network error: \(error.localizedDescription)"
        }
    }
    
    @MainActor
    private func markStudentAsJoined(appId: Int) async {
        markAsJoinedLoading = true
        
        defer { markAsJoinedLoading = false }
        
        guard let url = URL(string: "\(apiBase)/api/company/markjoined") else {
            errorMessage = "Invalid URL"
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = MarkAsJoinedRequest(AppId: appId)
        
        do {
            request.httpBody = try JSONEncoder().encode(requestBody)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                print("Mark joined response: \(httpResponse.statusCode)")
            }
            
            let decoder = JSONDecoder()
            let responseData = try decoder.decode(JoinUpdateResponse.self, from: data)
            
            if responseData.success {
                // Update the local state - only update the joining_status
                updateStudentJoiningStatus(appId: appId)
            } else {
                errorMessage = responseData.message
            }
            
        } catch {
            print("Mark joined error: \(error)")
            errorMessage = "Failed to update status: \(error.localizedDescription)"
        }
    }
    
    private func updateStudentJoiningStatus(appId: Int) {
        // Create a new array with updated student
        var updatedGroups = jobGroups
        
        for groupIndex in 0..<updatedGroups.count {
            for studentIndex in 0..<updatedGroups[groupIndex].Students.count {
                if updatedGroups[groupIndex].Students[studentIndex].app_id == appId {
                    // Update joining_status to "joined"
                    updatedGroups[groupIndex].Students[studentIndex].joining_status = "joined"
                    jobGroups = updatedGroups
                    return
                }
            }
        }
    }
}

// MARK: - Preview
struct CompanyInternees_Previews: PreviewProvider {
    static var previews: some View {
        CompanyInternees(companyId: 1, userId: 1)
    }
}
