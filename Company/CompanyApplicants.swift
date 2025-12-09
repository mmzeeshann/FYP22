//import SwiftUI
//
//// MARK: - API Models for Applicants
//
//struct ApplicantsResponse: Codable {
//    let message: String?
//    let Reg_No: String?
//    let FullName: String?
//    let s_email: String?
//    let Sex: String?
//    let Degree_Received: String?
//    let Section: String?
//    let DOMICILE: String?
//    let s_profilepic: String?
//    let Year: String? // Changed from Int? to String?
//    let Sess: String?
//    let Semester_no: String?
//    let apply_date: String?
//    let CGPA: String?
//}
//
//struct StudentPortfolioResponse: Codable {
//    let Reg_No: String
//    let FullName: String
//    let s_email: String
//    let Sex: String?
//    let DOMICILE: String?
//    let Degree_Received: String?
//    let Section: String?
//    let Year: String? // Changed from Int? to String?
//    let Sess: String?
//    let Semester_no: String?
//    let s_profilepic: String?
//    let CGPA: String?
//    let Projects: [StudentProject]?
//    let Skills: [StudentSkill]?
//    let Technologies: [StudentTechnology]?
//}
//
//struct StudentProject: Codable, Identifiable {
//    var id = UUID()
//
//    let p_title: String?
//    let p_description: String?
//
//    private enum CodingKeys: String, CodingKey {
//        case p_title, p_description
//    }
//}
//
//struct StudentSkill: Codable, Identifiable {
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
//struct StudentTechnology: Codable, Identifiable {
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
//struct InterviewRequest: Codable {
//    let JobInternshipId: Int
//    let RegNo: String
//    let CompanyId: Int
//    let Date: String
//    let StartTime: String
//    let Venue: String
//}
//
//struct BulkInterviewRequest: Codable {
//    let JobInternshipId: Int
//    let CompanyId: Int
//    let Date: String
//    let StartTime: String
//    let Venue: String
//    let ShortlistCount: Int?
//    let IntervalMinutes: Int?
//}
//
//// MARK: - Helper Functions
//
//private func getInitials(from name: String) -> String {
//    let components = name.split(separator: " ").prefix(2)
//    let initials = components.compactMap { $0.first }.map { String($0) }
//    return initials.joined().uppercased()
//}
//
//// MARK: - Main View
//
//struct CompanyApplicants: View {
//    let companyId: Int
//    let userId: Int
//    let internshipId: Int
//    let internshipTitle: String
//
//    @State private var isLoading = true
//    @State private var errorMessage: String?
//    @State private var applicants: [ApplicantsResponse] = []
//    @State private var searchText = ""
//    @State private var selectedSort = "CGPA"
//    @State private var selectedFilter = "All"
//
//    @State private var showingPortfolio = false
//    @State private var selectedStudent: ApplicantsResponse?
//    @State private var studentPortfolio: StudentPortfolioResponse?
//
//    @State private var showingInterviewSheet = false
//    @State private var showingBulkInterviewSheet = false
//    @State private var interviewDate = Date()
//    @State private var interviewTime = Date()
//    @State private var interviewVenue = ""
//    @State private var isSchedulingInterview = false
//
//    @State private var bulkShortlistCount = 20
//    @State private var bulkIntervalMinutes = 15
//
//    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
//
//    private let sortOptions = ["CGPA", "Name", "Recent"]
//    private let filterOptions = ["All", "Pending", "Selected", "Rejected"]
//
//    var body: some View {
//        NavigationView {
//            VStack(spacing: 0) {
//                // Header
//                headerView
//
//                // Stats and Filters
//                statsAndFilterView
//
//                // Main Content
//                if isLoading {
//                    loadingView
//                } else if let errorMessage = errorMessage {
//                    errorView(errorMessage: errorMessage)
//                } else if applicants.isEmpty {
//                    emptyView
//                } else {
//                    // Applicants List
//                    applicantsListView
//                }
//            }
//            .background(Color(.systemGroupedBackground).ignoresSafeArea())
//            .navigationBarHidden(true)
//            .task {
//                await fetchApplicants()
//            }
//            .sheet(isPresented: $showingPortfolio) {
//                if let portfolio = studentPortfolio {
//                    StudentPortfolioView(portfolio: portfolio)
//                }
//            }
//            .sheet(isPresented: $showingInterviewSheet) {
//                interviewSchedulingSheet
//            }
//            .sheet(isPresented: $showingBulkInterviewSheet) {
//                bulkInterviewSchedulingSheet
//            }
//            .alert("Success", isPresented: .constant(false)) {
//                // Will be used for success messages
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
//                    Text("Applicants")
//                        .font(.system(size: 12))
//                        .foregroundColor(.gray)
//                }
//
//                Spacer()
//
//                Button(action: {
//                    showingBulkInterviewSheet = true
//                }) {
//                    Image(systemName: "calendar.badge.plus")
//                        .font(.system(size: 18))
//                        .foregroundColor(.blue)
//                }
//                .disabled(applicants.isEmpty)
//            }
//            .padding(.horizontal, 16)
//            .padding(.vertical, 12)
//
//            Divider()
//        }
//        .background(Color.white)
//    }
//
//    // MARK: - Stats and Filter View
//
//    private var statsAndFilterView: some View {
//        VStack(spacing: 12) {
//            // Stats
//            HStack {
//                statCard(title: "Total", value: "\(applicants.count)")
//                statCard(title: "CGPA ≥ 3.0", value: "\(applicantsWithGoodCGPA)")
//                statCard(title: "Males", value: "\(maleApplicants)")
//                statCard(title: "Females", value: "\(femaleApplicants)")
//            }
//            .padding(.horizontal, 16)
//
//            // Search and Filter
//            HStack(spacing: 12) {
//                // Search Bar
//                HStack {
//                    Image(systemName: "magnifyingglass")
//                        .foregroundColor(.gray)
//                        .font(.system(size: 14))
//
//                    TextField("Search by name or reg no...", text: $searchText)
//                        .font(.system(size: 14))
//                        .textFieldStyle(PlainTextFieldStyle())
//
//                    if !searchText.isEmpty {
//                        Button(action: { searchText = "" }) {
//                            Image(systemName: "xmark.circle.fill")
//                                .foregroundColor(.gray)
//                                .font(.system(size: 14))
//                        }
//                    }
//                }
//                .padding(.horizontal, 12)
//                .frame(height: 36)
//                .background(Color.white)
//                .cornerRadius(8)
//
//                // Filter Menu
//                Menu {
//                    ForEach(sortOptions, id: \.self) { option in
//                        Button(option) {
//                            selectedSort = option
//                            sortApplicants()
//                        }
//                    }
//                } label: {
//                    HStack {
//                        Image(systemName: "arrow.up.arrow.down")
//                            .font(.system(size: 12))
//                        Text(selectedSort)
//                            .font(.system(size: 12, weight: .medium))
//                    }
//                    .foregroundColor(.blue)
//                    .padding(.horizontal, 12)
//                    .padding(.vertical, 6)
//                    .background(Color.blue.opacity(0.1))
//                    .cornerRadius(6)
//                }
//            }
//            .padding(.horizontal, 16)
//            .padding(.bottom, 8)
//        }
//        .padding(.top, 8)
//        .background(Color.white)
//    }
//
//    // MARK: - Loading View
//
//    private var loadingView: some View {
//        VStack {
//            Spacer()
//            ProgressView("Loading applicants...")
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
//                    Text("Failed to load applicants")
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
//                VStack(spacing: 12) {
//                    Button("Retry") {
//                        Task {
//                            await fetchApplicants()
//                        }
//                    }
//                    .buttonStyle(.borderedProminent)
//                    .tint(.blue)
//
//                    Button("Debug API Response") {
//                        Task {
//                            await debugAPIResponse()
//                        }
//                    }
//                    .buttonStyle(.bordered)
//                    .tint(.gray)
//                    .font(.system(size: 12))
//                }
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
//                Image(systemName: "person.3")
//                    .font(.system(size: 50))
//                    .foregroundColor(.gray)
//
//                VStack(spacing: 8) {
//                    Text("No applicants yet")
//                        .font(.system(size: 18, weight: .medium))
//                        .foregroundColor(.primary)
//
//                    Text("Students who apply will appear here")
//                        .font(.system(size: 14))
//                        .foregroundColor(.gray.opacity(0.8))
//                        .multilineTextAlignment(.center)
//                        .padding(.horizontal, 24)
//                }
//
//                Button("Refresh") {
//                    Task {
//                        await fetchApplicants()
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
//    private func statCard(title: String, value: String) -> some View {
//        VStack(spacing: 4) {
//            Text(value)
//                .font(.system(size: 18, weight: .bold))
//                .foregroundColor(.blue)
//            Text(title)
//                .font(.system(size: 11))
//                .foregroundColor(.gray)
//        }
//        .frame(maxWidth: .infinity)
//        .padding(.vertical, 8)
//        .background(Color.blue.opacity(0.05))
//        .cornerRadius(8)
//    }
//
//    // MARK: - Applicants List View
//
//    private var applicantsListView: some View {
//        ScrollView {
//            LazyVStack(spacing: 12) {
//                ForEach(filteredApplicants.indices, id: \.self) { index in
//                    let applicant = filteredApplicants[index]
//                    applicantCard(applicant, index: index + 1)
//                        .padding(.horizontal, 16)
//                }
//            }
//            .padding(.vertical, 16)
//        }
//    }
//
//    private func applicantCard(_ applicant: ApplicantsResponse, index: Int) -> some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack(alignment: .top, spacing: 12) {
//                // Rank
//                Text("\(index)")
//                    .font(.system(size: 14, weight: .bold))
//                    .foregroundColor(.white)
//                    .frame(width: 24, height: 24)
//                    .background(index <= 3 ? Color.blue : Color.gray)
//                    .clipShape(Circle())
//
//                // Profile Image
//                profileImageView(applicant: applicant)
//                    .frame(width: 50, height: 50)
//
//                // Student Info
//                VStack(alignment: .leading, spacing: 4) {
//                    Text(applicant.FullName ?? "Unknown")
//                        .font(.system(size: 15, weight: .semibold))
//                        .foregroundColor(.primary)
//
//                    Text(applicant.Reg_No ?? "")
//                        .font(.system(size: 13))
//                        .foregroundColor(.gray)
//
//                    HStack {
//                        if let cgpa = applicant.CGPA, cgpa != "CGPA not found" {
//                            Text("CGPA: \(cgpa)")
//                                .font(.system(size: 12))
//                                .foregroundColor(cgpaColor(cgpa))
//                        }
//
//                        if let section = applicant.Section {
//                            Text("• \(section)")
//                                .font(.system(size: 12))
//                                .foregroundColor(.gray)
//                        }
//                    }
//                }
//
//                Spacer()
//
//                // Actions
//                VStack(spacing: 8) {
//                    Button(action: {
//                        selectedStudent = applicant
//                        Task {
//                            await fetchStudentPortfolio(regNo: applicant.Reg_No ?? "")
//                        }
//                    }) {
//                        Text("Profile")
//                            .font(.system(size: 12, weight: .medium))
//                            .foregroundColor(.white)
//                            .padding(.horizontal, 12)
//                            .padding(.vertical, 4)
//                            .background(Color.blue)
//                            .cornerRadius(4)
//                    }
//
//                    Button(action: {
//                        selectedStudent = applicant
//                        showingInterviewSheet = true
//                    }) {
//                        Text("Schedule")
//                            .font(.system(size: 12, weight: .medium))
//                            .foregroundColor(.white)
//                            .padding(.horizontal, 12)
//                            .padding(.vertical, 4)
//                            .background(Color.green)
//                            .cornerRadius(4)
//                    }
//                }
//            }
//
//            Divider()
//
//            // Additional Info
//            HStack {
//                VStack(alignment: .leading, spacing: 4) {
//                    if let email = applicant.s_email {
//                        HStack {
//                            Image(systemName: "envelope")
//                                .font(.system(size: 11))
//                                .foregroundColor(.gray)
//                            Text(email)
//                                .font(.system(size: 12))
//                                .foregroundColor(.gray)
//                        }
//                    }
//
//                    if let domicile = applicant.DOMICILE {
//                        HStack {
//                            Image(systemName: "location")
//                                .font(.system(size: 11))
//                                .foregroundColor(.gray)
//                            Text(domicile)
//                                .font(.system(size: 12))
//                                .foregroundColor(.gray)
//                        }
//                    }
//                }
//
//                Spacer()
//
//                if let applyDate = applicant.apply_date {
//                    Text("Applied: \(formatDate(applyDate))")
//                        .font(.system(size: 11))
//                        .foregroundColor(.gray)
//                }
//            }
//        }
//        .padding(12)
//        .background(Color.white)
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    private func profileImageView(applicant: ApplicantsResponse) -> some View {
//        Group {
//            if let profilePicPath = applicant.s_profilepic,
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
//                        placeholderProfileImage(applicant: applicant)
//                    @unknown default:
//                        placeholderProfileImage(applicant: applicant)
//                    }
//                }
//            } else {
//                placeholderProfileImage(applicant: applicant)
//            }
//        }
//    }
//
//    private func placeholderProfileImage(applicant: ApplicantsResponse) -> some View {
//        Circle()
//            .fill(Color.blue.opacity(0.2))
//            .overlay(
//                Text(getInitials(from: applicant.FullName ?? "?"))
//                    .font(.system(size: 14, weight: .bold))
//                    .foregroundColor(.blue)
//            )
//            .frame(width: 50, height: 50)
//    }
//
//    // MARK: - Interview Scheduling Sheet
//
//    private var interviewSchedulingSheet: some View {
//        NavigationView {
//            Form {
//                Section(header: Text("Student Information")) {
//                    if let student = selectedStudent {
//                        HStack {
//                            Text("Name:")
//                                .foregroundColor(.gray)
//                            Spacer()
//                            Text(student.FullName ?? "")
//                                .fontWeight(.medium)
//                        }
//
//                        HStack {
//                            Text("Reg No:")
//                                .foregroundColor(.gray)
//                            Spacer()
//                            Text(student.Reg_No ?? "")
//                                .fontWeight(.medium)
//                        }
//                    }
//                }
//
//                Section(header: Text("Interview Details")) {
//                    DatePicker("Date", selection: $interviewDate, in: Date()..., displayedComponents: .date)
//
//                    DatePicker("Time", selection: $interviewTime, displayedComponents: .hourAndMinute)
//
//                    TextField("Venue (e.g., Office, Room #)", text: $interviewVenue)
//                        .autocapitalization(.sentences)
//                }
//
//                Section {
//                    Button(action: {
//                        Task {
//                            await scheduleInterview()
//                        }
//                    }) {
//                        HStack {
//                            Spacer()
//                            if isSchedulingInterview {
//                                ProgressView()
//                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
//                            } else {
//                                Text("Schedule Interview")
//                                    .fontWeight(.semibold)
//                            }
//                            Spacer()
//                        }
//                    }
//                    .foregroundColor(.white)
//                    .listRowBackground(Color.blue)
//                    .disabled(interviewVenue.isEmpty || isSchedulingInterview)
//                }
//            }
//            .navigationTitle("Schedule Interview")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarLeading) {
//                    Button("Cancel") {
//                        showingInterviewSheet = false
//                    }
//                }
//            }
//        }
//    }
//
//    private var bulkInterviewSchedulingSheet: some View {
//        NavigationView {
//            Form {
//                Section(header: Text("Interview Details")) {
//                    DatePicker("Date", selection: $interviewDate, in: Date()..., displayedComponents: .date)
//
//                    DatePicker("Start Time", selection: $interviewTime, displayedComponents: .hourAndMinute)
//
//                    TextField("Venue (e.g., Office, Room #)", text: $interviewVenue)
//                        .autocapitalization(.sentences)
//                }
//
//                Section(header: Text("Bulk Settings")) {
//                    Stepper(value: $bulkShortlistCount, in: 5...50, step: 5) {
//                        HStack {
//                            Text("Shortlist Count:")
//                                .foregroundColor(.gray)
//                            Spacer()
//                            Text("\(bulkShortlistCount) students")
//                                .fontWeight(.medium)
//                        }
//                    }
//
//                    Stepper(value: $bulkIntervalMinutes, in: 10...30, step: 5) {
//                        HStack {
//                            Text("Interval:")
//                                .foregroundColor(.gray)
//                            Spacer()
//                            Text("\(bulkIntervalMinutes) minutes")
//                                .fontWeight(.medium)
//                        }
//                    }
//
//                    Text("Top \(bulkShortlistCount) students by CGPA will be scheduled with \(bulkIntervalMinutes) minute intervals.")
//                        .font(.system(size: 12))
//                        .foregroundColor(.gray)
//                }
//
//                Section {
//                    Button(action: {
//                        Task {
//                            await scheduleBulkInterview()
//                        }
//                    }) {
//                        HStack {
//                            Spacer()
//                            if isSchedulingInterview {
//                                ProgressView()
//                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
//                            } else {
//                                Text("Schedule Bulk Interviews")
//                                    .fontWeight(.semibold)
//                            }
//                            Spacer()
//                        }
//                    }
//                    .foregroundColor(.white)
//                    .listRowBackground(Color.green)
//                    .disabled(interviewVenue.isEmpty || isSchedulingInterview)
//                }
//            }
//            .navigationTitle("Bulk Schedule")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarLeading) {
//                    Button("Cancel") {
//                        showingBulkInterviewSheet = false
//                    }
//                }
//            }
//        }
//    }
//
//    // MARK: - Student Portfolio View
//
//    struct StudentPortfolioView: View {
//        let portfolio: StudentPortfolioResponse
//
//        // Helper to clean Year string
//        private var cleanedYear: String {
//            guard let year = portfolio.Year?.trimmingCharacters(in: .whitespaces),
//                  !year.isEmpty else {
//                return "N/A"
//            }
//            return year
//        }
//
//        var body: some View {
//            NavigationView {
//                ScrollView {
//                    VStack(spacing: 16) {
//                        // Header
//                        VStack(spacing: 12) {
//                            if let profilePic = portfolio.s_profilepic,
//                               !profilePic.isEmpty,
//                               let url = URL(string: "http://10.211.55.6/ILOMSAppWebApi" + profilePic) {
//                                AsyncImage(url: url) { phase in
//                                    switch phase {
//                                    case .empty:
//                                        ProgressView()
//                                            .frame(width: 80, height: 80)
//                                    case .success(let image):
//                                        image
//                                            .resizable()
//                                            .scaledToFill()
//                                            .frame(width: 80, height: 80)
//                                            .clipShape(Circle())
//                                    case .failure:
//                                        placeholderImage
//                                    @unknown default:
//                                        placeholderImage
//                                    }
//                                }
//                            } else {
//                                placeholderImage
//                            }
//
//                            Text(portfolio.FullName)
//                                .font(.system(size: 20, weight: .bold))
//
//                            Text(portfolio.Reg_No)
//                                .font(.system(size: 14))
//                                .foregroundColor(.gray)
//                        }
//                        .padding(.top, 20)
//
//                        // Personal Info
//                        infoCard(title: "Personal Information") {
//                            VStack(spacing: 8) {
//                                infoRow(title: "Email", value: portfolio.s_email)
//                                infoRow(title: "Gender", value: portfolio.Sex)
//                                infoRow(title: "Domicile", value: portfolio.DOMICILE)
//                                infoRow(title: "Degree", value: portfolio.Degree_Received?.trimmingCharacters(in: .whitespaces))
//                                infoRow(title: "Section", value: portfolio.Section)
//                                infoRow(title: "Year", value: cleanedYear)
//                                infoRow(title: "Session", value: portfolio.Sess)
//                                infoRow(title: "Semester", value: portfolio.Semester_no)
//                                infoRow(title: "CGPA", value: portfolio.CGPA, isHighlighted: true)
//                            }
//                        }
//
//                        // Skills
//                        if let skills = portfolio.Skills, !skills.isEmpty {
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
//                        if let technologies = portfolio.Technologies, !technologies.isEmpty {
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
//
//                        // Projects
//                        if let projects = portfolio.Projects, !projects.isEmpty {
//                            infoCard(title: "Projects") {
//                                VStack(spacing: 12) {
//                                    ForEach(projects) { project in
//                                        VStack(alignment: .leading, spacing: 4) {
//                                            Text(project.p_title ?? "")
//                                                .font(.system(size: 14, weight: .semibold))
//                                            Text(project.p_description ?? "")
//                                                .font(.system(size: 13))
//                                                .foregroundColor(.gray)
//                                        }
//                                        .frame(maxWidth: .infinity, alignment: .leading)
//                                    }
//                                }
//                            }
//                        }
//                    }
//                    .padding(.horizontal, 16)
//                    .padding(.bottom, 20)
//                }
//                .navigationTitle("Student Portfolio")
//                .navigationBarTitleDisplayMode(.inline)
//                .toolbar {
//                    ToolbarItem(placement: .navigationBarTrailing) {
//                        Button("Close") {
//                            // Dismiss action will be handled by parent
//                        }
//                    }
//                }
//            }
//        }
//
//        private var placeholderImage: some View {
//            Circle()
//                .fill(Color.blue.opacity(0.2))
//                .overlay(
//                    Text(getInitialsFromName(portfolio.FullName))
//                        .font(.system(size: 24, weight: .bold))
//                        .foregroundColor(.blue)
//                )
//                .frame(width: 80, height: 80)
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
//        private func infoRow(title: String, value: String?, isHighlighted: Bool = false) -> some View {
//            HStack {
//                Text(title)
//                    .font(.system(size: 14))
//                    .foregroundColor(.gray)
//                    .frame(width: 80, alignment: .leading)
//
//                Text(value ?? "N/A")
//                    .font(.system(size: 14, weight: isHighlighted ? .bold : .regular))
//                    .foregroundColor(isHighlighted ? .blue : .primary)
//
//                Spacer()
//            }
//        }
//
//        // Helper function specific to this nested view
//        private func getInitialsFromName(_ name: String) -> String {
//            let components = name.split(separator: " ").prefix(2)
//            let initials = components.compactMap { $0.first }.map { String($0) }
//            return initials.joined().uppercased()
//        }
//    }
//
//    // MARK: - Helper Methods
//
//    private var filteredApplicants: [ApplicantsResponse] {
//        var filtered = applicants
//
//        // Apply search filter
//        if !searchText.isEmpty {
//            let query = searchText.lowercased()
//            filtered = filtered.filter {
//                ($0.FullName?.lowercased().contains(query) ?? false) ||
//                ($0.Reg_No?.lowercased().contains(query) ?? false) ||
//                ($0.s_email?.lowercased().contains(query) ?? false)
//            }
//        }
//
//        // Apply sort
//        switch selectedSort {
//        case "CGPA":
//            filtered.sort { (a, b) in
//                let cgpaA = Double(a.CGPA ?? "0") ?? 0
//                let cgpaB = Double(b.CGPA ?? "0") ?? 0
//                return cgpaA > cgpaB
//            }
//        case "Name":
//            filtered.sort { ($0.FullName ?? "") < ($1.FullName ?? "") }
//        case "Recent":
//            filtered.sort { ($0.apply_date ?? "") > ($1.apply_date ?? "") }
//        default:
//            break
//        }
//
//        return filtered
//    }
//
//    private var applicantsWithGoodCGPA: Int {
//        applicants.filter { applicant in
//            if let cgpaStr = applicant.CGPA,
//               let cgpa = Double(cgpaStr),
//               cgpa >= 3.0 {
//                return true
//            }
//            return false
//        }.count
//    }
//
//    private var maleApplicants: Int {
//        applicants.filter { $0.Sex?.lowercased() == "male" }.count
//    }
//
//    private var femaleApplicants: Int {
//        applicants.filter { $0.Sex?.lowercased() == "female" }.count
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
//    private func formatDate(_ dateString: String) -> String {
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
//    private func sortApplicants() {
//        // Sorting is handled in filteredApplicants computed property
//    }
//
//    // MARK: - API Calls
//
//    @MainActor
//    private func fetchApplicants() async {
//        isLoading = true
//        errorMessage = nil
//
//        defer { isLoading = false }
//
//        guard let url = URL(string: "\(apiBase)/api/company/internship/applicants/\(internshipId)") else {
//            errorMessage = "Invalid URL"
//            return
//        }
//
//        print("Fetching from: \(url.absoluteString)")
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
//                       let message = json["message"] as? String {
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
//            // First, try to parse as JSON to understand structure
//            guard let json = try? JSONSerialization.jsonObject(with: data) else {
//                errorMessage = "Invalid JSON response from server"
//                return
//            }
//
//            // Handle different response formats
//            switch json {
//            case let array as [[String: Any]]:
//                // Response is an array of applicants
//                print("Response is an array of \(array.count) items")
//                let decoder = JSONDecoder()
//                do {
//                    let applicantsArray = try decoder.decode([ApplicantsResponse].self, from: data)
//                    applicants = applicantsArray
//                    print("Successfully decoded \(applicantsArray.count) applicants")
//                } catch {
//                    print("Array decode error: \(error)")
//                    errorMessage = "Failed to parse applicants data: \(error.localizedDescription)"
//                }
//
//            case let dict as [String: Any]:
//                print("Response is a dictionary")
//                // Check for error message first
//                if let message = dict["message"] as? String {
//                    print("Server message: \(message)")
//
//                    // Handle no applicants case
//                    if message.lowercased().contains("no applicant") ||
//                       message.lowercased().contains("not found") ||
//                       message.lowercased().contains("no data") {
//                        applicants = []
//                        return
//                    }
//
//                    // Check if there's a data array
//                    if let dataArray = dict["data"] as? [[String: Any]] {
//                        print("Found data array with \(dataArray.count) items")
//                        let decoder = JSONDecoder()
//                        do {
//                            let jsonData = try JSONSerialization.data(withJSONObject: dataArray)
//                            let applicantsArray = try decoder.decode([ApplicantsResponse].self, from: jsonData)
//                            applicants = applicantsArray
//                            print("Successfully decoded \(applicantsArray.count) applicants from data array")
//                        } catch {
//                            print("Data array decode error: \(error)")
//                            errorMessage = message // Show server message
//                        }
//                    } else {
//                        // Check if applicants are directly in the dictionary
//                        if let applicantsArray = dict["applicants"] as? [[String: Any]] {
//                            print("Found applicants array with \(applicantsArray.count) items")
//                            let decoder = JSONDecoder()
//                            do {
//                                let jsonData = try JSONSerialization.data(withJSONObject: applicantsArray)
//                                let decodedApplicants = try decoder.decode([ApplicantsResponse].self, from: jsonData)
//                                applicants = decodedApplicants
//                                print("Successfully decoded \(decodedApplicants.count) applicants")
//                            } catch {
//                                print("Applicants array decode error: \(error)")
//                                errorMessage = message
//                            }
//                        } else {
//                            // Some other message
//                            errorMessage = message
//                        }
//                    }
//                } else if let dataArray = dict["data"] as? [[String: Any]] {
//                    // Response has data array without message
//                    print("Found data array (no message) with \(dataArray.count) items")
//                    let decoder = JSONDecoder()
//                    do {
//                        let jsonData = try JSONSerialization.data(withJSONObject: dataArray)
//                        let applicantsArray = try decoder.decode([ApplicantsResponse].self, from: jsonData)
//                        applicants = applicantsArray
//                        print("Successfully decoded \(applicantsArray.count) applicants")
//                    } catch {
//                        print("Data decode error: \(error)")
//                        errorMessage = "Failed to parse response data: \(error.localizedDescription)"
//                    }
//                } else {
//                    // Try to decode the entire dict as a single ApplicantsResponse
//                    let decoder = JSONDecoder()
//                    do {
//                        let jsonData = try JSONSerialization.data(withJSONObject: dict)
//                        let singleApplicant = try decoder.decode(ApplicantsResponse.self, from: jsonData)
//                        applicants = [singleApplicant]
//                        print("Successfully decoded single applicant")
//                    } catch {
//                        print("Single applicant decode error: \(error)")
//                        errorMessage = "Unexpected response format from server"
//                    }
//                }
//
//            default:
//                print("Unexpected JSON type: \(type(of: json))")
//                errorMessage = "Unexpected response format"
//            }
//
//            // If we still have no applicants but no error, show empty state
//            if applicants.isEmpty && errorMessage == nil {
//                print("No applicants found")
//            }
//
//        } catch {
//            print("Network error: \(error)")
//            errorMessage = "Network error: \(error.localizedDescription)"
//        }
//    }
//
//    // Debug function to test API response
//    private func debugAPIResponse() async {
//        guard let url = URL(string: "\(apiBase)/api/company/internship/applicants/\(internshipId)") else {
//            print("Invalid URL")
//            return
//        }
//
//        print("\n=== DEBUG API CALL ===")
//        print("URL: \(url.absoluteString)")
//
//        do {
//            let (data, response) = try await URLSession.shared.data(from: url)
//
//            if let httpResponse = response as? HTTPURLResponse {
//                print("Status Code: \(httpResponse.statusCode)")
//                print("Headers: \(httpResponse.allHeaderFields)")
//            }
//
//            // Print raw response
//            if let responseString = String(data: data, encoding: .utf8) {
//                print("\n=== RAW RESPONSE ===")
//                print(responseString)
//                print("=== END RAW RESPONSE ===")
//            }
//
//            // Try to parse as JSON
//            if let json = try? JSONSerialization.jsonObject(with: data) {
//                print("\n=== PARSED JSON ===")
//                print("Type: \(type(of: json))")
//
//                if let dict = json as? [String: Any] {
//                    print("Dictionary keys: \(dict.keys)")
//                    for (key, value) in dict {
//                        print("\(key): \(type(of: value))")
//                        if let array = value as? [Any] {
//                            print("  Array count: \(array.count)")
//                            if array.count > 0 {
//                                print("  First item: \(array.first ?? "none")")
//                            }
//                        }
//                    }
//                } else if let array = json as? [Any] {
//                    print("Array count: \(array.count)")
//                    if array.count > 0 {
//                        print("First item: \(array.first ?? "none")")
//                    }
//                }
//            }
//
//            print("\n=== END DEBUG ===")
//
//        } catch {
//            print("Debug error: \(error)")
//        }
//    }
//
//    @MainActor
//    private func fetchStudentPortfolio(regNo: String) async {
//        guard let url = URL(string: "\(apiBase)/api/company/portfolio/\(regNo)") else {
//            errorMessage = "Invalid URL"
//            return
//        }
//
//        do {
//            let (data, response) = try await URLSession.shared.data(from: url)
//
//            if let httpResponse = response as? HTTPURLResponse {
//                print("Portfolio response: \(httpResponse.statusCode)")
//
//                if !(200...299).contains(httpResponse.statusCode) {
//                    errorMessage = "Server error: \(httpResponse.statusCode)"
//                    return
//                }
//            }
//
//            let decoder = JSONDecoder()
//            let portfolio = try decoder.decode(StudentPortfolioResponse.self, from: data)
//
//            studentPortfolio = portfolio
//            showingPortfolio = true
//
//        } catch {
//            print("Portfolio error: \(error)")
//            errorMessage = "Failed to load student portfolio"
//        }
//    }
//
//    @MainActor
//    private func scheduleInterview() async {
//        guard let student = selectedStudent,
//              let regNo = student.Reg_No else {
//            errorMessage = "No student selected"
//            return
//        }
//
//        if interviewVenue.isEmpty {
//            errorMessage = "Please enter venue"
//            return
//        }
//
//        isSchedulingInterview = true
//
//        let dateFormatter = DateFormatter()
//        dateFormatter.dateFormat = "yyyy-MM-dd"
//        let dateString = dateFormatter.string(from: interviewDate)
//
//        let timeFormatter = DateFormatter()
//        timeFormatter.dateFormat = "HH:mm:ss"
//        let timeString = timeFormatter.string(from: interviewTime)
//
//        let request = InterviewRequest(
//            JobInternshipId: internshipId,
//            RegNo: regNo,
//            CompanyId: companyId,
//            Date: dateString,
//            StartTime: timeString,
//            Venue: interviewVenue
//        )
//
//        guard let url = URL(string: "\(apiBase)/api/company/schedule/interview/individual") else {
//            errorMessage = "Invalid URL"
//            isSchedulingInterview = false
//            return
//        }
//
//        var urlRequest = URLRequest(url: url)
//        urlRequest.httpMethod = "POST"
//        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
//
//        do {
//            urlRequest.httpBody = try JSONEncoder().encode(request)
//
//            let (data, response) = try await URLSession.shared.data(for: urlRequest)
//
//            if let httpResponse = response as? HTTPURLResponse {
//                print("Schedule response: \(httpResponse.statusCode)")
//
//                if let responseString = String(data: data, encoding: .utf8) {
//                    print("Response: \(responseString)")
//                }
//
//                if (200...299).contains(httpResponse.statusCode) {
//                    // Success
//                    showingInterviewSheet = false
//                    errorMessage = "Interview scheduled successfully!"
//                } else {
//                    errorMessage = "Failed to schedule interview"
//                }
//            }
//        } catch {
//            print("Schedule error: \(error)")
//            errorMessage = "Network error: \(error.localizedDescription)"
//        }
//
//        isSchedulingInterview = false
//    }
//
//    @MainActor
//    private func scheduleBulkInterview() async {
//        if interviewVenue.isEmpty {
//            errorMessage = "Please enter venue"
//            return
//        }
//
//        isSchedulingInterview = true
//
//        let dateFormatter = DateFormatter()
//        dateFormatter.dateFormat = "yyyy-MM-dd"
//        let dateString = dateFormatter.string(from: interviewDate)
//
//        let timeFormatter = DateFormatter()
//        timeFormatter.dateFormat = "HH:mm:ss"
//        let timeString = timeFormatter.string(from: interviewTime)
//
//        let request = BulkInterviewRequest(
//            JobInternshipId: internshipId,
//            CompanyId: companyId,
//            Date: dateString,
//            StartTime: timeString,
//            Venue: interviewVenue,
//            ShortlistCount: bulkShortlistCount,
//            IntervalMinutes: bulkIntervalMinutes
//        )
//
//        guard let url = URL(string: "\(apiBase)/api/company/schedule/interview/bulk") else {
//            errorMessage = "Invalid URL"
//            isSchedulingInterview = false
//            return
//        }
//
//        var urlRequest = URLRequest(url: url)
//        urlRequest.httpMethod = "POST"
//        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
//
//        do {
//            urlRequest.httpBody = try JSONEncoder().encode(request)
//
//            let (data, response) = try await URLSession.shared.data(for: urlRequest)
//
//            if let httpResponse = response as? HTTPURLResponse {
//                print("Bulk schedule response: \(httpResponse.statusCode)")
//
//                if let responseString = String(data: data, encoding: .utf8) {
//                    print("Response: \(responseString)")
//                }
//
//                if (200...299).contains(httpResponse.statusCode) {
//                    // Success
//                    showingBulkInterviewSheet = false
//                    errorMessage = "Bulk interviews scheduled successfully!"
//                } else {
//                    errorMessage = "Failed to schedule bulk interviews"
//                }
//            }
//        } catch {
//            print("Bulk schedule error: \(error)")
//            errorMessage = "Network error: \(error.localizedDescription)"
//        }
//
//        isSchedulingInterview = false
//    }
//}
//
//// MARK: - Preview
//
//struct CompanyApplicants_Previews: PreviewProvider {
//    static var previews: some View {
//        CompanyApplicants(
//            companyId: 1,
//            userId: 1,
//            internshipId: 123,
//            internshipTitle: "AI Engineer Internship"
//        )
//    }
//}




import SwiftUI

// MARK: - API Models for Applicants

struct ApplicantsResponse: Codable {
    let message: String?
    let app_id: Int? // Application ID
    let Reg_No: String?
    let FullName: String?
    let s_email: String?
    let Sex: String?
    let Degree_Received: String?
    let Section: String?
    let DOMICILE: String?
    let s_profilepic: String?
    let Year: String?
    let Sess: String?
    let Semester_no: String?
    let apply_date: String?
    let CGPA: String?
    let StartSemester: String?
    let CurrentSemester: String?
    let SemesterNumber: Int?
}

struct StudentSemesterInfo: Codable {
    let StartSemester: String?
    let CurrentSemester: String?
    let SemesterNumber: Int?
}

struct StudentPortfolioResponse: Codable {
    let Reg_No: String?
    let FullName: String?
    let s_email: String?
    let Sex: String?
    let DOMICILE: String?
    let Degree_Received: String?
    let Section: String?
    let Year: String?
    let Sess: String?
    let Semester_no: String?
    let s_profilepic: String?
    let CGPA: Double?
    let SemesterInfo: StudentSemesterInfo?
    let Projects: [StudentProject]?
    let Skills: [StudentSkill]?
    let Technologies: [StudentTechnology]?
}

struct StudentProject: Codable, Identifiable {
    let id: Int?
    let p_title: String?
    let p_description: String?
}

struct StudentSkill: Codable, Identifiable {
    let id: Int?
    let skill_name: String?
    let skill_level: String?
}

struct StudentTechnology: Codable, Identifiable {
    let id: Int?
    let tech_id: Int?
    let tech_name: String?
    let tech_level: String?
}

struct InterviewRequest: Codable {
    let JobInternshipId: Int
    let RegNo: String
    let CompanyId: Int
    let Date: String
    let StartTime: String
    let Venue: String
}

struct BulkInterviewRequest: Codable {
    let JobInternshipId: Int
    let CompanyId: Int
    let Date: String
    let StartTime: String
    let Venue: String
    let ShortlistCount: Int?
    let IntervalMinutes: Int?
}

struct SectionGroup: Identifiable {
    let id: String
    let sectionName: String
    var applicants: [ApplicantsResponse]
}

// MARK: - Helper Functions

private func getInitials(from name: String) -> String {
    let components = name.split(separator: " ").prefix(2)
    let initials = components.compactMap { $0.first }.map { String($0) }
    return initials.joined().uppercased()
}

// MARK: - Main View

struct CompanyApplicants: View {
    let companyId: Int
    let userId: Int
    let internshipId: Int
    let internshipTitle: String
    
    // ✅ Use dismiss for back button instead of NavigationLink to EmptyView
    @Environment(\.dismiss) private var dismiss
    
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var successMessage: String?
    @State private var applicants: [ApplicantsResponse] = []
    @State private var sectionGroups: [SectionGroup] = []
    @State private var searchText = ""
    @State private var selectedSort = "CGPA"
    @State private var selectedFilter = "All"
    
    @State private var showingPortfolio = false
    @State private var selectedStudent: ApplicantsResponse?
    @State private var studentPortfolio: StudentPortfolioResponse?
    
    @State private var showingInterviewSheet = false
    @State private var showingBulkInterviewSheet = false
    @State private var interviewDate = Date()
    @State private var interviewTime = Date()
    @State private var interviewVenue = ""
    @State private var isSchedulingInterview = false
    
    @State private var bulkShortlistCount = 20
    @State private var bulkIntervalMinutes = 15
    
    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
    
    private let sortOptions = ["CGPA", "Name", "Recent"]
    private let filterOptions = ["All", "Pending", "Selected", "Rejected"]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Stats and Filters
                statsAndFilterView
                
                // Main Content
                if isLoading {
                    loadingView
                } else if shouldShowEmptyState {
                    emptyView  // This will show for both empty applicants and "no applicants" errors
                } else if let errorMessage = errorMessage {
                    errorView(errorMessage: errorMessage)  // Only for real errors like network issues
                } else if applicants.isEmpty {
                    emptyView  // Fallback for empty applicants without error
                } else {
                    // Applicants List
                    applicantsListView
                }
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationBarHidden(true)
            .task {
                await fetchApplicants()
            }
            .sheet(isPresented: $showingPortfolio) {
                if let portfolio = studentPortfolio {
                    StudentPortfolioView(portfolio: portfolio)
                }
            }
            .sheet(isPresented: $showingInterviewSheet) {
                interviewSchedulingSheet
            }
            .sheet(isPresented: $showingBulkInterviewSheet) {
                bulkInterviewSchedulingSheet
            }
            .alert("Success", isPresented: .constant(successMessage != nil)) {
                Button("OK") {
                    successMessage = nil
                }
            } message: {
                Text(successMessage ?? "")
            }
            .alert("Error", isPresented: .constant(errorMessage != nil && successMessage == nil && !shouldShowEmptyState)) {
                Button("OK") {
                    errorMessage = nil
                }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }
    
    // MARK: - Helper Computed Properties
    
    private var shouldShowEmptyState: Bool {
        // If we have an error message that indicates "no applicants", show empty state
        if let error = errorMessage {
            return isNoApplicantsError(error)
        }
        // Or if applicants array is empty
        return applicants.isEmpty
    }
    
    private func isNoApplicantsError(_ error: String) -> Bool {
        let lowercasedError = error.lowercased()
        return lowercasedError.contains("no applicant") ||
               lowercasedError.contains("no students") ||
               lowercasedError.contains("not found") ||
               lowercasedError.contains("no data") ||
               lowercasedError.contains("no record") ||
               lowercasedError.contains("empty") ||
               lowercasedError.contains("404") ||
               lowercasedError.contains("204")  // No Content status code
    }
    
    // MARK: - Header View
    
    private var headerView: some View {
        VStack(spacing: 0) {
            HStack {
                // ✅ Back button now dismisses this view
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.blue)
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    Text(internshipTitle)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    Text("Applicants")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Button(action: {
                    showingBulkInterviewSheet = true
                }) {
                    Image(systemName: "calendar.badge.plus")
                        .font(.system(size: 18))
                        .foregroundColor(.blue)
                }
                .disabled(applicants.isEmpty)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            
            Divider()
        }
        .background(Color.white)
    }
    
    // MARK: - Stats and Filter View
    
    private var statsAndFilterView: some View {
        VStack(spacing: 12) {
            // Stats
            HStack {
                statCard(title: "Total", value: "\(applicants.count)")
                statCard(title: "CGPA ≥ 3.0", value: "\(applicantsWithGoodCGPA)")
                statCard(title: "Males", value: "\(maleApplicants)")
                statCard(title: "Females", value: "\(femaleApplicants)")
            }
            .padding(.horizontal, 16)
            
            // Search and Filter
            HStack(spacing: 12) {
                // Search Bar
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
                
                // Filter Menu
                Menu {
                    ForEach(sortOptions, id: \.self) { option in
                        Button(option) {
                            selectedSort = option
                            sortApplicants()
                        }
                    }
                } label: {
                    HStack {
                        Image(systemName: "arrow.up.arrow.down")
                            .font(.system(size: 12))
                        Text(selectedSort)
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(.blue)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(6)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
        .padding(.top, 8)
        .background(Color.white)
    }
    
    // MARK: - Loading View
    
    private var loadingView: some View {
        VStack {
            Spacer()
            ProgressView("Loading applicants...")
            Spacer()
        }
    }
    
    // MARK: - Error View (only for real errors)
    
    private func errorView(errorMessage: String) -> some View {
        VStack {
            Spacer()
            VStack(spacing: 20) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 50))
                    .foregroundColor(.orange)
                
                VStack(spacing: 8) {
                    Text("Failed to load applicants")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text(errorMessage)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                
                VStack(spacing: 12) {
                    Button("Retry") {
                        Task {
                            await fetchApplicants()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    
                    Button("Debug API Response") {
                        Task {
                            await debugAPIResponse()
                        }
                    }
                    .buttonStyle(.bordered)
                    .tint(.gray)
                    .font(.system(size: 12))
                }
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
                Image(systemName: "person.3")
                    .font(.system(size: 50))
                    .foregroundColor(.gray)
                
                VStack(spacing: 8) {
                    Text("No applicants yet")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.primary)
                    
                    Text("Students who apply will appear here")
                        .font(.system(size: 14))
                        .foregroundColor(.gray.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                
                Button("Refresh") {
                    Task {
                        await fetchApplicants()
                    }
                }
                .buttonStyle(.bordered)
                .tint(.blue)
            }
            .padding()
            Spacer()
        }
    }
    
    private func statCard(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.blue)
            Text(title)
                .font(.system(size: 11))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color.blue.opacity(0.05))
        .cornerRadius(8)
    }
    
    // MARK: - Group Applicants by Section
    
    private func groupApplicantsBySection(_ applicants: [ApplicantsResponse]) {
        let grouped = Dictionary(grouping: applicants) { applicant in
            applicant.Section ?? "Unknown Section"
        }
        
        sectionGroups = grouped.map { key, value in
            SectionGroup(id: key, sectionName: key, applicants: value)
        }.sorted { $0.sectionName < $1.sectionName }
    }
    
    // MARK: - Applicants List View
    
    private var applicantsListView: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(filteredSectionGroups) { group in
                    sectionGroupCard(group)
                        .padding(.horizontal, 16)
                }
            }
            .padding(.vertical, 16)
        }
    }
    
    private func sectionGroupCard(_ group: SectionGroup) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Section Header
            HStack {
                Text(group.sectionName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text("\(group.applicants.count) applicant\(group.applicants.count == 1 ? "" : "s")")
                    .font(.system(size: 13, weight: .medium))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.1))
                    .foregroundColor(.blue)
                    .cornerRadius(12)
            }
            .padding(.bottom, 4)
            
            // Applicants in this section
            ForEach(group.applicants.indices, id: \.self) { index in
                let applicant = group.applicants[index]
                applicantCard(applicant, index: index + 1)
                    .padding(.vertical, 4)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    private var filteredSectionGroups: [SectionGroup] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        if query.isEmpty {
            return sectionGroups
        }
        
        return sectionGroups.map { group in
            let filtered = group.applicants.filter { applicant in
                (applicant.FullName ?? "").lowercased().contains(query) ||
                (applicant.Reg_No ?? "").lowercased().contains(query) ||
                (applicant.s_email ?? "").lowercased().contains(query)
            }
            return SectionGroup(id: group.id, sectionName: group.sectionName, applicants: filtered)
        }.filter { !$0.applicants.isEmpty }
    }
    
    private func applicantCard(_ applicant: ApplicantsResponse, index: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                // Rank
                Text("\(index)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 24, height: 24)
                    .background(index <= 3 ? Color.blue : Color.gray)
                    .clipShape(Circle())
                
                // Profile Image
                profileImageView(applicant: applicant)
                    .frame(width: 50, height: 50)
                
                // Student Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(applicant.FullName ?? "Unknown")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text(applicant.Reg_No ?? "")
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                    
                    HStack {
                        if let cgpa = applicant.CGPA, cgpa != "CGPA not found" {
                            Text("CGPA: \(cgpa)")
                                .font(.system(size: 12))
                                .foregroundColor(cgpaColor(cgpa))
                        }
                        
                        if let section = applicant.Section {
                            Text("• \(section)")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                    }
                }
                
                Spacer()
                
                // Actions
                VStack(spacing: 8) {
                    Button(action: {
                        selectedStudent = applicant
                        Task {
                            await fetchStudentPortfolio(regNo: applicant.Reg_No ?? "")
                        }
                    }) {
                        Text("Profile")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(Color.blue)
                            .cornerRadius(4)
                    }
                    
                    Button(action: {
                        selectedStudent = applicant
                        showingInterviewSheet = true
                    }) {
                        Text("Schedule")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(Color.green)
                            .cornerRadius(4)
                    }
                }
            }
            
            Divider()
            
            // Additional Info
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    if let email = applicant.s_email {
                        HStack {
                            Image(systemName: "envelope")
                                .font(.system(size: 11))
                                .foregroundColor(.gray)
                            Text(email)
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                    }
                    
                    if let domicile = applicant.DOMICILE {
                        HStack {
                            Image(systemName: "location")
                                .font(.system(size: 11))
                                .foregroundColor(.gray)
                            Text(domicile)
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                    }
                }
                
                Spacer()
                
                if let applyDate = applicant.apply_date {
                    Text("Applied: \(formatDate(applyDate))")
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    private func profileImageView(applicant: ApplicantsResponse) -> some View {
        Group {
            if let profilePicPath = applicant.s_profilepic,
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
                        placeholderProfileImage(applicant: applicant)
                    @unknown default:
                        placeholderProfileImage(applicant: applicant)
                    }
                }
            } else {
                placeholderProfileImage(applicant: applicant)
            }
        }
    }
    
    private func placeholderProfileImage(applicant: ApplicantsResponse) -> some View {
        Circle()
            .fill(Color.blue.opacity(0.2))
            .overlay(
                Text(getInitials(from: applicant.FullName ?? "?"))
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.blue)
            )
            .frame(width: 50, height: 50)
    }
    
    // MARK: - Interview Scheduling Sheet
    
    private var interviewSchedulingSheet: some View {
        NavigationView {
            Form {
                Section(header: Text("Student Information")) {
                    if let student = selectedStudent {
                        HStack {
                            Text("Name:")
                                .foregroundColor(.gray)
                            Spacer()
                            Text(student.FullName ?? "")
                                .fontWeight(.medium)
                        }
                        
                        HStack {
                            Text("Reg No:")
                                .foregroundColor(.gray)
                            Spacer()
                            Text(student.Reg_No ?? "")
                                .fontWeight(.medium)
                        }
                    }
                }
                
                Section(header: Text("Interview Details")) {
                    DatePicker("Date", selection: $interviewDate, in: Date()..., displayedComponents: .date)
                    
                    DatePicker("Time", selection: $interviewTime, displayedComponents: .hourAndMinute)
                    
                    TextField("Venue (e.g., Office, Room #)", text: $interviewVenue)
                        .autocapitalization(.sentences)
                }
                
                Section {
                    Button(action: {
                        Task {
                            await scheduleInterview()
                        }
                    }) {
                        HStack {
                            Spacer()
                            if isSchedulingInterview {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Schedule Interview")
                                    .fontWeight(.semibold)
                            }
                            Spacer()
                        }
                    }
                    .foregroundColor(.white)
                    .listRowBackground(Color.blue)
                    .disabled(interviewVenue.isEmpty || isSchedulingInterview)
                }
            }
            .navigationTitle("Schedule Interview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        showingInterviewSheet = false
                        resetInterviewForm()
                    }
                }
            }
        }
    }
    
    private var bulkInterviewSchedulingSheet: some View {
        NavigationView {
            Form {
                Section(header: Text("Interview Details")) {
                    DatePicker("Date", selection: $interviewDate, in: Date()..., displayedComponents: .date)
                    
                    DatePicker("Start Time", selection: $interviewTime, displayedComponents: .hourAndMinute)
                    
                    TextField("Venue (e.g., Office, Room #)", text: $interviewVenue)
                        .autocapitalization(.sentences)
                }
                
                Section(header: Text("Bulk Settings")) {
                    Stepper(value: $bulkShortlistCount, in: 5...50, step: 5) {
                        HStack {
                            Text("Shortlist Count:")
                                .foregroundColor(.gray)
                            Spacer()
                            Text("\(bulkShortlistCount) students")
                                .fontWeight(.medium)
                        }
                    }
                    
                    Stepper(value: $bulkIntervalMinutes, in: 10...30, step: 5) {
                        HStack {
                            Text("Interval:")
                                .foregroundColor(.gray)
                            Spacer()
                            Text("\(bulkIntervalMinutes) minutes")
                                .fontWeight(.medium)
                        }
                    }
                    
                    Text("Top \(bulkShortlistCount) students by CGPA will be scheduled with \(bulkIntervalMinutes) minute intervals.")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                
                Section {
                    Button(action: {
                        Task {
                            await scheduleBulkInterview()
                        }
                    }) {
                        HStack {
                            Spacer()
                            if isSchedulingInterview {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Schedule Bulk Interviews")
                                    .fontWeight(.semibold)
                            }
                            Spacer()
                        }
                    }
                    .foregroundColor(.white)
                    .listRowBackground(Color.green)
                    .disabled(interviewVenue.isEmpty || isSchedulingInterview)
                }
            }
            .navigationTitle("Bulk Schedule")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        showingBulkInterviewSheet = false
                        resetInterviewForm()
                    }
                }
            }
        }
    }
    
    // MARK: - Student Portfolio View
    
    struct StudentPortfolioView: View {
        let portfolio: StudentPortfolioResponse
        
        // ✅ dismiss for Close button in toolbar
        @Environment(\.dismiss) private var dismiss
        
        // Helper to clean Year string
        private var cleanedYear: String {
            guard let year = portfolio.Year?.trimmingCharacters(in: .whitespaces),
                  !year.isEmpty else {
                return "N/A"
            }
            return year
        }
        
        var body: some View {
            NavigationView {
                ScrollView {
                    VStack(spacing: 16) {
                        // Header
                        VStack(spacing: 12) {
                            if let profilePic = portfolio.s_profilepic,
                               !profilePic.isEmpty,
                               let url = URL(string: "http://10.211.55.6/ILOMSAppWebApi" + profilePic) {
                                AsyncImage(url: url) { phase in
                                    switch phase {
                                    case .empty:
                                        ProgressView()
                                            .frame(width: 80, height: 80)
                                    case .success(let image):
                                        image
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 80, height: 80)
                                            .clipShape(Circle())
                                    case .failure:
                                        placeholderImage
                                    @unknown default:
                                        placeholderImage
                                    }
                                }
                            } else {
                                placeholderImage
                            }
                            
                            Text(portfolio.FullName ?? "N/A")
                                .font(.system(size: 20, weight: .bold))
                            
                            Text(portfolio.Reg_No ?? "N/A")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        }
                        .padding(.top, 20)
                        
                        // Personal Info
                        infoCard(title: "Personal Information") {
                            VStack(spacing: 8) {
                                infoRow(title: "Email", value: portfolio.s_email)
                                infoRow(title: "Gender", value: portfolio.Sex)
                                infoRow(title: "Domicile", value: portfolio.DOMICILE)
                                infoRow(title: "Degree", value: portfolio.Degree_Received?.trimmingCharacters(in: .whitespaces))
                                infoRow(title: "Section", value: portfolio.Section)
                                infoRow(title: "Year", value: cleanedYear)
                                infoRow(title: "Session", value: portfolio.Sess)
                                infoRow(title: "Semester", value: portfolio.Semester_no)
                                infoRow(title: "CGPA", value: portfolio.CGPA != nil ? String(format: "%.2f", portfolio.CGPA!) : nil, isHighlighted: true)
                            }
                        }
                        
                        // Skills
                        if let skills = portfolio.Skills, !skills.isEmpty {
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
                        if let technologies = portfolio.Technologies, !technologies.isEmpty {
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
                        
                        // Projects
                        if let projects = portfolio.Projects, !projects.isEmpty {
                            infoCard(title: "Projects") {
                                VStack(spacing: 12) {
                                    ForEach(projects) { project in
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(project.p_title ?? "")
                                                .font(.system(size: 14, weight: .semibold))
                                            Text(project.p_description ?? "")
                                                .font(.system(size: 13))
                                                .foregroundColor(.gray)
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
                }
                .navigationTitle("Student Portfolio")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Close") {
                            dismiss()
                        }
                    }
                }
            }
        }
        
        private var placeholderImage: some View {
            Circle()
                .fill(Color.blue.opacity(0.2))
                .overlay(
                    Text(getInitialsFromName(portfolio.FullName ?? "N/A"))
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.blue)
                )
                .frame(width: 80, height: 80)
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
        
        private func infoRow(title: String, value: String?, isHighlighted: Bool = false) -> some View {
            HStack {
                Text(title)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .frame(width: 80, alignment: .leading)
                
                Text(value ?? "N/A")
                    .font(.system(size: 14, weight: isHighlighted ? .bold : .regular))
                    .foregroundColor(isHighlighted ? .blue : .primary)
                
                Spacer()
            }
        }
        
        // Helper function specific to this nested view
        private func getInitialsFromName(_ name: String) -> String {
            let components = name.split(separator: " ").prefix(2)
            let initials = components.compactMap { $0.first }.map { String($0) }
            return initials.joined().uppercased()
        }
    }
    
    // MARK: - Helper Methods
    
    private var filteredApplicants: [ApplicantsResponse] {
        var filtered = applicants
        
        // Apply search filter
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            filtered = filtered.filter {
                ($0.FullName?.lowercased().contains(query) ?? false) ||
                ($0.Reg_No?.lowercased().contains(query) ?? false) ||
                ($0.s_email?.lowercased().contains(query) ?? false)
            }
        }
        
        // Apply sort
        switch selectedSort {
        case "CGPA":
            filtered.sort { (a, b) in
                let cgpaA = Double(a.CGPA ?? "0") ?? 0
                let cgpaB = Double(b.CGPA ?? "0") ?? 0
                return cgpaA > cgpaB
            }
        case "Name":
            filtered.sort { ($0.FullName ?? "") < ($1.FullName ?? "") }
        case "Recent":
            filtered.sort { ($0.apply_date ?? "") > ($1.apply_date ?? "") }
        default:
            break
        }
        
        return filtered
    }
    
    private var applicantsWithGoodCGPA: Int {
        applicants.filter { applicant in
            if let cgpaStr = applicant.CGPA,
               let cgpa = Double(cgpaStr),
               cgpa >= 3.0 {
                return true
            }
            return false
        }.count
    }
    
    private var maleApplicants: Int {
        applicants.filter { $0.Sex?.lowercased() == "male" }.count
    }
    
    private var femaleApplicants: Int {
        applicants.filter { $0.Sex?.lowercased() == "female" }.count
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
    
    private func formatDate(_ dateString: String) -> String {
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
    
    private func sortApplicants() {
        // Sorting is handled in filteredApplicants computed property
    }
    
    private func resetInterviewForm() {
        interviewDate = Date()
        interviewTime = Date()
        interviewVenue = ""
    }
    
    // MARK: - API Calls
    
    @MainActor
    private func fetchApplicants() async {
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        guard let url = URL(string: "\(apiBase)/api/company/internship/applicants/\(internshipId)") else {
            errorMessage = "Invalid URL"
            return
        }
        
        print("Fetching from: \(url.absoluteString)")
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            if let httpResponse = response as? HTTPURLResponse {
                print("Response status: \(httpResponse.statusCode)")
                
                // Handle empty states (404, 204, etc.)
                if httpResponse.statusCode == 404 || httpResponse.statusCode == 204 {
                    print("No applicants found (status: \(httpResponse.statusCode))")
                    applicants = []
                    sectionGroups = []
                    return  // Don't set error message for empty states
                }
                
                if !(200...299).contains(httpResponse.statusCode) {
                    // Try to extract error message from response
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let message = json["message"] as? String {
                        // Check if this is a "no applicants" type error
                        if isNoApplicantsError(message) {
                            applicants = []
                            sectionGroups = []
                            return
                        }
                        errorMessage = "Server error: \(httpResponse.statusCode) - \(message)"
                    } else {
                        errorMessage = "Server error: \(httpResponse.statusCode)"
                    }
                    return
                }
            }
            
            // Check if response is empty
            if data.isEmpty {
                print("Empty response received - no applicants")
                applicants = []
                sectionGroups = []
                return  // No error message for empty response
            }
            
            // Print raw response for debugging
            if let responseString = String(data: data, encoding: .utf8) {
                print("=== API RESPONSE ===")
                print(responseString)
                print("=== END RESPONSE ===")
                
                // Check if response indicates no applicants
                if responseString.lowercased().contains("no applicant") ||
                   responseString.lowercased().contains("no students") ||
                   responseString.isEmpty {
                    print("API indicates no applicants")
                    applicants = []
                    return
                }
            }
            
            // First, try to parse as JSON
            guard let json = try? JSONSerialization.jsonObject(with: data) else {
                // If not valid JSON but has content, check if it's an error message
                if let responseString = String(data: data, encoding: .utf8) {
                    // Check if this is a "no applicants" type message
                    if isNoApplicantsError(responseString) {
                        applicants = []
                        return
                    }
                    errorMessage = "Invalid response format: \(responseString)"
                } else {
                    errorMessage = "Invalid response format"
                }
                return
            }
            
            // Handle different response formats
            switch json {
            case let array as [[String: Any]]:
                // Response is an array of applicants
                print("Response is an array of \(array.count) items")
                if array.isEmpty {
                    applicants = []
                    sectionGroups = []
                    return
                }
                let decoder = JSONDecoder()
                do {
                    let applicantsArray = try decoder.decode([ApplicantsResponse].self, from: data)
                    applicants = applicantsArray
                    groupApplicantsBySection(applicantsArray)
                    print("Successfully decoded \(applicantsArray.count) applicants")
                } catch {
                    print("Array decode error: \(error)")
                    errorMessage = "Failed to parse applicants data"
                }
                
            case let dict as [String: Any]:
                print("Response is a dictionary")
                // Check for error message first
                if let message = dict["message"] as? String {
                    print("Server message: \(message)")
                    
                    // Check if message indicates no applicants
                    if isNoApplicantsError(message) {
                        applicants = []
                        return
                    }
                    
                    // Check if there's a data array
                    if let dataArray = dict["data"] as? [[String: Any]] {
                        print("Found data array with \(dataArray.count) items")
                        if dataArray.isEmpty {
                            applicants = []
                            sectionGroups = []
                            return
                        }
                        let decoder = JSONDecoder()
                        do {
                            let jsonData = try JSONSerialization.data(withJSONObject: dataArray)
                            let applicantsArray = try decoder.decode([ApplicantsResponse].self, from: jsonData)
                            applicants = applicantsArray
                            groupApplicantsBySection(applicantsArray)
                            print("Successfully decoded \(applicantsArray.count) applicants from data array")
                        } catch {
                            print("Data array decode error: \(error)")
                            errorMessage = message
                        }
                    } else if let applicantsArray = dict["applicants"] as? [[String: Any]] ?? dict["Applicants"] as? [[String: Any]] {
                        print("Found applicants array with \(applicantsArray.count) items")
                        if applicantsArray.isEmpty {
                            applicants = []
                            sectionGroups = []
                            return
                        }
                        let decoder = JSONDecoder()
                        do {
                            let jsonData = try JSONSerialization.data(withJSONObject: applicantsArray)
                            let decodedApplicants = try decoder.decode([ApplicantsResponse].self, from: jsonData)
                            applicants = decodedApplicants
                            groupApplicantsBySection(decodedApplicants)
                            print("Successfully decoded \(decodedApplicants.count) applicants")
                        } catch {
                            print("Applicants array decode error: \(error)")
                            errorMessage = message
                        }
                    } else {
                        // Check if dictionary is empty or indicates no data
                        if dict.isEmpty || (dict.count == 1 && dict["message"] != nil) {
                            applicants = []
                            sectionGroups = []
                            return
                        }
                        // Some other message
                        errorMessage = message
                    }
                } else if let dataArray = dict["data"] as? [[String: Any]] {
                    // Response has data array without message
                    print("Found data array (no message) with \(dataArray.count) items")
                    if dataArray.isEmpty {
                        applicants = []
                        return
                    }
                    let decoder = JSONDecoder()
                    do {
                        let jsonData = try JSONSerialization.data(withJSONObject: dataArray)
                        let applicantsArray = try decoder.decode([ApplicantsResponse].self, from: jsonData)
                        applicants = applicantsArray
                        groupApplicantsBySection(applicantsArray)
                        print("Successfully decoded \(applicantsArray.count) applicants")
                    } catch {
                        print("Data decode error: \(error)")
                        errorMessage = "Failed to parse response data"
                    }
                } else if dict.isEmpty {
                    // Empty dictionary means no applicants
                    applicants = []
                    return
                } else {
                    // Try to decode the entire dict as a single ApplicantsResponse
                    let decoder = JSONDecoder()
                    do {
                        let jsonData = try JSONSerialization.data(withJSONObject: dict)
                        let singleApplicant = try decoder.decode(ApplicantsResponse.self, from: jsonData)
                        applicants = [singleApplicant]
                        groupApplicantsBySection([singleApplicant])
                        print("Successfully decoded single applicant")
                    } catch {
                        print("Single applicant decode error: \(error)")
                        // If it's not a single applicant, check if it's an empty response
                        if dict.count == 0 {
                            applicants = []
                            sectionGroups = []
                            return
                        }
                        errorMessage = "Unexpected response format from server"
                    }
                }
                
            default:
                print("Unexpected JSON type: \(type(of: json))")
                errorMessage = "Unexpected response format"
            }
            
        } catch {
            print("Network error: \(error)")
            // Only set error message for real network errors
            if let urlError = error as? URLError {
                switch urlError.code {
                case .notConnectedToInternet, .networkConnectionLost, .timedOut:
                    errorMessage = "Network error: \(error.localizedDescription)"
                default:
                    errorMessage = "Connection error: \(error.localizedDescription)"
                }
            } else {
                errorMessage = "Error loading data: \(error.localizedDescription)"
            }
        }
    }
    
    // Debug function to test API response
    private func debugAPIResponse() async {
        guard let url = URL(string: "\(apiBase)/api/company/internship/applicants/\(internshipId)") else {
            print("Invalid URL")
            return
        }
        
        print("\n=== DEBUG API CALL ===")
        print("URL: \(url.absoluteString)")
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            if let httpResponse = response as? HTTPURLResponse {
                print("Status Code: \(httpResponse.statusCode)")
                print("Headers: \(httpResponse.allHeaderFields)")
            }
            
            // Print raw response
            if let responseString = String(data: data, encoding: .utf8) {
                print("\n=== RAW RESPONSE ===")
                print(responseString)
                print("=== END RAW RESPONSE ===")
            }
            
            // Try to parse as JSON
            if let json = try? JSONSerialization.jsonObject(with: data) {
                print("\n=== PARSED JSON ===")
                print("Type: \(type(of: json))")
                
                if let dict = json as? [String: Any] {
                    print("Dictionary keys: \(dict.keys)")
                    for (key, value) in dict {
                        print("\(key): \(type(of: value))")
                        if let array = value as? [Any] {
                            print("  Array count: \(array.count)")
                            if array.count > 0 {
                                print("  First item: \(array.first ?? "none")")
                            }
                        }
                    }
                } else if let array = json as? [Any] {
                    print("Array count: \(array.count)")
                    if array.count > 0 {
                        print("First item: \(array.first ?? "none")")
                    }
                }
            }
            
            print("\n=== END DEBUG ===")
            
        } catch {
            print("Debug error: \(error)")
        }
    }
    
    @MainActor
    private func fetchStudentPortfolio(regNo: String) async {
        guard let url = URL(string: "\(apiBase)/api/company/portfolio/\(regNo)") else {
            errorMessage = "Invalid URL"
            return
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            if let httpResponse = response as? HTTPURLResponse {
                print("Portfolio response: \(httpResponse.statusCode)")
                
                if !(200...299).contains(httpResponse.statusCode) {
                    errorMessage = "Server error: \(httpResponse.statusCode)"
                    return
                }
            }
            
            let decoder = JSONDecoder()
            let portfolio = try decoder.decode(StudentPortfolioResponse.self, from: data)
            
            studentPortfolio = portfolio
            showingPortfolio = true
            
        } catch {
            print("Portfolio error: \(error)")
            errorMessage = "Failed to load student portfolio"
        }
    }
    
    @MainActor
    private func scheduleInterview() async {
        guard let student = selectedStudent,
              let regNo = student.Reg_No else {
            errorMessage = "No student selected"
            return
        }
        
        if interviewVenue.isEmpty {
            errorMessage = "Please enter venue"
            return
        }
        
        isSchedulingInterview = true
        errorMessage = nil
        successMessage = nil
        
        // Format date for API (yyyy-MM-dd)
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let dateString = dateFormatter.string(from: interviewDate)
        
        // Format time for API (HH:mm:ss)
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm:ss"
        let timeString = timeFormatter.string(from: interviewTime)
        
        print("Scheduling individual interview for: \(regNo)")
        print("Date: \(dateString), Time: \(timeString), Venue: \(interviewVenue)")
        
        let request = InterviewRequest(
            JobInternshipId: internshipId,
            RegNo: regNo,
            CompanyId: companyId,
            Date: dateString,
            StartTime: timeString,
            Venue: interviewVenue
        )
        
        guard let url = URL(string: "\(apiBase)/api/company/schedule/interview/individual") else {
            errorMessage = "Invalid URL"
            isSchedulingInterview = false
            return
        }
        
        print("Sending request to: \(url.absoluteString)")
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            urlRequest.httpBody = try encoder.encode(request)
            
            // Print request for debugging
            if let jsonString = String(data: urlRequest.httpBody!, encoding: .utf8) {
                print("Request JSON: \(jsonString)")
            }
            
            let (data, response) = try await URLSession.shared.data(for: urlRequest)
            
            if let httpResponse = response as? HTTPURLResponse {
                print("Schedule response status: \(httpResponse.statusCode)")
                
                if let responseString = String(data: data, encoding: .utf8) {
                    print("Response: \(responseString)")
                    
                    // Your API returns plain string, not JSON
                    if httpResponse.statusCode == 200 {
                        showingInterviewSheet = false
                        successMessage = responseString
                        resetInterviewForm()
                    } else {
                        errorMessage = responseString.isEmpty ? "No applicants yet" : responseString
                    }
                } else {
                    errorMessage = "No response from server"
                }
            }
        } catch {
            print("Schedule error: \(error)")
            errorMessage = "Network error: \(error.localizedDescription)"
        }
        
        isSchedulingInterview = false
    }
    
    @MainActor
    private func scheduleBulkInterview() async {
        if interviewVenue.isEmpty {
            errorMessage = "Please enter venue"
            return
        }
        
        isSchedulingInterview = true
        errorMessage = nil
        successMessage = nil
        
        // Format date for API (yyyy-MM-dd)
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let dateString = dateFormatter.string(from: interviewDate)
        
        // Format time for API (HH:mm:ss)
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm:ss"
        let timeString = timeFormatter.string(from: interviewTime)
        
        print("Scheduling bulk interviews for top \(bulkShortlistCount) students")
        print("Date: \(dateString), Time: \(timeString), Venue: \(interviewVenue)")
        print("Interval: \(bulkIntervalMinutes) minutes")
        
        let request = BulkInterviewRequest(
            JobInternshipId: internshipId,
            CompanyId: companyId,
            Date: dateString,
            StartTime: timeString,
            Venue: interviewVenue,
            ShortlistCount: bulkShortlistCount,
            IntervalMinutes: bulkIntervalMinutes
        )
        
        guard let url = URL(string: "\(apiBase)/api/company/schedule/interview/bulk") else {
            errorMessage = "Invalid URL"
            isSchedulingInterview = false
            return
        }
        
        print("Sending bulk request to: \(url.absoluteString)")
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            urlRequest.httpBody = try encoder.encode(request)
            
            // Print request for debugging
            if let jsonString = String(data: urlRequest.httpBody!, encoding: .utf8) {
                print("Bulk Request JSON: \(jsonString)")
            }
            
            let (data, response) = try await URLSession.shared.data(for: urlRequest)
            
            if let httpResponse = response as? HTTPURLResponse {
                print("Bulk schedule response status: \(httpResponse.statusCode)")
                
                if let responseString = String(data: data, encoding: .utf8) {
                    print("Response: \(responseString)")
                    
                    // Your API returns plain string, not JSON
                    if httpResponse.statusCode == 200 {
                        showingBulkInterviewSheet = false
                        successMessage = responseString
                        resetInterviewForm()
                    } else {
                        errorMessage = responseString.isEmpty ? "Failed to schedule bulk interviews" : responseString
                    }
                } else {
                    errorMessage = "No response from server"
                }
            }
        } catch {
            print("Bulk schedule error: \(error)")
            errorMessage = "Network error: \(error.localizedDescription)"
        }
        
        isSchedulingInterview = false
    }
}

// MARK: - Preview

struct CompanyApplicants_Previews: PreviewProvider {
    static var previews: some View {
        CompanyApplicants(
            companyId: 1,
            userId: 1,
            internshipId: 123,
            internshipTitle: "AI Engineer Internship"
        )
    }
}
