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
    var completion_status: String? // Added for completion tracking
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

    var formattedJoiningDate: String {
        guard let dateString = joining_date else { return "Not set" }
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")

        if let date = inputFormatter.date(from: dateString) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "MMM d, yyyy"
            return outputFormatter.string(from: date)
        } else {
            let altFormatter = DateFormatter()
            altFormatter.dateFormat = "yyyy-MM-dd"
            if let date = altFormatter.date(from: dateString) {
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
    @State private var allStudents: [HiredStudent] = [] // Flattened list of all students
    @State private var searchText = ""
    @State private var selectedStatusFilter = "All"
    @State private var selectedJobFilter = "All Jobs"
    @State private var showingFilterSheet = false

    @State private var showingMarkAsJoinedAlert = false
    @State private var studentToMarkAsJoined: HiredStudent?
    @State private var markAsJoinedLoading = false
    
    // Attendance management
    @State private var showingAttendanceView = false
    @State private var selectedJobForAttendance: JobInternshipGroup?
    @State private var showingStudentAttendanceDetail = false
    @State private var selectedStudentForAttendance: HiredStudent?
    @State private var showingAttendanceManagement = false

    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
    private let statusFilters = ["All", "Selected", "Joined", "Pending", "Not Joined"]

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                headerView
                attendanceSection
                
                if isLoading {
                    Spacer()
                    ProgressView("Loading internees...")
                    Spacer()
                } else if let errorMessage = errorMessage {
                    errorStateView(errorMessage)
                } else if allStudents.isEmpty {
                    emptyStateView
                } else {
                    studentsListView
                }
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationBarHidden(true)
        }
        .task { await fetchHiredStudents() }
        .alert(isPresented: $showingMarkAsJoinedAlert) {
            Alert(
                title: Text("Mark as Joined"),
                message: Text("Mark \(studentToMarkAsJoined?.FullName ?? "this student") as 'Joined'?\nThis will update their joining status and set joining date to today."),
                primaryButton: .default(Text("Mark as Joined")) {
                    if let student = studentToMarkAsJoined {
                        Task { await markStudentAsJoined(appId: student.app_id) }
                    }
                },
                secondaryButton: .cancel()
            )
        }
        .sheet(isPresented: $showingFilterSheet) {
            filterSheetView
        }
        .sheet(isPresented: $showingAttendanceView) {
            AttendanceManagementView(companyId: companyId)
        }
        .sheet(isPresented: $showingAttendanceManagement) {
            AttendanceManagementView(companyId: companyId)
        }
        .sheet(isPresented: $showingStudentAttendanceDetail) {
            if let student = selectedStudentForAttendance {
                StudentAttendanceDetailView(
                    appId: student.app_id,
                    studentName: student.FullName,
                    regNo: student.Reg_No
                )
            }
        }
    }

    // MARK: - Header View

    private var headerView: some View {
        HStack {
            Button {
                // Back button action - handled by navigation
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.blue)
            }
            
            Spacer()
            
            Text("Manage Interns")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
            
            Spacer()
            
            // Empty space for alignment
            Image(systemName: "chevron.left")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(.clear)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white)
    }
    
    // MARK: - Attendance Section
    
    private var attendanceSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Attendance")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.green)
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            
            Button {
                // Show first job's attendance
                if let firstJob = jobGroups.first {
                    selectedJobForAttendance = firstJob
                    showingAttendanceView = true
                }
            } label: {
                Text("Manage Attendance")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.green)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
            .disabled(jobGroups.isEmpty)
        }
        .background(Color.white)
        .padding(.bottom, 8)
    }

    // MARK: - Filter Bar

    private var filterBarView: some View {
        HStack(spacing: 12) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                    .font(.system(size: 14))

                TextField("Search by name or reg no...", text: $searchText)
                    .font(.system(size: 14))
                    .textFieldStyle(PlainTextFieldStyle())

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

    // MARK: - States

    private func errorStateView(_ message: String) -> some View {
        VStack {
            Spacer()
            VStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 40))
                    .foregroundColor(.orange)

                Text(message)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                Button("Retry") {
                    Task { await fetchHiredStudents() }
                }
                .buttonStyle(.bordered)
                .tint(.blue)
            }
            Spacer()
        }
    }

    private var emptyStateView: some View {
        VStack {
            Spacer()
            VStack(spacing: 12) {
                Image(systemName: "person.3")
                    .font(.system(size: 40))
                    .foregroundColor(.gray)

                Text("No internees found")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.gray)

                Text("Students you hire will appear here")
                    .font(.system(size: 14))
                    .foregroundColor(.gray.opacity(0.8))
            }
            Spacer()
        }
    }

    // MARK: - Students List View

    private var studentsListView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredStudents) { student in
                    internCard(student)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
    }
    
    // MARK: - Intern Card (Matching Image Design)
    
    private func internCard(_ student: HiredStudent) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(student.FullName)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.primary)
                
                Text("ARID No: \(student.Reg_No)")
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
                
                Text(student.s_email)
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text("Status:")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                        Text(student.status)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(student.statusColor)
                    }
                    
                    if let joiningStatus = student.joining_status {
                        HStack(spacing: 8) {
                            Text("Joining Status:")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                            Text(joiningStatus)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(student.joiningStatusColor)
                        }
                    }
                    
                    if let completionStatus = student.completion_status {
                        HStack(spacing: 8) {
                            Text("Completion Status:")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                            Text(completionStatus)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(completionStatusColor(completionStatus))
                        }
                    }
                    
                    HStack(spacing: 8) {
                        Text("Internship Title:")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                        Text(student.jobintern_title)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.primary)
                    }
                }
                .padding(.top, 4)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 12) {
                // Profile Picture
                profileImageView(student: student)
                    .frame(width: 60, height: 60)
                
                // Attendance Button
                Button {
                    selectedStudentForAttendance = student
                    showingStudentAttendanceDetail = true
                } label: {
                    Text("Attendance")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.green.opacity(0.8))
                        .cornerRadius(8)
                }
                .disabled(student.joining_status?.lowercased() != "joined")
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    private func completionStatusColor(_ status: String) -> Color {
        switch status.lowercased() {
        case "completed":
            return .green
        case "ongoing":
            return .blue
        default:
            return .gray
        }
    }
    
    private var filteredStudents: [HiredStudent] {
        var filtered = allStudents
        
        // Apply search filter
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            filtered = filtered.filter {
                $0.FullName.lowercased().contains(query) ||
                $0.Reg_No.lowercased().contains(query) ||
                $0.s_email.lowercased().contains(query)
            }
        }
        
        // Apply status filter
        if selectedStatusFilter != "All" {
            filtered = filtered.filter { student in
                switch selectedStatusFilter {
                case "Selected":
                    return student.status.lowercased() == "selected"
                case "Joined":
                    return student.joining_status?.lowercased() == "joined"
                case "Pending":
                    return student.joining_status?.lowercased() == "pending"
                case "Not Joined":
                    return student.joining_status?.lowercased() == "not_joined" || student.joining_status?.lowercased() == "not joined"
                default:
                    return true
                }
            }
        }
        
        return filtered
    }

    // MARK: - Profile Image View

    private func profileImageView(student: HiredStudent) -> some View {
        Group {
            if let pic = student.s_profilepic,
               let url = URL(string: apiBase + pic) {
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
                        defaultAvatar(for: student.FullName)
                    @unknown default:
                        defaultAvatar(for: student.FullName)
                    }
                }
            } else {
                defaultAvatar(for: student.FullName)
            }
        }
    }

    // MARK: - Filtered Data

    private var filteredJobGroups: [JobInternshipGroup] {
        var groups = jobGroups

        if selectedJobFilter != "All Jobs" {
            groups = groups.filter { $0.JobTitle == selectedJobFilter }
        }

        if selectedStatusFilter != "All" {
            let target = selectedStatusFilter.lowercased()
            groups = groups.map { group in
                let filteredStudents = group.Students.filter { student in
                    student.status.lowercased() == target ||
                    (student.joining_status?.lowercased() ?? "") == target
                }
                var copy = group
                copy.Students = filteredStudents
                return copy
            }.filter { !$0.Students.isEmpty }
        }

        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !q.isEmpty {
            groups = groups.map { group in
                let filteredStudents = group.Students.filter {
                    $0.FullName.lowercased().contains(q) ||
                    $0.Reg_No.lowercased().contains(q) ||
                    $0.s_email.lowercased().contains(q)
                }
                var copy = group
                copy.Students = filteredStudents
                return copy
            }.filter { !$0.Students.isEmpty }
        }

        return groups
    }

    private func filteredStudents(from students: [HiredStudent]) -> [HiredStudent] {
        students
    }

    // MARK: - Filter Sheet

    private var filterSheetView: some View {
        NavigationView {
            Form {
                Section(header: Text("Job")) {
                    Picker("Job", selection: $selectedJobFilter) {
                        Text("All Jobs").tag("All Jobs")
                        ForEach(jobGroups.map { $0.JobTitle }, id: \.self) { title in
                            Text(title).tag(title)
                        }
                    }
                }

                Section(header: Text("Status")) {
                    Picker("Status", selection: $selectedStatusFilter) {
                        ForEach(statusFilters, id: \.self) { status in
                            Text(status).tag(status)
                        }
                    }
                }
            }
            .navigationTitle("Filters")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Reset") {
                        selectedJobFilter = "All Jobs"
                        selectedStatusFilter = "All"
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

    // MARK: - Status Badge

    private func statusBadge(text: String, color: Color) -> some View {
        Text(text.capitalized)
            .font(.system(size: 11, weight: .semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(color.opacity(0.15))
            .foregroundColor(color)
            .cornerRadius(10)
    }

    // MARK: - Default Avatar

    private func defaultAvatar(for name: String) -> some View {
        Circle()
            .fill(Color.blue.opacity(0.2))
            .frame(width: 50, height: 50)
            .overlay(
                Text(String(name.prefix(1)).uppercased())
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.blue)
            )
    }

    // MARK: - API Calls

    @MainActor
    private func fetchHiredStudents() async {
        isLoading = true
        errorMessage = nil

        defer { isLoading = false }

        guard let url = URL(string: "\(apiBase)/api/company/hiredstudents/\(companyId)") else {
            errorMessage = "Invalid URL"
            return
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)

            if let httpResponse = response as? HTTPURLResponse,
               !(200...299).contains(httpResponse.statusCode) {
                errorMessage = "Server error: \(httpResponse.statusCode)"
                return
            }

            let decoded = try JSONDecoder().decode(HiredStudentsResponse.self, from: data)
            jobGroups = decoded.data ?? []
            
            // Flatten all students into a single list
            allStudents = decoded.data?.flatMap { $0.Students } ?? []
            
            selectedJobFilter = "All Jobs"
            selectedStatusFilter = "All"
        } catch {
            errorMessage = "Failed to load internees: \(error.localizedDescription)"
        }
    }

    @MainActor
    private func markStudentAsJoined(appId: Int) async {
        markAsJoinedLoading = true
        defer { markAsJoinedLoading = false }
        
        guard let url = URL(string: "\(apiBase)/api/company/markjoined") else {
            errorMessage = "Invalid URL for markjoined"
            return
        }
        
        struct JoinUpdateRequest: Codable {
            let AppId: Int
        }
        
        let body = JoinUpdateRequest(AppId: appId)

        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(body)

            let (data, response) = try await URLSession.shared.data(for: request)

            if let httpResponse = response as? HTTPURLResponse {
                if (200...299).contains(httpResponse.statusCode) {
                    // Success response
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let success = json["success"] as? Bool,
                       success {
                        // Successfully marked as joined
                        await fetchHiredStudents()
                    } else {
                        // Try to decode as JoinUpdateResponse
                        if let decoded = try? JSONDecoder().decode(JoinUpdateResponse.self, from: data) {
                            if decoded.success {
                                await fetchHiredStudents()
                            } else {
                                errorMessage = decoded.message
                            }
                        } else {
                            errorMessage = "Failed to parse response"
                        }
                    }
                } else {
                    // Error response
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let message = json["Message"] as? String ?? json["message"] as? String {
                        errorMessage = message
                    } else if let errorString = String(data: data, encoding: .utf8) {
                        errorMessage = errorString
                    } else {
                        errorMessage = "Server error: \(httpResponse.statusCode)"
                    }
                }
            }

        } catch {
            errorMessage = "Failed to mark as joined: \(error.localizedDescription)"
        }
    }
}

