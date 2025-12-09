import SwiftUI

// MARK: - Student Attendance Detail View

struct StudentAttendanceDetailView: View {
    let appId: Int
    let studentName: String
    let regNo: String
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var attendanceData: StudentAttendanceResponse?
    @State private var showingCompletionView = false
    
    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    if isLoading {
                        ProgressView("Loading attendance...")
                            .frame(maxWidth: .infinity, minHeight: 200)
                    } else if let errorMessage = errorMessage {
                        errorView(errorMessage)
                    } else if let data = attendanceData {
                        studentInfoCard(data)
                        attendanceTable(data.data ?? [])
                        markCompletionButton
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("Student Attendance")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.blue)
                    }
                }
            }
        }
        .task {
            await loadStudentAttendance()
        }
        .sheet(isPresented: $showingCompletionView) {
            InternshipCompletionView(
                appId: appId,
                studentName: studentName
            )
        }
    }
    
    // MARK: - Student Info Card
    
    private func studentInfoCard(_ data: StudentAttendanceResponse) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            InfoRow(label: "Name:", value: data.student_name ?? studentName)
            InfoRow(label: "ARID:", value: data.reg_no ?? regNo)
            InfoRow(label: "Email:", value: "-")
            InfoRow(label: "Internship:", value: data.internship_title ?? "-")
            
            if let joiningDate = data.joining_date {
                InfoRow(label: "Joining Date:", value: formatDate(joiningDate))
            }
            
            if let duration = data.estimated_duration_weeks {
                InfoRow(label: "Duration (Weeks):", value: "\(duration)")
            }
            
            Divider()
            
            HStack {
                Text("Attendance:")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
                Spacer()
                Text("\(data.percentage ?? 0)%")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.7)) // Teal color
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    // MARK: - Attendance Table
    
    private func attendanceTable(_ records: [AttendanceRecord]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Table Header
            HStack {
                Text("Date")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Text("Status")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            
            Divider()
            
            // Table Rows
            ForEach(records, id: \.attendance_date) { record in
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(formatDate(record.attendance_date))
                            .font(.system(size: 14))
                            .foregroundColor(.primary)
                        
                        Text(dayOfWeek(for: record.attendance_date))
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text(record.attendance_status.capitalized)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(statusColor(record.attendance_status))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding()
                
                if record.attendance_date != records.last?.attendance_date {
                    Divider()
                }
            }
        }
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    // MARK: - Mark Completion Button
    
    private var markCompletionButton: some View {
        Button {
            showingCompletionView = true
        } label: {
            Text("Mark Completion / Add Remarks")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color(red: 0.0, green: 0.7, blue: 0.7)) // Teal color
                .cornerRadius(12)
        }
    }
    
    // MARK: - Helper Views
    
    private func errorView(_ message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 40))
                .foregroundColor(.orange)
            Text(message)
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 200)
    }
    
    private func statusColor(_ status: String) -> Color {
        switch status.lowercased() {
        case "present":
            return .green
        case "absent":
            return .red
        case "leave":
            return .yellow
        default:
            return .gray
        }
    }
    
    private func formatDate(_ dateString: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        if let date = inputFormatter.date(from: dateString) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "yyyy-MM-dd"
            return outputFormatter.string(from: date)
        }
        return dateString
    }
    
    private func dayOfWeek(for dateString: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        if let date = inputFormatter.date(from: dateString) {
            let dayFormatter = DateFormatter()
            dayFormatter.dateFormat = "EEEE"
            return dayFormatter.string(from: date)
        }
        return ""
    }
    
    // MARK: - API Functions
    
    @MainActor
    private func loadStudentAttendance() async {
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        guard let url = URL(string: "\(apiBase)/api/attendance/student/\(appId)") else {
            errorMessage = "Invalid URL"
            return
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            if let httpResponse = response as? HTTPURLResponse {
                if !(200...299).contains(httpResponse.statusCode) {
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let message = json["Message"] as? String ?? json["message"] as? String {
                        errorMessage = message
                    } else {
                        errorMessage = "Server error: \(httpResponse.statusCode)"
                    }
                    return
                }
            }
            
            let decoded = try JSONDecoder().decode(StudentAttendanceResponse.self, from: data)
            attendanceData = decoded
        } catch {
            errorMessage = "Failed to load attendance: \(error.localizedDescription)"
        }
    }
    
}

// MARK: - Info Row Helper

struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .font(.system(size: 14))
                .foregroundColor(.primary)
        }
    }
}

