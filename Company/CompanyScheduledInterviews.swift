//import SwiftUI
//
//// MARK: - API Models for Scheduled Interviews
//
//struct ScheduledInterviewResponse: Codable, Identifiable {
//    let id = UUID()
//
//    let interview_id: Int
//    let interview_type: String?
//    let ref_id: Int?
//    let scheduled_date: String?
//    let start_time: String?
//    let end_time: String?
//    let mode: String?
//    let venue: String?
//    let room_no: String?
//    let interviewer_name: String?
//    let interview_status: String?
//
//    let Reg_No: String?
//    let StudentName: String?
//    let s_email: String?
//    let DOMICILE: String?
//    let Sex: String?
//    let Sess: String?
//    let Section: String?
//    let Degree_Received: String?
//    let Year: String?
//    let s_profilepic: String?
//    let CGPA: String?
//
//    let Skills: [InterviewSkill]?
//    let Technologies: [InterviewTechnology]?
//
//    private enum CodingKeys: String, CodingKey {
//        case interview_id, interview_type, ref_id, scheduled_date, start_time, end_time, mode, venue, room_no, interviewer_name, interview_status
//        case Reg_No, StudentName, s_email, DOMICILE, Sex, Sess, Section, Degree_Received, Year, s_profilepic, CGPA
//        case Skills, Technologies
//    }
//}
//
//struct InterviewSkill: Codable, Identifiable {
//    var id = UUID()
//
//    let skill_name: String?
//    let skill_level: String?
//
//    private enum CodingKeys: String, CodingKey {
//        case skill_name, skill_level
//    }
//}
//
//struct InterviewTechnology: Codable, Identifiable {
//    var id = UUID()
//
//    let tech_name: String?
//    let tech_level: String?
//
//    private enum CodingKeys: String, CodingKey {
//        case tech_name, tech_level
//    }
//}
//
//// MARK: - Main View
//
//struct CompanyScheduledInterviews: View {
//    let companyId: Int
//    let userId: Int
//    let internshipId: Int
//    let internshipTitle: String
//
//    @State private var isLoading = true
//    @State private var errorMessage: String?
//    @State private var interviews: [ScheduledInterviewResponse] = []
//    @State private var searchText = ""
//    @State private var selectedFilter = "All"
//    @State private var showingInterviewDetail = false
//    @State private var selectedInterview: ScheduledInterviewResponse?
//
//    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
//
//    private let filterOptions = ["All", "Today", "Upcoming", "Completed", "Cancelled"]
//
//    var body: some View {
//        NavigationView {
//            VStack(spacing: 0) {
//                // Header
//                headerView
//
//                // Search and Filter
//                searchAndFilterView
//
//                // Main Content
//                if isLoading {
//                    loadingView
//                } else if let errorMessage = errorMessage {
//                    errorView(errorMessage: errorMessage)
//                } else if interviews.isEmpty {
//                    emptyView
//                } else {
//                    // Interviews List
//                    interviewsListView
//                }
//            }
//            .background(Color(.systemGroupedBackground).ignoresSafeArea())
//            .navigationBarHidden(true)
//            .task {
//                await fetchScheduledInterviews()
//            }
//            .sheet(isPresented: $showingInterviewDetail) {
//                if let interview = selectedInterview {
//                    InterviewDetailView(interview: interview)
//                }
//            }
//        }
//    }
//
//    // MARK: - Header View
//
//    private var headerView: some View {
//        VStack(spacing: 0) {
//            HStack {
//                NavigationLink(destination: EmptyView()) {
//                    Image(systemName: "chevron.left")
//                        .font(.system(size: 20, weight: .medium))
//                        .foregroundColor(.blue)
//                }
//
//                Spacer()
//
//                VStack(spacing: 4) {
//                    Text(internshipTitle)
//                        .font(.system(size: 16, weight: .semibold))
//                        .foregroundColor(.primary)
//                        .lineLimit(1)
//
//                    Text("Scheduled Interviews")
//                        .font(.system(size: 12))
//                        .foregroundColor(.gray)
//                }
//
//                Spacer()
//
//                // Empty space for alignment
//                NavigationLink(destination: EmptyView()) {
//                    Image(systemName: "chevron.left")
//                        .font(.system(size: 20, weight: .medium))
//                        .foregroundColor(.clear)
//                }
//            }
//            .padding(.horizontal, 16)
//            .padding(.vertical, 12)
//
//            Divider()
//        }
//        .background(Color.white)
//    }
//
//    // MARK: - Search and Filter View
//
//    private var searchAndFilterView: some View {
//        VStack(spacing: 12) {
//            // Search Bar
//            HStack {
//                Image(systemName: "magnifyingglass")
//                    .foregroundColor(.gray)
//                    .font(.system(size: 14))
//
//                TextField("Search by student name or reg no...", text: $searchText)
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
//            .padding(.horizontal, 16)
//
//            // Filter Chips
//            ScrollView(.horizontal, showsIndicators: false) {
//                HStack(spacing: 8) {
//                    ForEach(filterOptions, id: \.self) { option in
//                        FilterChip(
//                            title: option,
//                            isSelected: selectedFilter == option,
//                            action: { selectedFilter = option }
//                        )
//                    }
//                }
//                .padding(.horizontal, 16)
//            }
//            .padding(.bottom, 8)
//        }
//        .padding(.top, 12)
//        .background(Color.white)
//    }
//
//    // MARK: - Loading View
//
//    private var loadingView: some View {
//        VStack {
//            Spacer()
//            ProgressView("Loading interviews...")
//            Spacer()
//        }
//    }
//
//    // MARK: - Error View
//
//    private func errorView(errorMessage: String) -> some View {
//        VStack {
//            Spacer()
//            VStack(spacing: 20) {
//                Image(systemName: "exclamationmark.triangle")
//                    .font(.system(size: 50))
//                    .foregroundColor(.orange)
//
//                VStack(spacing: 8) {
//                    Text("Failed to load interviews")
//                        .font(.system(size: 18, weight: .semibold))
//                        .foregroundColor(.primary)
//
//                    Text(errorMessage)
//                        .font(.system(size: 14))
//                        .foregroundColor(.gray)
//                        .multilineTextAlignment(.center)
//                        .padding(.horizontal, 24)
//                }
//
//                Button("Retry") {
//                    Task {
//                        await fetchScheduledInterviews()
//                    }
//                }
//                .buttonStyle(.borderedProminent)
//                .tint(.blue)
//            }
//            .padding()
//            Spacer()
//        }
//    }
//
//    // MARK: - Empty View
//
//    private var emptyView: some View {
//        VStack {
//            Spacer()
//            VStack(spacing: 16) {
//                Image(systemName: "calendar.badge.exclamationmark")
//                    .font(.system(size: 50))
//                    .foregroundColor(.gray)
//
//                VStack(spacing: 8) {
//                    Text("No scheduled interviews")
//                        .font(.system(size: 18, weight: .medium))
//                        .foregroundColor(.primary)
//
//                    Text("Schedule interviews for applicants to appear here")
//                        .font(.system(size: 14))
//                        .foregroundColor(.gray.opacity(0.8))
//                        .multilineTextAlignment(.center)
//                        .padding(.horizontal, 24)
//                }
//
//                Button("Refresh") {
//                    Task {
//                        await fetchScheduledInterviews()
//                    }
//                }
//                .buttonStyle(.bordered)
//                .tint(.blue)
//            }
//            .padding()
//            Spacer()
//        }
//    }
//
//    // MARK: - Interviews List View
//
//    private var interviewsListView: some View {
//        ScrollView {
//            LazyVStack(spacing: 12) {
//                ForEach(filteredInterviews) { interview in
//                    interviewCard(interview)
//                        .padding(.horizontal, 16)
//                }
//            }
//            .padding(.vertical, 16)
//        }
//    }
//
//    private func interviewCard(_ interview: ScheduledInterviewResponse) -> some View {
//        Button(action: {
//            selectedInterview = interview
//            showingInterviewDetail = true
//        }) {
//            VStack(alignment: .leading, spacing: 12) {
//                HStack(alignment: .top, spacing: 12) {
//                    // Interview Status Badge
//                    statusBadge(interview.interview_status ?? "scheduled")
//
//                    // Student Info
//                    VStack(alignment: .leading, spacing: 4) {
//                        Text(interview.StudentName ?? "Unknown Student")
//                            .font(.system(size: 15, weight: .semibold))
//                            .foregroundColor(.primary)
//
//                        Text(interview.Reg_No ?? "")
//                            .font(.system(size: 13))
//                            .foregroundColor(.gray)
//
//                        if let cgpa = interview.CGPA, cgpa != "N/A" {
//                            Text("CGPA: \(cgpa)")
//                                .font(.system(size: 12))
//                                .foregroundColor(cgpaColor(cgpa))
//                        }
//                    }
//
//                    Spacer()
//
//                    // Chevron for details
//                    Image(systemName: "chevron.right")
//                        .font(.system(size: 14))
//                        .foregroundColor(.gray)
//                }
//
//                Divider()
//
//                // Interview Details
//                VStack(alignment: .leading, spacing: 8) {
//                    HStack {
//                        Image(systemName: "calendar")
//                            .font(.system(size: 11))
//                            .foregroundColor(.gray)
//                        Text(formatInterviewDate(interview.scheduled_date ?? ""))
//                            .font(.system(size: 12))
//                            .foregroundColor(.gray)
//                    }
//
//                    HStack {
//                        Image(systemName: "clock")
//                            .font(.system(size: 11))
//                            .foregroundColor(.gray)
//                        Text("\(formatTime(interview.start_time ?? "")) - \(formatTime(interview.end_time ?? ""))")
//                            .font(.system(size: 12))
//                            .foregroundColor(.gray)
//                    }
//
//                    HStack {
//                        Image(systemName: "mappin.circle")
//                            .font(.system(size: 11))
//                            .foregroundColor(.gray)
//                        Text(interview.venue ?? "Venue not specified")
//                            .font(.system(size: 12))
//                            .foregroundColor(.gray)
//                            .lineLimit(1)
//                    }
//
//                    HStack {
//                        Image(systemName: "person.fill")
//                            .font(.system(size: 11))
//                            .foregroundColor(.gray)
//                        Text("Interviewer: \(interview.interviewer_name ?? "Company HR")")
//                            .font(.system(size: 12))
//                            .foregroundColor(.gray)
//                    }
//                }
//            }
//            .padding(12)
//            .background(Color.white)
//            .cornerRadius(12)
//            .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//        }
//        .buttonStyle(PlainButtonStyle())
//    }
//
//    private func statusBadge(_ status: String) -> some View {
//        let (text, color) = statusInfo(for: status)
//
//        return Text(text)
//            .font(.system(size: 10, weight: .semibold))
//            .foregroundColor(.white)
//            .padding(.horizontal, 8)
//            .padding(.vertical, 2)
//            .background(color)
//            .cornerRadius(4)
//    }
//
//    private func statusInfo(for status: String) -> (String, Color) {
//        switch status.lowercased() {
//        case "completed":
//            return ("Completed", .green)
//        case "scheduled":
//            return ("Scheduled", .blue)
//        case "cancelled":
//            return ("Cancelled", .red)
//        case "rescheduled":
//            return ("Rescheduled", .orange)
//        default:
//            return (status.capitalized, .gray)
//        }
//    }
//
//    // MARK: - Filter Chip View
//
//    struct FilterChip: View {
//        let title: String
//        let isSelected: Bool
//        let action: () -> Void
//
//        var body: some View {
//            Button(action: action) {
//                Text(title)
//                    .font(.system(size: 12, weight: .medium))
//                    .foregroundColor(isSelected ? .white : .blue)
//                    .padding(.horizontal, 12)
//                    .padding(.vertical, 6)
//                    .background(isSelected ? Color.blue : Color.blue.opacity(0.1))
//                    .cornerRadius(16)
//            }
//        }
//    }
//
//    // MARK: - Interview Detail View
//
//    struct InterviewDetailView: View {
//        let interview: ScheduledInterviewResponse
//
//        @Environment(\.presentationMode) var presentationMode
//
//        var body: some View {
//            NavigationView {
//                ScrollView {
//                    VStack(spacing: 16) {
//                        // Header
//                        VStack(spacing: 12) {
//                            statusBadgeLarge(interview.interview_status ?? "scheduled")
//
//                            Text(interview.StudentName ?? "Unknown Student")
//                                .font(.system(size: 20, weight: .bold))
//
//                            Text(interview.Reg_No ?? "")
//                                .font(.system(size: 14))
//                                .foregroundColor(.gray)
//                        }
//                        .padding(.top, 20)
//
//                        // Interview Details Card
//                        infoCard(title: "Interview Details") {
//                            VStack(spacing: 10) {
//                                detailRow(icon: "calendar", title: "Date", value: formatInterviewDate(interview.scheduled_date ?? ""))
//                                detailRow(icon: "clock", title: "Time", value: "\(formatTime(interview.start_time ?? "")) - \(formatTime(interview.end_time ?? ""))")
//                                detailRow(icon: "mappin.circle", title: "Venue", value: interview.venue ?? "Not specified")
//                                detailRow(icon: "person.fill", title: "Interviewer", value: interview.interviewer_name ?? "Company HR")
//                                detailRow(icon: "video", title: "Mode", value: interview.mode?.capitalized ?? "Onsite")
//                                if let room = interview.room_no, !room.isEmpty {
//                                    detailRow(icon: "door.left.hand.open", title: "Room", value: room)
//                                }
//                            }
//                        }
//
//                        // Student Info Card
//                        infoCard(title: "Student Information") {
//                            VStack(spacing: 8) {
//                                detailRow(icon: "envelope", title: "Email", value: interview.s_email ?? "N/A")
//                                detailRow(icon: "person.fill", title: "Gender", value: interview.Sex ?? "N/A")
//                                detailRow(icon: "location", title: "Domicile", value: interview.DOMICILE ?? "N/A")
//                                detailRow(icon: "graduationcap", title: "Degree", value: interview.Degree_Received ?? "N/A")
//                                detailRow(icon: "building.columns", title: "Section", value: interview.Section ?? "N/A")
//                                detailRow(icon: "calendar", title: "Session", value: interview.Sess ?? "N/A")
//                                detailRow(icon: "number", title: "Year", value: interview.Year ?? "N/A")
//                                if let cgpa = interview.CGPA, cgpa != "N/A" {
//                                    detailRow(icon: "star.fill", title: "CGPA", value: cgpa, isHighlighted: true)
//                                }
//                            }
//                        }
//
//                        // Skills
//                        if let skills = interview.Skills, !skills.isEmpty {
//                            infoCard(title: "Skills") {
//                                VStack(spacing: 8) {
//                                    ForEach(skills) { skill in
//                                        HStack {
//                                            Text(skill.skill_name ?? "")
//                                                .font(.system(size: 14))
//                                            Spacer()
//                                            Text(skill.skill_level ?? "")
//                                                .font(.system(size: 12, weight: .medium))
//                                                .padding(.horizontal, 8)
//                                                .padding(.vertical, 2)
//                                                .background(Color.blue.opacity(0.1))
//                                                .foregroundColor(.blue)
//                                                .cornerRadius(4)
//                                        }
//                                    }
//                                }
//                            }
//                        }
//
//                        // Technologies
//                        if let technologies = interview.Technologies, !technologies.isEmpty {
//                            infoCard(title: "Technologies") {
//                                VStack(spacing: 8) {
//                                    ForEach(technologies) { tech in
//                                        HStack {
//                                            Text(tech.tech_name ?? "")
//                                                .font(.system(size: 14))
//                                            Spacer()
//                                            Text(tech.tech_level ?? "")
//                                                .font(.system(size: 12, weight: .medium))
//                                                .padding(.horizontal, 8)
//                                                .padding(.vertical, 2)
//                                                .background(Color.green.opacity(0.1))
//                                                .foregroundColor(.green)
//                                                .cornerRadius(4)
//                                        }
//                                    }
//                                }
//                            }
//                        }
//                    }
//                    .padding(.horizontal, 16)
//                    .padding(.bottom, 20)
//                }
//                .navigationTitle("Interview Details")
//                .navigationBarTitleDisplayMode(.inline)
//                .toolbar {
//                    ToolbarItem(placement: .navigationBarTrailing) {
//                        Button("Close") {
//                            presentationMode.wrappedValue.dismiss()
//                        }
//                    }
//                }
//            }
//        }
//
//        private func statusBadgeLarge(_ status: String) -> some View {
//            let (text, color) = statusInfo(for: status)
//
//            return Text(text)
//                .font(.system(size: 12, weight: .semibold))
//                .foregroundColor(.white)
//                .padding(.horizontal, 12)
//                .padding(.vertical, 6)
//                .background(color)
//                .cornerRadius(8)
//        }
//
//        private func statusInfo(for status: String) -> (String, Color) {
//            switch status.lowercased() {
//            case "completed":
//                return ("Completed", .green)
//            case "scheduled":
//                return ("Scheduled", .blue)
//            case "cancelled":
//                return ("Cancelled", .red)
//            case "rescheduled":
//                return ("Rescheduled", .orange)
//            default:
//                return (status.capitalized, .gray)
//            }
//        }
//
//        private func infoCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
//            VStack(alignment: .leading, spacing: 12) {
//                Text(title)
//                    .font(.system(size: 16, weight: .semibold))
//                    .foregroundColor(.primary)
//
//                content()
//            }
//            .padding(16)
//            .background(Color.white)
//            .cornerRadius(12)
//            .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//        }
//
//        private func detailRow(icon: String, title: String, value: String, isHighlighted: Bool = false) -> some View {
//            HStack {
//                Image(systemName: icon)
//                    .font(.system(size: 14))
//                    .foregroundColor(.gray)
//                    .frame(width: 24)
//
//                Text(title)
//                    .font(.system(size: 14))
//                    .foregroundColor(.gray)
//                    .frame(width: 80, alignment: .leading)
//
//                Text(value)
//                    .font(.system(size: 14, weight: isHighlighted ? .bold : .regular))
//                    .foregroundColor(isHighlighted ? .blue : .primary)
//
//                Spacer()
//            }
//        }
//
//        private func formatInterviewDate(_ dateString: String) -> String {
//            let inputFormatter = DateFormatter()
//            inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
//            inputFormatter.locale = Locale(identifier: "en_US_POSIX")
//
//            if let date = inputFormatter.date(from: dateString) {
//                let outputFormatter = DateFormatter()
//                outputFormatter.dateFormat = "MMM d, yyyy"
//                return outputFormatter.string(from: date)
//            }
//            return dateString
//        }
//
//        private func formatTime(_ timeString: String) -> String {
//            // Assuming time is in "HH:mm:ss" format
//            let inputFormatter = DateFormatter()
//            inputFormatter.dateFormat = "HH:mm:ss"
//            inputFormatter.locale = Locale(identifier: "en_US_POSIX")
//
//            if let date = inputFormatter.date(from: timeString) {
//                let outputFormatter = DateFormatter()
//                outputFormatter.dateFormat = "hh:mm a"
//                return outputFormatter.string(from: date)
//            }
//            return timeString
//        }
//    }
//
//    // MARK: - Helper Methods
//
//    private var filteredInterviews: [ScheduledInterviewResponse] {
//        var filtered = interviews
//
//        // Apply search filter
//        if !searchText.isEmpty {
//            let query = searchText.lowercased()
//            filtered = filtered.filter {
//                ($0.StudentName?.lowercased().contains(query) ?? false) ||
//                ($0.Reg_No?.lowercased().contains(query) ?? false) ||
//                ($0.s_email?.lowercased().contains(query) ?? false)
//            }
//        }
//
//        // Apply status filter
//        if selectedFilter != "All" {
//            let statusMap: [String: String] = [
//                "Today": "scheduled",
//                "Upcoming": "scheduled",
//                "Completed": "completed",
//                "Cancelled": "cancelled"
//            ]
//
//            if let targetStatus = statusMap[selectedFilter] {
//                filtered = filtered.filter { ($0.interview_status ?? "").lowercased() == targetStatus }
//            }
//        }
//
//        return filtered
//    }
//
//    private func cgpaColor(_ cgpa: String) -> Color {
//        if let value = Double(cgpa) {
//            if value >= 3.5 { return .green }
//            if value >= 3.0 { return .blue }
//            if value >= 2.5 { return .orange }
//            return .red
//        }
//        return .gray
//    }
//
//    private func formatInterviewDate(_ dateString: String) -> String {
//        let inputFormatter = DateFormatter()
//        inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
//        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
//
//        if let date = inputFormatter.date(from: dateString) {
//            let outputFormatter = DateFormatter()
//            outputFormatter.dateFormat = "MMM d, yyyy"
//            return outputFormatter.string(from: date)
//        }
//        return dateString
//    }
//
//    private func formatTime(_ timeString: String) -> String {
//        // Assuming time is in "HH:mm:ss" format
//        let inputFormatter = DateFormatter()
//        inputFormatter.dateFormat = "HH:mm:ss"
//        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
//
//        if let date = inputFormatter.date(from: timeString) {
//            let outputFormatter = DateFormatter()
//            outputFormatter.dateFormat = "hh:mm a"
//            return outputFormatter.string(from: date)
//        }
//        return timeString
//    }
//
//    // MARK: - API Call
//
//    @MainActor
//    private func fetchScheduledInterviews() async {
//        isLoading = true
//        errorMessage = nil
//
//        defer { isLoading = false }
//
//        // Note: Your API endpoint is /api/company/interviews/scheduled/{companyId}
//        // But it filters by interview_status == "completed"
//        // You might need to adjust this or create a new endpoint
//        guard let url = URL(string: "\(apiBase)/api/company/interviews/scheduled/\(companyId)") else {
//            errorMessage = "Invalid URL"
//            return
//        }
//
//        print("Fetching scheduled interviews from: \(url.absoluteString)")
//
//        do {
//            let (data, response) = try await URLSession.shared.data(from: url)
//
//            if let httpResponse = response as? HTTPURLResponse {
//                print("Response status: \(httpResponse.statusCode)")
//
//                if !(200...299).contains(httpResponse.statusCode) {
//                    // Try to extract error message from response
//                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
//                       let message = json["Message"] as? String ?? json["message"] as? String {
//                        errorMessage = "Server error: \(httpResponse.statusCode) - \(message)"
//                    } else {
//                        errorMessage = "Server error: \(httpResponse.statusCode)"
//                    }
//                    return
//                }
//            }
//
//            // Print raw response for debugging
//            if let responseString = String(data: data, encoding: .utf8) {
//                print("=== API RESPONSE ===")
//                print(responseString)
//                print("=== END RESPONSE ===")
//            }
//
//            // Decode the response
//            let decoder = JSONDecoder()
//            let interviewsArray = try decoder.decode([ScheduledInterviewResponse].self, from: data)
//
//            // Filter by internship ID if needed
//            interviews = interviewsArray.filter { $0.ref_id == internshipId }
//            print("Successfully loaded \(interviews.count) interviews for internship \(internshipId)")
//
//        } catch {
//            print("Fetch error: \(error)")
//            errorMessage = "Failed to load interviews: \(error.localizedDescription)"
//        }
//    }
//}
//
//// MARK: - Preview
//
//struct CompanyScheduledInterviews_Previews: PreviewProvider {
//    static var previews: some View {
//        CompanyScheduledInterviews(
//            companyId: 1,
//            userId: 1,
//            internshipId: 123,
//            internshipTitle: "AI Engineer Internship"
//        )
//    }
//}
//
//
////import SwiftUI
////
////// MARK: - API Models for Scheduled Interviews
////
////struct ScheduledInterviewResponse: Codable, Identifiable {
////    let id = UUID()
////
////    let interview_id: Int
////    let interview_type: String?
////    let ref_id: Int?
////    let scheduled_date: String?
////    let start_time: String?
////    let end_time: String?
////    let mode: String?
////    let venue: String?
////    let room_no: String?
////    let interviewer_name: String?
////    let interview_status: String?
////
////    let Reg_No: String?
////    let StudentName: String?
////    let s_email: String?
////    let DOMICILE: String?
////    let Sex: String?
////    let Sess: String?
////    let Section: String?
////    let Degree_Received: String?
////    let Year: String?
////    let s_profilepic: String?
////    let CGPA: String?
////
////    let Skills: [InterviewSkill]?
////    let Technologies: [InterviewTechnology]?
////
////    private enum CodingKeys: String, CodingKey {
////        case interview_id, interview_type, ref_id, scheduled_date, start_time, end_time, mode, venue, room_no, interviewer_name, interview_status
////        case Reg_No, StudentName, s_email, DOMICILE, Sex, Sess, Section, Degree_Received, Year, s_profilepic, CGPA
////        case Skills, Technologies
////    }
////}
////
////struct InterviewSkill: Codable, Identifiable {
////    var id = UUID()
////
////    let skill_name: String?
////    let skill_level: String?
////
////    private enum CodingKeys: String, CodingKey {
////        case skill_name, skill_level
////    }
////}
////
////struct InterviewTechnology: Codable, Identifiable {
////    var id = UUID()
////
////    let tech_name: String?
////    let tech_level: String?
////
////    private enum CodingKeys: String, CodingKey {
////        case tech_name, tech_level
////    }
////}
////
////// MARK: - Main View
////
////struct CompanyScheduledInterviews: View {
////    let companyId: Int
////    let userId: Int
////    let internshipId: Int
////    let internshipTitle: String
////
////    @State private var isLoading = true
////    @State private var errorMessage: String?
////    @State private var interviews: [ScheduledInterviewResponse] = []
////    @State private var searchText = ""
////    @State private var selectedFilter = "All"
////    @State private var showingInterviewDetail = false
////    @State private var selectedInterview: ScheduledInterviewResponse?
////
////    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
////
////    private let filterOptions = ["All", "Today", "Upcoming", "Completed", "Cancelled"]
////
////    var body: some View {
////        NavigationView {
////            VStack(spacing: 0) {
////                // Header
////                headerView
////
////                // Search and Filter
////                searchAndFilterView
////
////                // Main Content
////                if isLoading {
////                    loadingView
////                } else if let errorMessage = errorMessage {
////                    errorView(errorMessage: errorMessage)
////                } else if interviews.isEmpty {
////                    emptyView
////                } else {
////                    // Interviews List
////                    interviewsListView
////                }
////            }
////            .background(Color(.systemGroupedBackground).ignoresSafeArea())
////            .navigationBarHidden(true)
////            .task {
////                await fetchScheduledInterviews()
////            }
////            .sheet(isPresented: $showingInterviewDetail) {
////                if let interview = selectedInterview {
////                    InterviewDetailView(interview: interview)
////                }
////            }
////        }
////    }
////
////    // MARK: - Header View
////
////    private var headerView: some View {
////        VStack(spacing: 0) {
////            HStack {
////                NavigationLink(destination: EmptyView()) {
////                    Image(systemName: "chevron.left")
////                        .font(.system(size: 20, weight: .medium))
////                        .foregroundColor(.blue)
////                }
////
////                Spacer()
////
////                VStack(spacing: 4) {
////                    Text(internshipTitle)
////                        .font(.system(size: 16, weight: .semibold))
////                        .foregroundColor(.primary)
////                        .lineLimit(1)
////
////                    Text("Scheduled Interviews")
////                        .font(.system(size: 12))
////                        .foregroundColor(.gray)
////                }
////
////                Spacer()
////
////                // Empty space for alignment
////                NavigationLink(destination: EmptyView()) {
////                    Image(systemName: "chevron.left")
////                        .font(.system(size: 20, weight: .medium))
////                        .foregroundColor(.clear)
////                }
////            }
////            .padding(.horizontal, 16)
////            .padding(.vertical, 12)
////
////            Divider()
////        }
////        .background(Color.white)
////    }
////
////    // MARK: - Search and Filter View
////
////    private var searchAndFilterView: some View {
////        VStack(spacing: 12) {
////            // Search Bar
////            HStack {
////                Image(systemName: "magnifyingglass")
////                    .foregroundColor(.gray)
////                    .font(.system(size: 14))
////
////                TextField("Search by student name or reg no...", text: $searchText)
////                    .font(.system(size: 14))
////                    .textFieldStyle(PlainTextFieldStyle())
////
////                if !searchText.isEmpty {
////                    Button(action: { searchText = "" }) {
////                        Image(systemName: "xmark.circle.fill")
////                            .foregroundColor(.gray)
////                            .font(.system(size: 14))
////                    }
////                }
////            }
////            .padding(.horizontal, 12)
////            .frame(height: 36)
////            .background(Color.white)
////            .cornerRadius(8)
////            .padding(.horizontal, 16)
////
////            // Filter Chips
////            ScrollView(.horizontal, showsIndicators: false) {
////                HStack(spacing: 8) {
////                    ForEach(filterOptions, id: \.self) { option in
////                        FilterChip(
////                            title: option,
////                            isSelected: selectedFilter == option,
////                            action: { selectedFilter = option }
////                        )
////                    }
////                }
////                .padding(.horizontal, 16)
////            }
////            .padding(.bottom, 8)
////        }
////        .padding(.top, 12)
////        .background(Color.white)
////    }
////
////    // MARK: - Loading View
////
////    private var loadingView: some View {
////        VStack {
////            Spacer()
////            ProgressView("Loading interviews...")
////            Spacer()
////        }
////    }
////
////    // MARK: - Error View
////
////    private func errorView(errorMessage: String) -> some View {
////        VStack {
////            Spacer()
////            VStack(spacing: 20) {
////                Image(systemName: "exclamationmark.triangle")
////                    .font(.system(size: 50))
////                    .foregroundColor(.orange)
////
////                VStack(spacing: 8) {
////                    Text("Failed to load interviews")
////                        .font(.system(size: 18, weight: .semibold))
////                        .foregroundColor(.primary)
////
////                    Text(errorMessage)
////                        .font(.system(size: 14))
////                        .foregroundColor(.gray)
////                        .multilineTextAlignment(.center)
////                        .padding(.horizontal, 24)
////                }
////
////                Button("Retry") {
////                    Task {
////                        await fetchScheduledInterviews()
////                    }
////                }
////                .buttonStyle(.borderedProminent)
////                .tint(.blue)
////            }
////            .padding()
////            Spacer()
////        }
////    }
////
////    // MARK: - Empty View
////
////    private var emptyView: some View {
////        VStack {
////            Spacer()
////            VStack(spacing: 16) {
////                Image(systemName: "calendar.badge.exclamationmark")
////                    .font(.system(size: 50))
////                    .foregroundColor(.gray)
////
////                VStack(spacing: 8) {
////                    Text("No scheduled interviews")
////                        .font(.system(size: 18, weight: .medium))
////                        .foregroundColor(.primary)
////
////                    Text("Schedule interviews for applicants to appear here")
////                        .font(.system(size: 14))
////                        .foregroundColor(.gray.opacity(0.8))
////                        .multilineTextAlignment(.center)
////                        .padding(.horizontal, 24)
////                }
////
////                Button("Refresh") {
////                    Task {
////                        await fetchScheduledInterviews()
////                    }
////                }
////                .buttonStyle(.bordered)
////                .tint(.blue)
////            }
////            .padding()
////            Spacer()
////        }
////    }
////
////    // MARK: - Interviews List View
////
////    private var interviewsListView: some View {
////        ScrollView {
////            LazyVStack(spacing: 12) {
////                ForEach(filteredInterviews) { interview in
////                    interviewCard(interview)
////                        .padding(.horizontal, 16)
////                }
////            }
////            .padding(.vertical, 16)
////        }
////    }
////
////    private func interviewCard(_ interview: ScheduledInterviewResponse) -> some View {
////        Button(action: {
////            selectedInterview = interview
////            showingInterviewDetail = true
////        }) {
////            VStack(alignment: .leading, spacing: 12) {
////                HStack(alignment: .top, spacing: 12) {
////                    // Interview Status Badge
////                    statusBadge(interview.interview_status ?? "scheduled")
////
////                    // Student Info
////                    VStack(alignment: .leading, spacing: 4) {
////                        Text(interview.StudentName ?? "Unknown Student")
////                            .font(.system(size: 15, weight: .semibold))
////                            .foregroundColor(.primary)
////
////                        Text(interview.Reg_No ?? "")
////                            .font(.system(size: 13))
////                            .foregroundColor(.gray)
////
////                        if let cgpa = interview.CGPA, cgpa != "N/A" {
////                            Text("CGPA: \(cgpa)")
////                                .font(.system(size: 12))
////                                .foregroundColor(cgpaColor(cgpa))
////                        }
////                    }
////
////                    Spacer()
////
////                    // Chevron for details
////                    Image(systemName: "chevron.right")
////                        .font(.system(size: 14))
////                        .foregroundColor(.gray)
////                }
////
////                Divider()
////
////                // Interview Details
////                VStack(alignment: .leading, spacing: 8) {
////                    HStack {
////                        Image(systemName: "calendar")
////                            .font(.system(size: 11))
////                            .foregroundColor(.gray)
////                        Text(formatInterviewDate(interview.scheduled_date ?? ""))
////                            .font(.system(size: 12))
////                            .foregroundColor(.gray)
////                    }
////
////                    HStack {
////                        Image(systemName: "clock")
////                            .font(.system(size: 11))
////                            .foregroundColor(.gray)
////                        Text("\(formatTime(interview.start_time ?? "")) - \(formatTime(interview.end_time ?? ""))")
////                            .font(.system(size: 12))
////                            .foregroundColor(.gray)
////                    }
////
////                    HStack {
////                        Image(systemName: "mappin.circle")
////                            .font(.system(size: 11))
////                            .foregroundColor(.gray)
////                        Text(interview.venue ?? "Venue not specified")
////                            .font(.system(size: 12))
////                            .foregroundColor(.gray)
////                            .lineLimit(1)
////                    }
////
////                    HStack {
////                        Image(systemName: "person.fill")
////                            .font(.system(size: 11))
////                            .foregroundColor(.gray)
////                        Text("Interviewer: \(interview.interviewer_name ?? "Company HR")")
////                            .font(.system(size: 12))
////                            .foregroundColor(.gray)
////                    }
////                }
////            }
////            .padding(12)
////            .background(Color.white)
////            .cornerRadius(12)
////            .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
////        }
////        .buttonStyle(PlainButtonStyle())
////    }
////
////    private func statusBadge(_ status: String) -> some View {
////        let (text, color) = statusInfo(for: status)
////
////        return Text(text)
////            .font(.system(size: 10, weight: .semibold))
////            .foregroundColor(.white)
////            .padding(.horizontal, 8)
////            .padding(.vertical, 2)
////            .background(color)
////            .cornerRadius(4)
////    }
////
////    private func statusInfo(for status: String) -> (String, Color) {
////        switch status.lowercased() {
////        case "completed":
////            return ("Completed", .green)
////        case "scheduled":
////            return ("Scheduled", .blue)
////        case "cancelled":
////            return ("Cancelled", .red)
////        case "rescheduled":
////            return ("Rescheduled", .orange)
////        default:
////            return (status.capitalized, .gray)
////        }
////    }
////
////    // MARK: - Filter Chip View
////
////    struct FilterChip: View {
////        let title: String
////        let isSelected: Bool
////        let action: () -> Void
////
////        var body: some View {
////            Button(action: action) {
////                Text(title)
////                    .font(.system(size: 12, weight: .medium))
////                    .foregroundColor(isSelected ? .white : .blue)
////                    .padding(.horizontal, 12)
////                    .padding(.vertical, 6)
////                    .background(isSelected ? Color.blue : Color.blue.opacity(0.1))
////                    .cornerRadius(16)
////            }
////        }
////    }
////
////    // MARK: - Interview Detail View
////
////    struct InterviewDetailView: View {
////        let interview: ScheduledInterviewResponse
////
////        @Environment(\.presentationMode) var presentationMode
////
////        var body: some View {
////            NavigationView {
////                ScrollView {
////                    VStack(spacing: 16) {
////                        // Header
////                        VStack(spacing: 12) {
////                            statusBadgeLarge(interview.interview_status ?? "scheduled")
////
////                            Text(interview.StudentName ?? "Unknown Student")
////                                .font(.system(size: 20, weight: .bold))
////
////                            Text(interview.Reg_No ?? "")
////                                .font(.system(size: 14))
////                                .foregroundColor(.gray)
////                        }
////                        .padding(.top, 20)
////
////                        // Interview Details Card
////                        infoCard(title: "Interview Details") {
////                            VStack(spacing: 10) {
////                                detailRow(icon: "calendar", title: "Date", value: formatInterviewDate(interview.scheduled_date ?? ""))
////                                detailRow(icon: "clock", title: "Time", value: "\(formatTime(interview.start_time ?? "")) - \(formatTime(interview.end_time ?? ""))")
////                                detailRow(icon: "mappin.circle", title: "Venue", value: interview.venue ?? "Not specified")
////                                detailRow(icon: "person.fill", title: "Interviewer", value: interview.interviewer_name ?? "Company HR")
////                                detailRow(icon: "video", title: "Mode", value: interview.mode?.capitalized ?? "Onsite")
////                                if let room = interview.room_no, !room.isEmpty {
////                                    detailRow(icon: "door.left.hand.open", title: "Room", value: room)
////                                }
////                            }
////                        }
////
////                        // Student Info Card
////                        infoCard(title: "Student Information") {
////                            VStack(spacing: 8) {
////                                detailRow(icon: "envelope", title: "Email", value: interview.s_email ?? "N/A")
////                                detailRow(icon: "person.fill", title: "Gender", value: interview.Sex ?? "N/A")
////                                detailRow(icon: "location", title: "Domicile", value: interview.DOMICILE ?? "N/A")
////                                detailRow(icon: "graduationcap", title: "Degree", value: interview.Degree_Received ?? "N/A")
////                                detailRow(icon: "building.columns", title: "Section", value: interview.Section ?? "N/A")
////                                detailRow(icon: "calendar", title: "Session", value: interview.Sess ?? "N/A")
////                                detailRow(icon: "number", title: "Year", value: interview.Year ?? "N/A")
////                                if let cgpa = interview.CGPA, cgpa != "N/A" {
////                                    detailRow(icon: "star.fill", title: "CGPA", value: cgpa, isHighlighted: true)
////                                }
////                            }
////                        }
////
////                        // Skills
////                        if let skills = interview.Skills, !skills.isEmpty {
////                            infoCard(title: "Skills") {
////                                VStack(spacing: 8) {
////                                    ForEach(skills) { skill in
////                                        HStack {
////                                            Text(skill.skill_name ?? "")
////                                                .font(.system(size: 14))
////                                            Spacer()
////                                            Text(skill.skill_level ?? "")
////                                                .font(.system(size: 12, weight: .medium))
////                                                .padding(.horizontal, 8)
////                                                .padding(.vertical, 2)
////                                                .background(Color.blue.opacity(0.1))
////                                                .foregroundColor(.blue)
////                                                .cornerRadius(4)
////                                        }
////                                    }
////                                }
////                            }
////                        }
////
////                        // Technologies
////                        if let technologies = interview.Technologies, !technologies.isEmpty {
////                            infoCard(title: "Technologies") {
////                                VStack(spacing: 8) {
////                                    ForEach(technologies) { tech in
////                                        HStack {
////                                            Text(tech.tech_name ?? "")
////                                                .font(.system(size: 14))
////                                            Spacer()
////                                            Text(tech.tech_level ?? "")
////                                                .font(.system(size: 12, weight: .medium))
////                                                .padding(.horizontal, 8)
////                                                .padding(.vertical, 2)
////                                                .background(Color.green.opacity(0.1))
////                                                .foregroundColor(.green)
////                                                .cornerRadius(4)
////                                        }
////                                    }
////                                }
////                            }
////                        }
////                    }
////                    .padding(.horizontal, 16)
////                    .padding(.bottom, 20)
////                }
////                .navigationTitle("Interview Details")
////                .navigationBarTitleDisplayMode(.inline)
////                .toolbar {
////                    ToolbarItem(placement: .navigationBarTrailing) {
////                        Button("Close") {
////                            presentationMode.wrappedValue.dismiss()
////                        }
////                    }
////                }
////            }
////        }
////
////        private func statusBadgeLarge(_ status: String) -> some View {
////            let (text, color) = statusInfo(for: status)
////
////            return Text(text)
////                .font(.system(size: 12, weight: .semibold))
////                .foregroundColor(.white)
////                .padding(.horizontal, 12)
////                .padding(.vertical, 6)
////                .background(color)
////                .cornerRadius(8)
////        }
////
////        private func statusInfo(for status: String) -> (String, Color) {
////            switch status.lowercased() {
////            case "completed":
////                return ("Completed", .green)
////            case "scheduled":
////                return ("Scheduled", .blue)
////            case "cancelled":
////                return ("Cancelled", .red)
////            case "rescheduled":
////                return ("Rescheduled", .orange)
////            default:
////                return (status.capitalized, .gray)
////            }
////        }
////
////        private func infoCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
////            VStack(alignment: .leading, spacing: 12) {
////                Text(title)
////                    .font(.system(size: 16, weight: .semibold))
////                    .foregroundColor(.primary)
////
////                content()
////            }
////            .padding(16)
////            .background(Color.white)
////            .cornerRadius(12)
////            .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
////        }
////
////        private func detailRow(icon: String, title: String, value: String, isHighlighted: Bool = false) -> some View {
////            HStack {
////                Image(systemName: icon)
////                    .font(.system(size: 14))
////                    .foregroundColor(.gray)
////                    .frame(width: 24)
////
////                Text(title)
////                    .font(.system(size: 14))
////                    .foregroundColor(.gray)
////                    .frame(width: 80, alignment: .leading)
////
////                Text(value)
////                    .font(.system(size: 14, weight: isHighlighted ? .bold : .regular))
////                    .foregroundColor(isHighlighted ? .blue : .primary)
////
////                Spacer()
////            }
////        }
////
////        private func formatInterviewDate(_ dateString: String) -> String {
////            let inputFormatter = DateFormatter()
////            inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
////            inputFormatter.locale = Locale(identifier: "en_US_POSIX")
////
////            if let date = inputFormatter.date(from: dateString) {
////                let outputFormatter = DateFormatter()
////                outputFormatter.dateFormat = "MMM d, yyyy"
////                return outputFormatter.string(from: date)
////            }
////            return dateString
////        }
////
////        private func formatTime(_ timeString: String) -> String {
////            // Assuming time is in "HH:mm:ss" format
////            let inputFormatter = DateFormatter()
////            inputFormatter.dateFormat = "HH:mm:ss"
////            inputFormatter.locale = Locale(identifier: "en_US_POSIX")
////
////            if let date = inputFormatter.date(from: timeString) {
////                let outputFormatter = DateFormatter()
////                outputFormatter.dateFormat = "hh:mm a"
////                return outputFormatter.string(from: date)
////            }
////            return timeString
////        }
////    }
////
////    // MARK: - Helper Methods
////
////    private var filteredInterviews: [ScheduledInterviewResponse] {
////        var filtered = interviews
////
////        // Apply search filter
////        if !searchText.isEmpty {
////            let query = searchText.lowercased()
////            filtered = filtered.filter {
////                ($0.StudentName?.lowercased().contains(query) ?? false) ||
////                ($0.Reg_No?.lowercased().contains(query) ?? false) ||
////                ($0.s_email?.lowercased().contains(query) ?? false)
////            }
////        }
////
////        // Apply status filter
////        if selectedFilter != "All" {
////            let statusMap: [String: String] = [
////                "Today": "scheduled",
////                "Upcoming": "scheduled",
////                "Completed": "completed",
////                "Cancelled": "cancelled"
////            ]
////
////            if let targetStatus = statusMap[selectedFilter] {
////                filtered = filtered.filter { ($0.interview_status ?? "").lowercased() == targetStatus }
////            }
////        }
////
////        return filtered
////    }
////
////    private func cgpaColor(_ cgpa: String) -> Color {
////        if let value = Double(cgpa) {
////            if value >= 3.5 { return .green }
////            if value >= 3.0 { return .blue }
////            if value >= 2.5 { return .orange }
////            return .red
////        }
////        return .gray
////    }
////
////    private func formatInterviewDate(_ dateString: String) -> String {
////        let inputFormatter = DateFormatter()
////        inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
////        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
////
////        if let date = inputFormatter.date(from: dateString) {
////            let outputFormatter = DateFormatter()
////            outputFormatter.dateFormat = "MMM d, yyyy"
////            return outputFormatter.string(from: date)
////        }
////        return dateString
////    }
////
////    private func formatTime(_ timeString: String) -> String {
////        // Assuming time is in "HH:mm:ss" format
////        let inputFormatter = DateFormatter()
////        inputFormatter.dateFormat = "HH:mm:ss"
////        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
////
////        if let date = inputFormatter.date(from: timeString) {
////            let outputFormatter = DateFormatter()
////            outputFormatter.dateFormat = "hh:mm a"
////            return outputFormatter.string(from: date)
////        }
////        return timeString
////    }
////
////    // MARK: - API Call
////
////    @MainActor
////    private func fetchScheduledInterviews() async {
////        isLoading = true
////        errorMessage = nil
////
////        defer { isLoading = false }
////
////        // Note: Your API endpoint is /api/company/interviews/scheduled/{companyId}
////        // But it filters by interview_status == "completed"
////        // You might need to adjust this or create a new endpoint
////        guard let url = URL(string: "\(apiBase)/api/company/interviews/scheduled/\(companyId)") else {
////            errorMessage = "Invalid URL"
////            return
////        }
////
////        print("Fetching scheduled interviews from: \(url.absoluteString)")
////
////        do {
////            let (data, response) = try await URLSession.shared.data(from: url)
////
////            if let httpResponse = response as? HTTPURLResponse {
////                print("Response status: \(httpResponse.statusCode)")
////
////                if !(200...299).contains(httpResponse.statusCode) {
////                    // Try to extract error message from response
////                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
////                       let message = json["Message"] as? String ?? json["message"] as? String {
////                        errorMessage = "Server error: \(httpResponse.statusCode) - \(message)"
////                    } else {
////                        errorMessage = "Server error: \(httpResponse.statusCode)"
////                    }
////                    return
////                }
////            }
////
////            // Print raw response for debugging
////            if let responseString = String(data: data, encoding: .utf8) {
////                print("=== API RESPONSE ===")
////                print(responseString)
////                print("=== END RESPONSE ===")
////            }
////
////            // Decode the response
////            let decoder = JSONDecoder()
////            let interviewsArray = try decoder.decode([ScheduledInterviewResponse].self, from: data)
////
////            // Filter by internship ID if needed
////            interviews = interviewsArray.filter { $0.ref_id == internshipId }
////            print("Successfully loaded \(interviews.count) interviews for internship \(internshipId)")
////
////        } catch {
////            print("Fetch error: \(error)")
////            errorMessage = "Failed to load interviews: \(error.localizedDescription)"
////        }
////    }
////}
////
////// MARK: - Preview
////
////struct CompanyScheduledInterviews_Previews: PreviewProvider {
////    static var previews: some View {
////        CompanyScheduledInterviews(
////            companyId: 1,
////            userId: 1,
////            internshipId: 123,
////            internshipTitle: "AI Engineer Internship"
////        )
////    }
////}

import SwiftUI

// MARK: - API Models for Scheduled Interviews

// Helper struct for fetching application ID
private struct ApplicantForAppId: Codable {
    let app_id: Int?
    let AppId: Int?
    let application_id: Int?
    let Reg_No: String?
}

struct ScheduledInterviewResponse: Codable, Identifiable {
    let id = UUID()

    let interview_id: Int
    let interview_type: String?
    let ref_id: Int?
    let scheduled_date: String?
    let start_time: String?
    let end_time: String?
    let mode: String?
    let venue: String?
    let room_no: String?
    let interviewer_name: String?
    let interview_status: String?
    let app_id: Int? // Application ID for hire/reject actions

    let Reg_No: String?
    let StudentName: String?
    let s_email: String?
    let DOMICILE: String?
    let Sex: String?
    let Sess: String?
    let Section: String?
    let Degree_Received: String?
    let Year: String?
    let s_profilepic: String?
    let CGPA: String?

    let Skills: [InterviewSkill]?
    let Technologies: [InterviewTechnology]?

    private enum CodingKeys: String, CodingKey {
        case interview_id, interview_type, ref_id, scheduled_date, start_time, end_time, mode, venue, room_no, interviewer_name, interview_status, app_id
        case Reg_No, StudentName, s_email, DOMICILE, Sex, Sess, Section, Degree_Received, Year, s_profilepic, CGPA
        case Skills, Technologies
    }
}

struct InterviewSkill: Codable, Identifiable {
    var id = UUID()

    let skill_name: String?
    let skill_level: String?

    private enum CodingKeys: String, CodingKey {
        case skill_name, skill_level
    }
}

struct InterviewTechnology: Codable, Identifiable {
    var id = UUID()

    let tech_name: String?
    let tech_level: String?

    private enum CodingKeys: String, CodingKey {
        case tech_name, tech_level
    }
}

// MARK: - Filter Chip View

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(isSelected ? .white : .blue)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color.blue.opacity(0.1))
                .cornerRadius(16)
        }
    }
}

// MARK: - Interview Detail View

struct InterviewDetailView: View {
    let interview: ScheduledInterviewResponse
    var onReject: (() -> Void)?
    var onHire: (() -> Void)?
    var onReschedule: (() -> Void)?

    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Header
                    VStack(spacing: 12) {
                        statusBadgeLarge(interview.interview_status ?? "scheduled")

                        Text(interview.StudentName ?? "Unknown Student")
                            .font(.system(size: 20, weight: .bold))

                        Text(interview.Reg_No ?? "")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 20)

                    // Interview Details Card
                    infoCard(title: "Interview Details") {
                        VStack(spacing: 10) {
                            detailRow(icon: "calendar", title: "Date", value: formatInterviewDate(interview.scheduled_date ?? ""))
                            detailRow(icon: "clock", title: "Time", value: "\(formatTime(interview.start_time ?? "")) - \(formatTime(interview.end_time ?? ""))")
                            detailRow(icon: "mappin.circle", title: "Venue", value: interview.venue ?? "Not specified")
                            detailRow(icon: "person.fill", title: "Interviewer", value: interview.interviewer_name ?? "Company HR")
                            detailRow(icon: "video", title: "Mode", value: interview.mode?.capitalized ?? "Onsite")
                            if let room = interview.room_no, !room.isEmpty {
                                detailRow(icon: "door.left.hand.open", title: "Room", value: room)
                            }
                        }
                    }

                    // Student Info Card
                    infoCard(title: "Student Information") {
                        VStack(spacing: 8) {
                            detailRow(icon: "envelope", title: "Email", value: interview.s_email ?? "N/A")
                            detailRow(icon: "person.fill", title: "Gender", value: interview.Sex ?? "N/A")
                            detailRow(icon: "location", title: "Domicile", value: interview.DOMICILE ?? "N/A")
                            detailRow(icon: "graduationcap", title: "Degree", value: interview.Degree_Received ?? "N/A")
                            detailRow(icon: "building.columns", title: "Section", value: interview.Section ?? "N/A")
                            detailRow(icon: "calendar", title: "Session", value: interview.Sess ?? "N/A")
                            detailRow(icon: "number", title: "Year", value: interview.Year ?? "N/A")
                            if let cgpa = interview.CGPA, cgpa != "N/A" {
                                detailRow(icon: "star.fill", title: "CGPA", value: cgpa, isHighlighted: true)
                            }
                        }
                    }

                    // Skills
                    if let skills = interview.Skills, !skills.isEmpty {
                        infoCard(title: "Skills") {
                            VStack(spacing: 8) {
                                ForEach(skills) { skill in
                                    HStack {
                                        Text(skill.skill_name ?? "")
                                            .font(.system(size: 14))
                                        Spacer()
                                        Text(skill.skill_level ?? "")
                                            .font(.system(size: 12, weight: .medium))
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 2)
                                            .background(Color.blue.opacity(0.1))
                                            .foregroundColor(.blue)
                                            .cornerRadius(4)
                                    }
                                }
                            }
                        }
                    }

                    // Technologies
                    if let technologies = interview.Technologies, !technologies.isEmpty {
                        infoCard(title: "Technologies") {
                            VStack(spacing: 8) {
                                ForEach(technologies) { tech in
                                    HStack {
                                        Text(tech.tech_name ?? "")
                                            .font(.system(size: 14))
                                        Spacer()
                                        Text(tech.tech_level ?? "")
                                            .font(.system(size: 12, weight: .medium))
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 2)
                                            .background(Color.green.opacity(0.1))
                                            .foregroundColor(.green)
                                            .cornerRadius(4)
                                    }
                                }
                            }
                        }
                    }
                    
                    // Action Buttons
                    let status = (interview.interview_status ?? "").lowercased()
                    
                    if status == "rejected" {
                        // Show only "Rejected" status
                        VStack(spacing: 12) {
                            Text("Student is Rejected")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.red)
                                .cornerRadius(10)
                        }
                        .padding(.top, 8)
                    } else if status == "scheduled" || status == "completed" {
                        VStack(spacing: 12) {
                            Button {
                                onReject?()
                            } label: {
                                Text("Reject")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(Color.red)
                                    .cornerRadius(10)
                            }
                            
                            Button {
                                onHire?()
                            } label: {
                                Text("Hire")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(Color.green)
                                    .cornerRadius(10)
                            }
                            
                            Button {
                                onReschedule?()
                            } label: {
                                Text("Reschedule")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(Color.orange)
                                    .cornerRadius(10)
                            }
                        }
                        .padding(.top, 8)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
            .navigationTitle("Interview Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }

    private func statusBadgeLarge(_ status: String) -> some View {
        let (text, color) = statusInfo(for: status)

        return Text(text)
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(color)
            .cornerRadius(8)
    }

    private func statusInfo(for status: String) -> (String, Color) {
        switch status.lowercased() {
        case "completed":
            return ("Completed", .green)
        case "scheduled":
            return ("Scheduled", .blue)
        case "cancelled":
            return ("Cancelled", .red)
        case "rescheduled":
            return ("Rescheduled", .orange)
        default:
            return (status.capitalized, .gray)
        }
    }

    private func infoCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.primary)

            content()
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }

    private func detailRow(icon: String, title: String, value: String, isHighlighted: Bool = false) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .frame(width: 24)

            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .frame(width: 80, alignment: .leading)

            Text(value)
                .font(.system(size: 14, weight: isHighlighted ? .bold : .regular))
                .foregroundColor(isHighlighted ? .blue : .primary)

            Spacer()
        }
    }

    private func formatInterviewDate(_ dateString: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")

        if let date = inputFormatter.date(from: dateString) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "MMM d, yyyy"
            return outputFormatter.string(from: date)
        }
        return dateString
    }

    private func formatTime(_ timeString: String) -> String {
        // Assuming time is in "HH:mm:ss" format
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "HH:mm:ss"
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")

        if let date = inputFormatter.date(from: timeString) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "hh:mm a"
            return outputFormatter.string(from: date)
        }
        return timeString
    }
}

// MARK: - Main View

struct CompanyScheduledInterviews: View {
    let companyId: Int
    let userId: Int
    let internshipId: Int
    let internshipTitle: String

    @Environment(\.dismiss) private var dismiss

    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var interviews: [ScheduledInterviewResponse] = []
    @State private var searchText = ""
    @State private var selectedFilter = "All"
    @State private var showingInterviewDetail = false
    @State private var selectedInterview: ScheduledInterviewResponse?
    
    // Action states
    @State private var showingRejectAlert = false
    @State private var showingHireAlert = false
    @State private var showingRescheduleSheet = false
    @State private var showingFeedbackSheet = false
    @State private var isHiring = false // true for hire, false for reject
    @State private var interviewToAction: ScheduledInterviewResponse?
    @State private var isProcessingAction = false
    @State private var actionMessage: String?
    @State private var showingActionAlert = false
    
    // Reschedule form
    @State private var rescheduleDate = Date()
    @State private var rescheduleTime = Date()
    @State private var rescheduleVenue = ""
    
    // Feedback form
    @State private var feedbackText = ""
    @State private var joiningDate: Date? = nil

    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"

    private let filterOptions = ["All", "Today", "Upcoming", "Completed", "Cancelled"]

    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerView

            // Search and Filter
            searchAndFilterView

            // Main Content
            if isLoading {
                loadingView
            } else if let errorMessage = errorMessage {
                errorView(errorMessage: errorMessage)
            } else if interviews.isEmpty {
                emptyView
            } else {
                // Interviews List
                interviewsListView
            }
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .task {
            await fetchScheduledInterviews()
        }
        .sheet(isPresented: $showingInterviewDetail) {
                if let interview = selectedInterview {
                    InterviewDetailView(
                        interview: interview,
                        onReject: {
                            interviewToAction = interview
                            showingRejectAlert = true
                        },
                        onHire: {
                            interviewToAction = interview
                            showingHireAlert = true
                        },
                        onReschedule: {
                            interviewToAction = interview
                            rescheduleDate = Date()
                            rescheduleTime = Date()
                            rescheduleVenue = interview.venue ?? ""
                            showingRescheduleSheet = true
                        }
                    )
                }
        }
        .sheet(isPresented: $showingRescheduleSheet) {
            rescheduleInterviewSheet
        }
        .alert("Reject Interview", isPresented: $showingRejectAlert) {
            Button("Cancel", role: .cancel) {
                interviewToAction = nil
            }
            Button("Reject", role: .destructive) {
                if interviewToAction != nil {
                    isHiring = false
                    feedbackText = ""
                    joiningDate = nil
                    showingFeedbackSheet = true
                }
            }
        } message: {
            Text("Are you sure you want to reject \(interviewToAction?.StudentName ?? "this student")? This action cannot be undone.")
        }
        .alert("Hire Student", isPresented: $showingHireAlert) {
            Button("Cancel", role: .cancel) {
                interviewToAction = nil
            }
            Button("Hire", role: .none) {
                if interviewToAction != nil {
                    isHiring = true
                    feedbackText = ""
                    joiningDate = Date() // Default to today
                    showingFeedbackSheet = true
                }
            }
        } message: {
            Text("Hire \(interviewToAction?.StudentName ?? "this student") for this position?")
        }
        .sheet(isPresented: $showingFeedbackSheet) {
            feedbackSheet
        }
        .alert("Message", isPresented: $showingActionAlert) {
            Button("OK") {
                actionMessage = nil
                interviewToAction = nil
            }
        } message: {
            Text(actionMessage ?? "")
        }
    }

    // MARK: - Header View

    private var headerView: some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .medium))
                        Text("Back")
                            .font(.system(size: 16))
                    }
                    .foregroundColor(.blue)
                }

                Spacer()

                VStack(spacing: 4) {
                    Text(internshipTitle)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(1)

                    Text("Scheduled Interviews")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }

                Spacer()

                // Empty space for alignment - using fixed width to match back button
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .medium))
                    Text("Back")
                        .font(.system(size: 16))
                }
                .opacity(0)
                .frame(width: 60)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Divider()
        }
        .background(Color.white)
    }

    // MARK: - Search and Filter View

    private var searchAndFilterView: some View {
        VStack(spacing: 12) {
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                    .font(.system(size: 14))

                TextField("Search by student name or reg no...", text: $searchText)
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
            .padding(.horizontal, 16)

            // Filter Chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(filterOptions, id: \.self) { option in
                        FilterChip(
                            title: option,
                            isSelected: selectedFilter == option,
                            action: { selectedFilter = option }
                        )
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 8)
        }
        .padding(.top, 12)
        .background(Color.white)
    }

    // MARK: - Loading View

    private var loadingView: some View {
        VStack {
            Spacer()
            ProgressView("Loading interviews...")
            Spacer()
        }
    }

    // MARK: - Error View

    private func errorView(errorMessage: String) -> some View {
        VStack {
            Spacer()
            VStack(spacing: 20) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 50))
                    .foregroundColor(.orange)

                VStack(spacing: 8) {
                    Text("Failed to load interviews")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)

                    Text(errorMessage)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }

                Button("Retry") {
                    Task {
                        await fetchScheduledInterviews()
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
            }
            .padding()
            Spacer()
        }
    }

    // MARK: - Empty View

    private var emptyView: some View {
        VStack {
            Spacer()
            VStack(spacing: 16) {
                Image(systemName: "calendar.badge.exclamationmark")
                    .font(.system(size: 50))
                    .foregroundColor(.gray)

                VStack(spacing: 8) {
                    Text("No scheduled interviews")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.primary)

                    Text("Schedule interviews for applicants to appear here")
                        .font(.system(size: 14))
                        .foregroundColor(.gray.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }

                Button("Refresh") {
                    Task {
                        await fetchScheduledInterviews()
                    }
                }
                .buttonStyle(.bordered)
                .tint(.blue)
            }
            .padding()
            Spacer()
        }
    }

    // MARK: - Interviews List View

    private var interviewsListView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredInterviews) { interview in
                    interviewCard(interview)
                        .padding(.horizontal, 16)
                }
            }
            .padding(.vertical, 16)
        }
    }

    private func interviewCard(_ interview: ScheduledInterviewResponse) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: {
                selectedInterview = interview
                showingInterviewDetail = true
            }) {
                HStack(alignment: .top, spacing: 12) {
                    // Interview Status Badge
                    statusBadge(interview.interview_status ?? "scheduled")

                    // Student Info
                    VStack(alignment: .leading, spacing: 4) {
                        Text(interview.StudentName ?? "Unknown Student")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.primary)

                        Text(interview.Reg_No ?? "")
                            .font(.system(size: 13))
                            .foregroundColor(.gray)

                        if let cgpa = interview.CGPA, cgpa != "N/A" {
                            Text("CGPA: \(cgpa)")
                                .font(.system(size: 12))
                                .foregroundColor(cgpaColor(cgpa))
                        }
                    }

                    Spacer()

                    // Chevron for details
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
            }
            .buttonStyle(PlainButtonStyle())

            Divider()

            // Interview Details
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "calendar")
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                    Text(formatInterviewDate(interview.scheduled_date ?? ""))
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }

                HStack {
                    Image(systemName: "clock")
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                    Text("\(formatTime(interview.start_time ?? "")) - \(formatTime(interview.end_time ?? ""))")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }

                HStack {
                    Image(systemName: "mappin.circle")
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                    Text(interview.venue ?? "Venue not specified")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                        .lineLimit(1)
                }

                HStack {
                    Image(systemName: "person.fill")
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                    Text("Interviewer: \(interview.interviewer_name ?? "Company HR")")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
            }
            
            // Action Buttons
            let status = (interview.interview_status ?? "").lowercased()
            
            if status == "rejected" {
                // Show only "Rejected" status badge
                Divider()
                HStack {
                    Spacer()
                    Text("Student is Rejected")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.red)
                        .cornerRadius(8)
                    Spacer()
                }
            } else if status == "selected" || status == "hired" {
                // Show hired status
                Divider()
                HStack {
                    Spacer()
                    Text("Student is Hired")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.green)
                        .cornerRadius(8)
                    Spacer()
                }
            } else if status == "scheduled" || status == "completed" {
                Divider()
                
                HStack(spacing: 8) {
                    Button {
                        interviewToAction = interview
                        showingRejectAlert = true
                    } label: {
                        Text("Reject")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(Color.red)
                            .cornerRadius(6)
                    }
                    .disabled(isProcessingAction)
                    
                    Button {
                        interviewToAction = interview
                        showingHireAlert = true
                    } label: {
                        Text("Hire")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(Color.green)
                            .cornerRadius(6)
                    }
                    .disabled(isProcessingAction)
                    
                    Button {
                        interviewToAction = interview
                        rescheduleDate = Date()
                        rescheduleTime = Date()
                        rescheduleVenue = interview.venue ?? ""
                        showingRescheduleSheet = true
                    } label: {
                        Text("Reschedule")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(Color.orange)
                            .cornerRadius(6)
                    }
                    .disabled(isProcessingAction)
                }
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }

    private func statusBadge(_ status: String) -> some View {
        let (text, color) = statusInfo(for: status)

        return Text(text)
            .font(.system(size: 10, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(color)
            .cornerRadius(4)
    }

    private func statusInfo(for status: String) -> (String, Color) {
        switch status.lowercased() {
        case "completed":
            return ("Completed", .green)
        case "scheduled":
            return ("Scheduled", .blue)
        case "cancelled":
            return ("Cancelled", .red)
        case "rescheduled":
            return ("Rescheduled", .orange)
        default:
            return (status.capitalized, .gray)
        }
    }

    // MARK: - Helper Methods

    private var filteredInterviews: [ScheduledInterviewResponse] {
        var filtered = interviews

        // Apply search filter
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            filtered = filtered.filter {
                ($0.StudentName?.lowercased().contains(query) ?? false) ||
                ($0.Reg_No?.lowercased().contains(query) ?? false) ||
                ($0.s_email?.lowercased().contains(query) ?? false)
            }
        }

        // Apply status filter
        if selectedFilter != "All" {
            let statusMap: [String: String] = [
                "Today": "scheduled",
                "Upcoming": "scheduled",
                "Completed": "completed",
                "Cancelled": "cancelled"
            ]

            if let targetStatus = statusMap[selectedFilter] {
                filtered = filtered.filter { ($0.interview_status ?? "").lowercased() == targetStatus }
            }
        }

        return filtered
    }

    private func cgpaColor(_ cgpa: String) -> Color {
        if let value = Double(cgpa) {
            if value >= 3.5 { return .green }
            if value >= 3.0 { return .blue }
            if value >= 2.5 { return .orange }
            return .red
        }
        return .gray
    }

    private func formatInterviewDate(_ dateString: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")

        if let date = inputFormatter.date(from: dateString) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "MMM d, yyyy"
            return outputFormatter.string(from: date)
        }
        return dateString
    }

    private func formatTime(_ timeString: String) -> String {
        // Assuming time is in "HH:mm:ss" format
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "HH:mm:ss"
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")

        if let date = inputFormatter.date(from: timeString) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "hh:mm a"
            return outputFormatter.string(from: date)
        }
        return timeString
    }

    // MARK: - Feedback Sheet
    
    private var feedbackSheet: some View {
        NavigationView {
            Form {
                Section(header: Text(isHiring ? "Hire Feedback" : "Rejection Feedback")) {
                    TextEditor(text: $feedbackText)
                        .frame(minHeight: 100)
                        .overlay(
                            Group {
                                if feedbackText.isEmpty {
                                    Text("Enter feedback for the student...")
                                        .foregroundColor(.gray.opacity(0.5))
                                        .padding(.horizontal, 4)
                                        .padding(.vertical, 8)
                                        .allowsHitTesting(false)
                                }
                            },
                            alignment: .topLeading
                        )
                }
                
                if isHiring {
                    Section(header: Text("Joining Date (Optional)")) {
                        DatePicker("Joining Date", selection: Binding(
                            get: { joiningDate ?? Date() },
                            set: { joiningDate = $0 }
                        ), displayedComponents: .date)
                        .datePickerStyle(.compact)
                        
                        Button("Clear Date") {
                            joiningDate = nil
                        }
                        .font(.system(size: 14))
                        .foregroundColor(.red)
                    }
                }
                
                Section {
                    Button {
                        if let interview = interviewToAction {
                            Task {
                                if isHiring {
                                    await submitInterviewFeedback(interviewId: interview.interview_id, isHired: true)
                                } else {
                                    await submitInterviewFeedback(interviewId: interview.interview_id, isHired: false)
                                }
                            }
                        }
                    } label: {
                        HStack {
                            Spacer()
                            if isProcessingAction {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text(isHiring ? "Submit & Hire" : "Submit & Reject")
                                    .fontWeight(.semibold)
                            }
                            Spacer()
                        }
                    }
                    .foregroundColor(.white)
                    .listRowBackground(isHiring ? Color.green : Color.red)
                    .disabled(isProcessingAction)
                }
            }
            .navigationTitle(isHiring ? "Hire Student" : "Reject Student")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        showingFeedbackSheet = false
                        interviewToAction = nil
                        feedbackText = ""
                        joiningDate = nil
                    }
                }
            }
        }
    }
    
    // MARK: - Reschedule Sheet
    
    private var rescheduleInterviewSheet: some View {
        NavigationView {
            Form {
                Section(header: Text("New Interview Date")) {
                    DatePicker("Date", selection: $rescheduleDate, displayedComponents: .date)
                }
                
                Section(header: Text("New Interview Time")) {
                    DatePicker("Time", selection: $rescheduleTime, displayedComponents: .hourAndMinute)
                }
                
                Section(header: Text("Venue")) {
                    TextField("Enter venue", text: $rescheduleVenue)
                        .autocapitalization(.sentences)
                }
                
                Section {
                    Button {
                        if let interview = interviewToAction {
                            Task {
                                await rescheduleInterview(interviewId: interview.interview_id)
                            }
                        }
                    } label: {
                        HStack {
                            Spacer()
                            if isProcessingAction {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Reschedule Interview")
                                    .fontWeight(.semibold)
                            }
                            Spacer()
                        }
                    }
                    .foregroundColor(.white)
                    .listRowBackground(Color.orange)
                    .disabled(rescheduleVenue.isEmpty || isProcessingAction)
                }
            }
            .navigationTitle("Reschedule Interview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        showingRescheduleSheet = false
                        interviewToAction = nil
                    }
                }
            }
        }
    }
    
    // MARK: - API Functions
    
    // Reject is now handled by submitInterviewFeedback with isHired = false
    // This function is kept for backward compatibility but redirects to feedback
    @MainActor
    private func rejectInterview(interviewId: Int) async {
        // This is now handled by the feedback sheet
        // The reject button opens the feedback sheet instead
    }
    
    @MainActor
    private func submitInterviewFeedback(interviewId: Int, isHired: Bool) async {
        isProcessingAction = true
        defer { 
            isProcessingAction = false
            if !isProcessingAction {
                showingFeedbackSheet = false
            }
        }
        
        guard let url = URL(string: "\(apiBase)/api/company/interview/feedback") else {
            actionMessage = "Invalid URL"
            showingActionAlert = true
            return
        }
        
        struct HireFeedbackDTO: Codable {
            let InterviewId: Int
            let IsHired: Bool
            let Feedback: String?
            let JoiningDate: String? // Format: "yyyy-MM-dd"
        }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        let body = HireFeedbackDTO(
            InterviewId: interviewId,
            IsHired: isHired,
            Feedback: feedbackText.isEmpty ? nil : feedbackText,
            JoiningDate: isHired && joiningDate != nil ? dateFormatter.string(from: joiningDate!) : nil
        )
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(body)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                if (200...299).contains(httpResponse.statusCode) {
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let message = json["message"] as? String {
                        actionMessage = message
                    } else {
                        actionMessage = isHired 
                            ? "Student marked as Hired. Joining date set successfully."
                            : "Student marked as Not Hired."
                    }
                    showingActionAlert = true
                    feedbackText = ""
                    joiningDate = nil
                    interviewToAction = nil
                    await fetchScheduledInterviews()
                } else {
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let message = json["Message"] as? String ?? json["message"] as? String {
                        actionMessage = message
                    } else {
                        actionMessage = isHired 
                            ? "Failed to hire student"
                            : "Failed to reject student"
                    }
                    showingActionAlert = true
                }
            }
        } catch {
            actionMessage = "Error: \(error.localizedDescription)"
            showingActionAlert = true
        }
    }
    
    @MainActor
    private func fetchApplicationId(regNo: String, jobinternId: Int) async -> Int? {
        guard let url = URL(string: "\(apiBase)/api/company/internship/applicants/\(jobinternId)") else {
            print("❌ Invalid URL for fetching applicants")
            return nil
        }
        
        print("🔍 Fetching application ID for Reg_No: \(regNo), JobInternId: \(jobinternId)")
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            if let httpResponse = response as? HTTPURLResponse {
                print("📥 Response status: \(httpResponse.statusCode)")
                
                if !(200...299).contains(httpResponse.statusCode) {
                    print("❌ HTTP Error: \(httpResponse.statusCode)")
                    if let responseString = String(data: data, encoding: .utf8) {
                        print("Response: \(responseString)")
                    }
                    return nil
                }
            }
            
            // Try to decode as array of ApplicantsResponse
            if let jsonArray = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
                print("📋 Found \(jsonArray.count) applicants")
                
                for (index, applicant) in jsonArray.enumerated() {
                    if let regNoFromApi = applicant["Reg_No"] as? String {
                        print("  [\(index)] Reg_No: \(regNoFromApi)")
                        
                        if regNoFromApi == regNo {
                            // Try different possible field names for app_id
                            if let appId = applicant["app_id"] as? Int {
                                print("✅ Found app_id: \(appId)")
                                return appId
                            } else if let appId = applicant["AppId"] as? Int {
                                print("✅ Found AppId: \(appId)")
                                return appId
                            } else if let appId = applicant["application_id"] as? Int {
                                print("✅ Found application_id: \(appId)")
                                return appId
                            } else {
                                print("⚠️ Found matching Reg_No but no app_id field")
                                // Print all keys to help debug
                                print("Available keys: \(applicant.keys.joined(separator: ", "))")
                            }
                        }
                    }
                }
                } else {
                    // Try decoding using helper struct
                    let decoder = JSONDecoder()
                    if let applicantsArray = try? decoder.decode([ApplicantForAppId].self, from: data) {
                        print("📋 Decoded \(applicantsArray.count) applicants using Codable")
                        
                        for applicant in applicantsArray {
                            if let regNoFromApi = applicant.Reg_No, regNoFromApi == regNo {
                                if let appId = applicant.app_id ?? applicant.AppId ?? applicant.application_id {
                                    print("✅ Found app_id: \(appId)")
                                    return appId
                                }
                            }
                        }
                    } else {
                        print("⚠️ Could not decode response as array")
                        if let responseString = String(data: data, encoding: .utf8) {
                            print("Response: \(responseString.prefix(500))")
                        }
                    }
                }
        } catch {
            print("❌ Error fetching application ID: \(error.localizedDescription)")
        }
        
        print("❌ Could not find app_id for Reg_No: \(regNo)")
        return nil
    }
    
    @MainActor
    private func rescheduleInterview(interviewId: Int) async {
        isProcessingAction = true
        defer { isProcessingAction = false }
        
        guard let interview = interviewToAction else {
            actionMessage = "Interview not found"
            showingActionAlert = true
            return
        }
        
        guard let url = URL(string: "\(apiBase)/api/company/interview/update") else {
            actionMessage = "Invalid URL"
            showingActionAlert = true
            return
        }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm:ss"
        timeFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        // Combine date and time for scheduled_date
        let calendar = Calendar.current
        let dateComponents = calendar.dateComponents([.year, .month, .day], from: rescheduleDate)
        let timeComponents = calendar.dateComponents([.hour, .minute], from: rescheduleTime)
        
        var combinedComponents = DateComponents()
        combinedComponents.year = dateComponents.year
        combinedComponents.month = dateComponents.month
        combinedComponents.day = dateComponents.day
        combinedComponents.hour = timeComponents.hour
        combinedComponents.minute = timeComponents.minute
        combinedComponents.second = 0
        
        guard let combinedDate = calendar.date(from: combinedComponents) else {
            actionMessage = "Invalid date/time combination"
            showingActionAlert = true
            return
        }
        
        // Calculate end time (assuming 1 hour duration, adjust as needed)
        let endTime = calendar.date(byAdding: .hour, value: 1, to: combinedDate) ?? combinedDate
        
        struct InterviewUpdateRequest: Codable {
            let interview_id: Int
            let scheduled_date: String
            let start_time: String
            let end_time: String
            let mode: String?
            let venue: String
            let room_no: String?
            let interviewer_name: String?
        }
        
        let body = InterviewUpdateRequest(
            interview_id: interviewId,
            scheduled_date: dateFormatter.string(from: combinedDate),
            start_time: timeFormatter.string(from: rescheduleTime),
            end_time: timeFormatter.string(from: endTime),
            mode: interview.mode,
            venue: rescheduleVenue,
            room_no: interview.room_no,
            interviewer_name: interview.interviewer_name
        )
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "PUT"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(body)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                if (200...299).contains(httpResponse.statusCode) {
                    actionMessage = "Interview rescheduled successfully"
                    showingActionAlert = true
                    showingRescheduleSheet = false
                    await fetchScheduledInterviews()
                } else {
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let message = json["Message"] as? String ?? json["message"] as? String {
                        actionMessage = message
                    } else {
                        actionMessage = "Failed to reschedule interview"
                    }
                    showingActionAlert = true
                }
            }
        } catch {
            actionMessage = "Error: \(error.localizedDescription)"
            showingActionAlert = true
        }
    }

    // MARK: - API Call

    @MainActor
    private func fetchScheduledInterviews() async {
        isLoading = true
        errorMessage = nil

        defer { isLoading = false }

        // Note: Your API endpoint is /api/company/interviews/scheduled/{companyId}
        // But it filters by interview_status == "completed"
        // You might need to adjust this or create a new endpoint
        guard let url = URL(string: "\(apiBase)/api/company/interviews/scheduled/\(companyId)") else {
            errorMessage = "Invalid URL"
            return
        }

        print("Fetching scheduled interviews from: \(url.absoluteString)")

        do {
            let (data, response) = try await URLSession.shared.data(from: url)

            if let httpResponse = response as? HTTPURLResponse {
                print("Response status: \(httpResponse.statusCode)")

                if !(200...299).contains(httpResponse.statusCode) {
                    // Try to extract error message from response
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let message = json["Message"] as? String ?? json["message"] as? String {
                        errorMessage = "Server error: \(httpResponse.statusCode) - \(message)"
                    } else {
                        errorMessage = "Server error: \(httpResponse.statusCode)"
                    }
                    return
                }
            }

            // Print raw response for debugging
            if let responseString = String(data: data, encoding: .utf8) {
                print("=== API RESPONSE ===")
                print(responseString)
                print("=== END RESPONSE ===")
            }

            // Decode the response
            let decoder = JSONDecoder()
            let interviewsArray = try decoder.decode([ScheduledInterviewResponse].self, from: data)

            // Filter by internship ID if needed
            interviews = interviewsArray.filter { $0.ref_id == internshipId }
            print("Successfully loaded \(interviews.count) interviews for internship \(internshipId)")

        } catch {
            print("Fetch error: \(error)")
            errorMessage = "Failed to load interviews: \(error.localizedDescription)"
        }
    }
}

// MARK: - Parent View Example with Navigation

struct ParentView: View {
    // These values should come from your data model
    let companyId = 1
    let userId = 1
    let internshipId = 123
    let internshipTitle = "AI Engineer Internship"
    
    var body: some View {
        NavigationView {
            VStack {
                // ... other content
                
                NavigationLink(destination: CompanyScheduledInterviews(
                    companyId: companyId,
                    userId: userId,
                    internshipId: internshipId,
                    internshipTitle: internshipTitle
                )) {
                    Text("View Scheduled")
                        .padding()
                }
                .buttonStyle(CompanySecondaryDisabledButtonStyle())
                
                // ... other content
            }
            .navigationTitle("My View")
        }
    }
}

// MARK: - Button Style (Assuming you have this defined somewhere)
//
//struct CompanySecondaryDisabledButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .padding(.horizontal, 16)
//            .padding(.vertical, 10)
//            .background(Color.blue.opacity(0.1))
//            .foregroundColor(.blue)
//            .font(.system(size: 14, weight: .medium))
//            .cornerRadius(8)
//            .opacity(configuration.isPressed ? 0.7 : 1.0)
//    }
//}
//
//// MARK: - Preview
//
struct CompanyScheduledInterviews_Previews: PreviewProvider {
    static var previews: some View {
        CompanyScheduledInterviews(
            companyId: 1,
            userId: 1,
            internshipId: 123,
            internshipTitle: "AI Engineer Internship"
        )
    }
}
