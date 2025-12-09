import SwiftUI

// MARK: - API Models

struct JobTitleResponse: Codable {
    let jobs: [JobTitle]?
}

struct JobTitle: Codable, Identifiable {
    var id: Int { jobintern_id }
    let jobintern_id: Int
    let jobintern_title: String
}

struct AttendanceJoinedStudentsResponse: Codable {
    let Students: [AttendanceJoinedStudent]?
}

struct AttendanceJoinedStudent: Codable, Identifiable {
    var id: Int { app_id }
    let app_id: Int
    let Reg_No: String
    let St_firstname: String
    let St_lastname: String
    let s_email: String
    let joining_date: String?
    let expected_end_date: String?
    let estimated_duration_weeks: Int?
    let jobintern_title: String
    let jobintern_id: Int
    let company_name: String?
    
    var fullName: String {
        "\(St_firstname) \(St_lastname)"
    }
}

struct AttendanceByDateResponse: Codable {
    let done: Bool
    let totalStudents: Int
    let presentCount: Int
    let absentCount: Int
    let leaveCount: Int
    let students: [StudentAttendanceStatus]?
}

struct StudentAttendanceStatus: Codable, Identifiable {
    var id: Int { app_id }
    let app_id: Int
    let FullName: String
    let s_email: String
    let status: String
}

struct AttendanceRequest: Codable {
    let AppId: Int
    let AttendanceDate: String
    let AttendanceStatus: String
    let Remarks: String?
}

struct StudentAttendanceResponse: Codable {
    let success: Bool
    let student_name: String?
    let reg_no: String?
    let internship_title: String?
    let joining_date: String?
    let estimated_duration_weeks: Int?
    let data: [AttendanceRecord]?
    let percentage: Int?
}

struct AttendanceRecord: Codable {
    let attendance_date: String
    let attendance_status: String
}

struct MarkCompleteRequest: Codable {
    let AppId: Int
    let CompletionDate: String
    let FinalRemarks: String?
}

// MARK: - Main View

struct AttendanceManagementView: View {
    let companyId: Int
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var students: [AttendanceJoinedStudent] = []
    @State private var selectedDate = Date()
    @State private var attendanceData: AttendanceByDateResponse?
    @State private var isMarkingAttendance = false
    
    // Job selection
    @State private var availableJobs: [JobTitle] = []
    @State private var selectedJob: JobTitle?
    @State private var showingJobPicker = false
    
    // Track selected attendance status for each student (for immediate UI update)
    @State private var studentAttendanceStatus: [Int: String] = [:] // [app_id: status]
    
    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
    
    private var currentJobId: Int? {
        selectedJob?.jobintern_id
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Date Picker Header
                datePickerHeader
                
                // Summary Card
                if let attendance = attendanceData {
                    summaryCard(attendance)
                }
                
                // Students List
                if selectedJob == nil {
                    VStack {
                        Spacer()
                        Text("Please select a job to view students")
                            .foregroundColor(.gray)
                            .padding()
                        Spacer()
                    }
                } else if isLoading {
                    Spacer()
                    ProgressView("Loading...")
                    Spacer()
                } else if let errorMessage = errorMessage {
                    errorView(errorMessage)
                } else if students.isEmpty {
                    emptyView
                } else {
                    studentsListView
                }
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("Attendance")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task {
                            await loadAttendanceForDate()
                        }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(isLoading)
                }
            }
        }
        .task {
            await loadAvailableJobs()
        }
        .sheet(isPresented: $showingJobPicker) {
            jobPickerSheet
        }
    }
    
    // MARK: - Date Picker Header
    
    private var datePickerHeader: some View {
        VStack(spacing: 12) {
            // Select Job Button
            Button {
                showingJobPicker = true
            } label: {
                HStack {
                    Text("Select Job:")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.primary)
                    Spacer()
                    Text(selectedJob?.jobintern_title ?? "Select Job")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
            }
            
            DatePicker("Select Date", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.compact)
                .onChange(of: selectedDate) { _ in
                    Task {
                        await loadAttendanceForDate()
                    }
                }
        }
        .padding()
        .background(Color.white)
    }
    
    // MARK: - Job Picker Sheet
    
    private var jobPickerSheet: some View {
        NavigationView {
            List {
                ForEach(availableJobs) { job in
                    Button {
                        selectedJob = job
                        showingJobPicker = false
                        Task {
                            await loadStudents()
                            await loadAttendanceForDate()
                        }
                    } label: {
                        HStack {
                            Text(job.jobintern_title)
                                .foregroundColor(.primary)
                            Spacer()
                            if selectedJob?.jobintern_id == job.jobintern_id {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Job")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        showingJobPicker = false
                    }
                }
            }
        }
    }
    
    // MARK: - Summary Card
    
    private func summaryCard(_ attendance: AttendanceByDateResponse) -> some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Total Students")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    Text("\(attendance.totalStudents)")
                        .font(.system(size: 20, weight: .bold))
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("Present")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    Text("\(attendance.presentCount)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.green)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("Absent")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    Text("\(attendance.absentCount)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.red)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("Leave")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    Text("\(attendance.leaveCount)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.orange)
                }
            }
            
            if attendance.done {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    Text("Attendance marked for this date")
                        .font(.system(size: 12))
                        .foregroundColor(.green)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .padding(.horizontal)
        .padding(.top, 8)
    }
    
    // MARK: - Students List View
    
    private var studentsListView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(students) { student in
                    studentAttendanceCard(student)
                }
            }
            .padding()
        }
    }
    
    // MARK: - Student Attendance Card
    
    private func studentAttendanceCard(_ student: AttendanceJoinedStudent) -> some View {
        // Get current status - check local state first, then API data
        let localStatus = studentAttendanceStatus[student.app_id]?.lowercased()
        let apiStatus = attendanceData?.students?.first(where: { $0.app_id == student.app_id })?.status.lowercased()
        let currentStatus = localStatus ?? apiStatus ?? "not done"
        let isMarked = currentStatus != "not done" && currentStatus != "not marked"
        
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(student.fullName.uppercased())
                        .font(.system(size: 15, weight: .bold))
                    
                    Text(student.Reg_No)
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                // Current status badge - show "Marked" if any status is set, otherwise "Not Marked"
                if isMarked {
                    statusBadge("Marked")
                } else {
                    statusBadge("Not Marked")
                }
            }
            
            Divider()
            
            // Attendance buttons - highlight the selected one
            HStack(spacing: 8) {
                attendanceButton(student: student, status: "present", color: Color.green, isSelected: currentStatus == "present")
                attendanceButton(student: student, status: "absent", color: Color.red, isSelected: currentStatus == "absent")
                attendanceButton(student: student, status: "leave", color: Color.orange, isSelected: currentStatus == "leave")
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
    
    private func attendanceButton(student: AttendanceJoinedStudent, status: String, color: Color, isSelected: Bool) -> some View {
        Button {
            // Update UI immediately (optimistic update)
            studentAttendanceStatus[student.app_id] = status
            
            // Then call API in background
            Task {
                await markAttendance(appId: student.app_id, status: status)
            }
        } label: {
            Text(status.capitalized)
                .font(.system(size: 12, weight: isSelected ? .semibold : .medium))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(isSelected ? color : color.opacity(0.7))
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(isSelected ? Color.white : Color.clear, lineWidth: isSelected ? 2 : 0)
                )
                .cornerRadius(6)
                .shadow(color: isSelected ? color.opacity(0.4) : Color.clear, radius: isSelected ? 3 : 0, x: 0, y: 2)
        }
        .disabled(isMarkingAttendance)
    }
    
    private func statusBadge(_ status: String) -> some View {
        // For "Not Marked" and "Marked", use gray color
        let badgeColor: Color
        let badgeText: String
        
        if status.lowercased() == "not marked" || status.lowercased() == "not done" {
            badgeColor = .gray
            badgeText = "Not Marked"
        } else if status.lowercased() == "marked" {
            badgeColor = .gray
            badgeText = "Marked"
        } else {
            let (text, color) = statusInfo(for: status)
            badgeColor = color
            badgeText = text
        }
        
        return Text(badgeText)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(badgeColor)
            .cornerRadius(12)
    }
    
    private func statusInfo(for status: String) -> (String, Color) {
        switch status.lowercased() {
        case "present":
            return ("Present", .green)
        case "absent":
            return ("Absent", .red)
        case "leave":
            return ("Leave", .orange)
        case "not done":
            return ("Not Marked", .gray)
        default:
            return (status.capitalized, .gray)
        }
    }
    
    // MARK: - Empty View
    
    private var emptyView: some View {
        VStack {
            Spacer()
            Text("No students found")
                .foregroundColor(.gray)
            Spacer()
        }
    }
    
    private func errorView(_ message: String) -> some View {
        VStack {
            Spacer()
            Text(message)
                .foregroundColor(.red)
                .multilineTextAlignment(.center)
                .padding()
            Spacer()
        }
    }
    
    // MARK: - API Functions
    
    @MainActor
    private func loadAvailableJobs() async {
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        guard let url = URL(string: "\(apiBase)/api/attendance/jobs") else {
            errorMessage = "Invalid URL"
            return
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            if let httpResponse = response as? HTTPURLResponse {
                if !(200...299).contains(httpResponse.statusCode) {
                    errorMessage = "Server error: \(httpResponse.statusCode)"
                    return
                }
            }
            
            let decoded = try JSONDecoder().decode(JobTitleResponse.self, from: data)
            availableJobs = decoded.jobs ?? []
            
            // Auto-select first job if available
            if selectedJob == nil, let firstJob = availableJobs.first {
                selectedJob = firstJob
                await loadStudents()
                await loadAttendanceForDate()
            }
        } catch {
            errorMessage = "Failed to load jobs: \(error.localizedDescription)"
        }
    }
    
    @MainActor
    private func loadStudents() async {
        guard let jobId = currentJobId else {
            students = []
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        guard let url = URL(string: "\(apiBase)/api/attendance/internship/\(jobId)/joinedstudents") else {
            errorMessage = "Invalid URL"
            return
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            if let httpResponse = response as? HTTPURLResponse {
                if !(200...299).contains(httpResponse.statusCode) {
                    errorMessage = "Server error: \(httpResponse.statusCode)"
                    return
                }
            }
            
            let decoded = try JSONDecoder().decode(AttendanceJoinedStudentsResponse.self, from: data)
            students = decoded.Students ?? []
        } catch {
            errorMessage = "Failed to load students: \(error.localizedDescription)"
        }
    }
    
    @MainActor
    private func loadAttendanceForDate() async {
        guard let jobId = currentJobId else {
            attendanceData = nil
            return
        }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        let dateString = dateFormatter.string(from: selectedDate)
        
        guard let url = URL(string: "\(apiBase)/api/attendance/job/\(jobId)/date/\(dateString)") else {
            return
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            if let httpResponse = response as? HTTPURLResponse,
               (200...299).contains(httpResponse.statusCode) {
                let decoded = try JSONDecoder().decode(AttendanceByDateResponse.self, from: data)
                attendanceData = decoded
                
                // Sync local state with server response
                if let students = decoded.students {
                    for student in students {
                        studentAttendanceStatus[student.app_id] = student.status
                    }
                }
            }
        } catch {
            print("Error loading attendance: \(error)")
        }
    }
    
    @MainActor
    private func markAttendance(appId: Int, status: String) async {
        guard let jobId = currentJobId else {
            errorMessage = "Please select a job first"
            return
        }
        
        isMarkingAttendance = true
        defer { isMarkingAttendance = false }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        let dateString = dateFormatter.string(from: selectedDate)
        
        guard let url = URL(string: "\(apiBase)/api/attendance/internship/\(jobId)/attendance") else {
            errorMessage = "Invalid URL"
            return
        }
        
        let body = AttendanceRequest(
            AppId: appId,
            AttendanceDate: dateString,
            AttendanceStatus: status,
            Remarks: nil
        )
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(body)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                if (200...299).contains(httpResponse.statusCode) {
                    // Refresh attendance data to sync with server
                    await loadAttendanceForDate()
                } else {
                    // On error, revert the optimistic update
                    studentAttendanceStatus.removeValue(forKey: appId)
                    
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let message = json["Message"] as? String ?? json["message"] as? String {
                        errorMessage = message
                    } else {
                        errorMessage = "Failed to mark attendance"
                    }
                }
            }
        } catch {
            // On error, revert the optimistic update
            studentAttendanceStatus.removeValue(forKey: appId)
            errorMessage = "Error: \(error.localizedDescription)"
        }
    }
    
}

