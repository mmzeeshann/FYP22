import SwiftUI

// MARK: - MODEL TYPES
struct StudentCompany: Codable, Hashable, Identifiable {
    let id: Int
    let c_name: String
    let c_email: String
    let c_address: String
    let c_focalperson: String
    let c_logo: String?
    var internshipStatus: String? // "Completed", "Not Applied", "Applied", etc.
    var jobinternId: Int? // Store the internship ID for feedback status check
    
    enum CodingKeys: String, CodingKey {
        case id = "c_id"
        case c_name
        case c_email
        case c_address
        case c_focalperson
        case c_logo
    }
    
    // Convenience initializer
    init(id: Int, c_name: String, c_email: String, c_address: String, c_focalperson: String, c_logo: String? = nil, internshipStatus: String? = nil, jobinternId: Int? = nil) {
        self.id = id
        self.c_name = c_name
        self.c_email = c_email
        self.c_address = c_address
        self.c_focalperson = c_focalperson
        self.c_logo = c_logo
        self.internshipStatus = internshipStatus
        self.jobinternId = jobinternId
    }
}


// MARK: - Company Openings View
struct CompanyDetailView: View {
    let company: StudentCompany
    let regNo: String
    
    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var internships: [CompanyInternshipOpening] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var alertMessage: String?
    @State private var showAlert = false
    
    var body: some View {
        NavigationView {
            ZStack {
                if isLoading {
                    ProgressView("Loading openings...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let errorMessage = errorMessage {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 50))
                            .foregroundColor(.orange)
                        Text(errorMessage)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                        
                        Button("Retry") {
                            Task {
                                await fetchCompanyInternships()
                            }
                        }
                        .padding(.horizontal, 30)
                        .padding(.vertical, 10)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                    .padding()
                } else if internships.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "briefcase")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("No Openings Available")
                            .font(.system(size: 18, weight: .semibold))
                        Text("This company currently has no active internship openings.")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    openingsContent
                }
            }
            .navigationTitle("Openings")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button {
                            dismiss()
                        } label: {
                            HStack {
                                Image(systemName: "chevron.left")
                                Text("Back")
                            }
                            .foregroundColor(.blue)
                        }
                    }
                }
            .task {
                await fetchCompanyInternships()
            }
            .alert("Message", isPresented: $showAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(alertMessage ?? "")
                }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    private var openingsContent: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Company Header
                companyHeader
                
                // Internships List
                ForEach(internships) { internship in
                    internshipCard(internship)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 20)
        }
    }
    
    private var companyHeader: some View {
        HStack(spacing: 16) {
                    if let logoPath = company.c_logo, !logoPath.isEmpty,
                       let url = URL(string: apiBase + logoPath) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .empty:
                                ProgressView()
                            .frame(width: 60, height: 60)
                            case .success(let image):
                                image
                                    .resizable()
                            .scaledToFill()
                            .frame(width: 60, height: 60)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            case .failure:
                        defaultLogo(company.c_name)
                            @unknown default:
                        defaultLogo(company.c_name)
                            }
                        }
                    } else {
                defaultLogo(company.c_name)
                    }
                    
            VStack(alignment: .leading, spacing: 4) {
                        Text(company.c_name)
                    .font(.system(size: 18, weight: .bold))
                Text("\(internships.count) Opening\(internships.count == 1 ? "" : "s")")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    private func internshipCard(_ internship: CompanyInternshipOpening) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Title
            Text(internship.jobintern_title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.primary)
            
            // Location
            if let location = internship.job_location, !location.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    Text(location)
                        .font(.system(size: 13))
                                .foregroundColor(.gray)
                        }
                    }
            
            // Description
            if let description = internship.job_description, !description.isEmpty {
                Text(description)
                    .font(.system(size: 13))
                    .foregroundColor(.primary)
                    .lineLimit(3)
            }
            
            // Skills
            if let skills = internship.Skills, !skills.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Required Skills:")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                    FlowLayout(spacing: 6) {
                        ForEach(skills.prefix(5)) { skill in
                            Text(skill.skill_name)
                                .font(.system(size: 11))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.1))
                                .foregroundColor(.blue)
                                .cornerRadius(4)
                        }
                    }
                }
            }
            
            // Deadline
            if let deadline = internship.deadline {
                HStack(spacing: 6) {
                    Image(systemName: "calendar")
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                    Text("Deadline: \(formatDate(deadline))")
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                }
            }
            
            // Apply Button
            Button {
                Task {
                    await applyForInternship(jobId: internship.jobintern_id)
                }
            } label: {
                Text(internship.AlreadyApplied ? "Applied" : "Apply Now")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(internship.AlreadyApplied ? Color.gray : Color.green)
                    .cornerRadius(8)
            }
            .disabled(internship.AlreadyApplied)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    private func defaultLogo(_ companyName: String) -> some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(logoColor(for: companyName))
            .frame(width: 60, height: 60)
            .overlay(
                Text(companyName.prefix(4).uppercased())
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            )
    }
    
    private func logoColor(for companyName: String) -> Color {
        let colors: [Color] = [.blue, .green, .orange, .purple, .red, .indigo, .mint, .pink]
        let hash = companyName.hash
        let index = abs(hash) % colors.count
        return colors[index]
    }
    
    private func formatDate(_ raw: String) -> String {
        let input = DateFormatter()
        input.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        input.locale = Locale(identifier: "en_US_POSIX")
        
        let output = DateFormatter()
        output.dateFormat = "dd/MM/yyyy"
        
        if let date = input.date(from: raw) {
            return output.string(from: date)
        }
        return raw
    }
    
    // MARK: - API Calls
    
    @MainActor
    private func fetchCompanyInternships() async {
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        guard let url = URL(string: "\(apiBase)/api/company/home/\(company.id)") else {
            errorMessage = "Invalid URL"
            return
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            if let http = response as? HTTPURLResponse {
                if !(200...299).contains(http.statusCode) {
                    errorMessage = "Server error: \(http.statusCode)"
                    return
                }
            }
            
            // Print raw response for debugging
            if let responseString = String(data: data, encoding: .utf8) {
                print("🔵 Company openings API response: \(responseString)")
            }
            
            // Decode company home response - using flexible decoding
            struct CompanyHomeResponse: Codable {
                let Status: String
                let Message: String
                let Company: CompanyInfo
                let Internship: [CompanyInternshipOpening]
            }
            
            struct CompanyInfo: Codable {
                let c_id: Int
                let c_name: String
            }
            
            let decoder = JSONDecoder()
            let decoded = try decoder.decode(CompanyHomeResponse.self, from: data)
            
            if decoded.Status.lowercased() == "success" {
                // Filter only approved internships
                self.internships = decoded.Internship.filter { 
                    $0.approval_status?.lowercased() == "approved" 
                }
            } else {
                errorMessage = decoded.Message
            }
        } catch {
            print("❌ Decoding error: \(error)")
            if let decodingError = error as? DecodingError {
                switch decodingError {
                case .keyNotFound(let key, let context):
                    errorMessage = "Missing field: \(key.stringValue). \(context.debugDescription)"
                case .typeMismatch(let type, let context):
                    errorMessage = "Type mismatch for \(type) at \(context.debugDescription)"
                case .valueNotFound(let type, let context):
                    errorMessage = "Missing value for \(type) at \(context.debugDescription)"
                case .dataCorrupted(let context):
                    errorMessage = "Data corrupted: \(context.debugDescription)"
                @unknown default:
                    errorMessage = "Failed to load openings: \(error.localizedDescription)"
                }
            } else {
                errorMessage = "Failed to load openings: \(error.localizedDescription)"
            }
        }
    }
    
    @MainActor
    private func applyForInternship(jobId: Int) async {
        guard let url = URL(string: "\(apiBase)/api/student/internship/apply") else {
            alertMessage = "Invalid apply URL"
            showAlert = true
            return
        }
        
        struct ApplyBody: Codable {
            let Reg_No: String
            let jobintern_id: Int
        }
        
        let body = ApplyBody(Reg_No: regNo, jobintern_id: jobId)
        
        do {
            let jsonData = try JSONEncoder().encode(body)
            
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = jsonData
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let http = response as? HTTPURLResponse,
               !(200...299).contains(http.statusCode) {
                alertMessage = "Server error: \(http.statusCode)"
                showAlert = true
                return
            }
            
            struct ApplyResponse: Codable {
                let Status: String
                let Message: String
            }
            
            if let decoded = try? JSONDecoder().decode(ApplyResponse.self, from: data) {
                alertMessage = decoded.Message
                
                if decoded.Status.lowercased() == "success" {
                    // Update the internship status
                    if let index = internships.firstIndex(where: { $0.jobintern_id == jobId }) {
                        internships[index].AlreadyApplied = true
                    }
                }
            } else {
                alertMessage = "Application submitted."
            }
            
            showAlert = true
        } catch {
            alertMessage = "Failed to apply: \(error.localizedDescription)"
            showAlert = true
        }
    }
}

// MARK: - Company Internship Opening Model
struct CompanyInternshipOpening: Codable, Identifiable {
    var id: Int { jobintern_id }
    
    let jobintern_id: Int
    let jobintern_title: String
    let job_description: String?
    let job_type: String?
    let job_location: String?
    let work_mode: String?
    let employment_type: String?
    let stipend_amount: Double?
    let estimated_duration_weeks: Int?
    let min_cgpa: Double?
    let Required_Semester: Int?
    let status: String?
    let approval_status: String?
    let approval_date: String?
    let deadline: String?
    let post_date: String?
    let image_url: String?
    
    let Skills: [CompanyOpeningSkill]?
    let CourseRequirements: [CompanyOpeningCourse]?
    let ApprovedBy: String?
    
    var AlreadyApplied: Bool = false
    
    enum CodingKeys: String, CodingKey {
        case jobintern_id
        case jobintern_title
        case job_description
        case job_type
        case job_location
        case work_mode
        case employment_type
        case stipend_amount
        case estimated_duration_weeks
        case min_cgpa
        case Required_Semester
        case status
        case approval_status
        case approval_date
        case deadline
        case post_date
        case image_url
        case Skills
        case CourseRequirements
        case ApprovedBy
    }
}

struct CompanyOpeningSkill: Codable, Identifiable {
    var id: String { skill_name + (language_or_framework ?? "") }
    
    let skill_name: String
    let language_or_framework: String?
    let required_count: Int?
}

struct CompanyOpeningCourse: Codable, Identifiable {
    var id: String { (Course_No ?? "") + (Course_Desc ?? "") }
    
    let Course_No: String?
    let Course_Desc: String?
    let Required_Grade: String?
}

// MARK: - Flow Layout for Skills
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.frames[index].minX, y: bounds.minY + result.frames[index].minY), proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize = .zero
        var frames: [CGRect] = []
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if currentX + size.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }
                
                frames.append(CGRect(x: currentX, y: currentY, width: size.width, height: size.height))
                lineHeight = max(lineHeight, size.height)
                currentX += size.width + spacing
            }
            
            self.size = CGSize(width: maxWidth, height: currentY + lineHeight)
        }
    }
}

struct DetailRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Text(value)
                    .font(.body)
            }
        }
    }
}

// MARK: - MAIN StudentCompanyView STRUCT
struct StudentCompanyView: View {
    let userId: Int
    let regNo: String
    let email: String?
    
    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
    
    @State private var showMenu = false
    @State private var searchText = ""
    
    @State private var companies: [StudentCompany] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var alertMessage: String?
    @State private var showAlert = false
    @State private var hasLoadedOnce = false // Track if we've attempted to load at least once
    @State private var loadTask: Task<Void, Never>? // Track the current load task
    @State private var showLogoutAlert = false
    @State private var showChangePasswordSheet = false
    @State private var showProfileSettingsSheet = false
    
    @Environment(\.dismiss) private var dismiss
    
    // For Company Details navigation
    @State private var selectedCompany: StudentCompany?
    @State private var showFeedbackSheet = false
    @State private var feedbackCompany: StudentCompany?
    
    // Feedback status tracking
    @State private var feedbackStatuses: [Int: FeedbackStatus] = [:] // companyId -> feedbackStatus
    
    var body: some View {
        ZStack {
            // Main Content
            VStack(spacing: 0) {
                header
                
                if isLoading {
                    Spacer()
                    ProgressView("Loading companies...")
                        .foregroundColor(.gray)
                    Spacer()
                } else if let errorMessage = errorMessage {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 50))
                            .foregroundColor(.orange)
                        Text(errorMessage)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                        
                        Button("Retry") {
                            Task {
                                await fetchCompanies()
                            }
                        }
                        .padding(.horizontal, 30)
                        .padding(.vertical, 10)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                    .padding()
                    Spacer()
                } else {
                    content
                }
            }
            .background(Color(white: 0.97).ignoresSafeArea())
            .disabled(showMenu)
            .blur(radius: showMenu ? 3 : 0)
            
            // Side Menu (using same as StudentHome)
            if showMenu {
                StudentSideMenuView(
                    showMenu: $showMenu,
                    email: email,
                    regNo: regNo,
                    onChangePassword: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showMenu = false
                        }
                        showChangePasswordSheet = true
                    },
                    onProfileSettings: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showMenu = false
                        }
                        showProfileSettingsSheet = true
                    },
                    onLogout: {
                        showLogoutAlert = true
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showMenu = false
                        }
                    }
                )
                .zIndex(1000)
                .transition(.move(edge: .leading))
                .animation(.easeInOut(duration: 0.3), value: showMenu)
            }
        }
        .task {
            // Only load on first appearance if we haven't loaded yet
            if !hasLoadedOnce {
            await fetchCompanies()
                // After loading companies, fetch feedback statuses
                await fetchAllFeedbackStatuses()
            }
        }
        .onAppear {
            // If we've already loaded once and view appears again, refresh
            if hasLoadedOnce && companies.isEmpty && errorMessage == nil {
                Task {
                    await fetchCompanies()
                    await fetchAllFeedbackStatuses()
                }
            }
        }
        .alert("Message", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage ?? "")
        }
        .alert("Logout", isPresented: $showLogoutAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Logout", role: .destructive) {
                handleLogout()
            }
        } message: {
            Text("Are you sure you want to logout?")
        }
        .sheet(isPresented: $showChangePasswordSheet) {
            StudentChangePasswordView(regNo: regNo)
        }
        .sheet(isPresented: $showProfileSettingsSheet) {
            StudentProfileSettingsView(regNo: regNo)
        }
        .sheet(item: $selectedCompany) { company in
            CompanyDetailView(company: company, regNo: regNo)
        }
        .sheet(isPresented: $showFeedbackSheet) {
            if let company = feedbackCompany {
                StudentFeedbackView(company: company, regNo: regNo)
                    .onDisappear {
                        // Refresh feedback status after feedback is submitted
                        if let company = feedbackCompany, let jobinternId = company.jobinternId {
                            Task {
                                await fetchFeedbackStatus(companyId: company.id, jobinternId: jobinternId)
                            }
                        }
                    }
            }
        }
    }
    
    // MARK: - Logout Handler
    private func handleLogout() {
        // Dismiss the current view to go back to login
        // This works with NavigationStack navigation
        dismiss()
    }
    
    private var header: some View {
        HStack {
            Button {
                withAnimation(.easeInOut(duration: 0.3)) {
                    showMenu.toggle()
                }
            } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(.black)
            }
            
            Spacer()
            
            Text("Companies")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.black)
            
            Spacer()
            
            Button {
                withAnimation(.easeInOut(duration: 0.3)) {
                    showMenu.toggle()
                }
            } label: {
            Circle()
                .fill(Color.blue)
                .overlay(
                    Text(studentInitial)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                )
                .frame(width: 32, height: 32)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    private var studentInitial: String {
        if let email = email, let first = email.first {
            return String(first).uppercased()
        }
        if let ch = regNo.first {
            return String(ch).uppercased()
        }
        return "S"
    }
    
    private var content: some View {
        VStack(spacing: 0) {
            searchBar
            
            if companies.isEmpty {
                emptyStateView
            } else {
                companiesListView
            }
        }
    }
    
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            TextField("Search companies...", text: $searchText)
                .font(.system(size: 14))
        }
        .padding(.horizontal, 12)
        .frame(height: 40)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.03), radius: 3, y: 1)
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "building.2")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("No Companies Found")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.gray)
            
            Text("There are currently no companies registered in the system.")
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Spacer()
        }
    }
    
    private var companiesListView: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(filteredCompanies) { company in
                    companyCard(company)
                        .onTapGesture {
                            selectedCompany = company
                        }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 20)
        }
    }
    
    private func companyCard(_ company: StudentCompany) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    // Company Name
                    Text(company.c_name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.blue)
                    
                    // Internship Status
                    Text("Internship Status: \(company.internshipStatus ?? "Not Applied")")
                        .font(.system(size: 13))
                        .foregroundColor(.blue)
                    
                    // Star Rating (always visible)
                    StarRatingView(hasSubmitted: feedbackStatuses[company.id]?.hasSubmitted ?? false)
                    
                    // Details Section
                    VStack(alignment: .leading, spacing: 6) {
                        // Email
                        if !company.c_email.isEmpty {
                            HStack(spacing: 6) {
                                Image(systemName: "envelope.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(.gray)
                                Text(company.c_email)
                                    .font(.system(size: 12))
                        .foregroundColor(.primary)
                            }
                        }
                    
                        // Location
                    if !company.c_address.isEmpty {
                            HStack(spacing: 6) {
                                Image(systemName: "building.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                            Text(company.c_address)
                                .font(.system(size: 12))
                                    .foregroundColor(.primary)
                        }
                    }
                    
                        // Focal Person
                        HStack(spacing: 6) {
                            Image(systemName: "person.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                            Text(company.c_focalperson.isEmpty ? "N/A" : company.c_focalperson)
                                .font(.system(size: 12))
                                .foregroundColor(.primary)
                        }
                    }
                }
                
                Spacer()
                
                // Company Logo on the right
                if let logoPath = company.c_logo, !logoPath.isEmpty,
                   let url = URL(string: apiBase + logoPath) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            ProgressView()
                                .frame(width: 60, height: 60)
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 60, height: 60)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        case .failure:
                            defaultLogo(company.c_name)
                        @unknown default:
                            defaultLogo(company.c_name)
                        }
                    }
                } else {
                    defaultLogo(company.c_name)
                }
            }
            
            // Action Buttons
            HStack(spacing: 12) {
                // View Openings Button (Green)
                Button {
                    selectedCompany = company
                } label: {
                    Text("View Openings")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.green)
                        .cornerRadius(8)
                }
                
                // Feedback Button (Blue/Grey based on status)
                Button {
                    feedbackCompany = company
                    showFeedbackSheet = true
                } label: {
                    Text("Feedback")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(feedbackButtonColor(for: company.internshipStatus))
                        .cornerRadius(8)
                }
                .disabled(company.internshipStatus?.lowercased() != "completed")
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    private func feedbackButtonColor(for status: String?) -> Color {
        guard let status = status?.lowercased() else { return .gray }
        return status == "completed" ? .blue : .gray
    }
    
    private func defaultLogo(_ companyName: String) -> some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(logoColor(for: companyName))
            .frame(width: 60, height: 60)
            .overlay(
                Text(companyName.prefix(4).uppercased())
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            )
    }
    
    private func logoColor(for companyName: String) -> Color {
        let colors: [Color] = [.blue, .green, .orange, .purple, .red, .indigo, .mint, .pink]
        let hash = companyName.hash
        let index = abs(hash) % colors.count
        return colors[index]
    }
    
    private var filteredCompanies: [StudentCompany] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return companies }
        
        return companies.filter { company in
            company.c_name.lowercased().contains(query) ||
            company.c_address.lowercased().contains(query) ||
            company.c_focalperson.lowercased().contains(query) ||
            company.c_email.lowercased().contains(query)
        }
    }
    
    // MARK: - API Integration
    @MainActor
    private func fetchCompanies() async {
        // Cancel any existing task
        loadTask?.cancel()
        
        // Create new task and store it
        loadTask = Task { @MainActor in
        isLoading = true
            // Only clear error message if this is not the first load attempt
            // On first load, we want to show loading, not error
            if hasLoadedOnce {
        errorMessage = nil
            }
        
            defer {
                isLoading = false
                hasLoadedOnce = true
            }
        
            // Try student controller path first (based on other student endpoints)
        guard let url = URL(string: "\(apiBase)/api/student/getAllCompanies") else {
                if !Task.isCancelled {
            errorMessage = "Invalid URL for companies"
                }
            return
        }
            
            print("🔵 Fetching companies from: \(url.absoluteString)")
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
                
                // Check if task was cancelled after getting response
                try Task.checkCancellation()
                
                // Print raw response for debugging
                if let responseString = String(data: data, encoding: .utf8) {
                    print("📦 Raw API Response: \(responseString)")
                }
            
            if let httpResponse = response as? HTTPURLResponse {
                    print("📊 HTTP Status Code: \(httpResponse.statusCode)")
                    
                switch httpResponse.statusCode {
                case 200:
                    // Try to decode as an array directly
                    do {
                        let decodedArray = try JSONDecoder().decode([StudentCompany].self, from: data)
                            // Map to ensure default status
                            let companiesWithStatus = decodedArray.map { company -> StudentCompany in
                                var updated = company
                                if updated.internshipStatus == nil {
                                    updated.internshipStatus = "Not Applied"
                                }
                                return updated
                            }
                            print("✅ Successfully decoded \(companiesWithStatus.count) companies")
                            self.companies = companiesWithStatus
                            
                            if decodedArray.isEmpty {
                                errorMessage = "No companies found"
                            }
                        } catch let decodeError {
                            print("❌ Decode error: \(decodeError)")
                            
                            // Try to parse as JSON to see the structure
                            if let json = try? JSONSerialization.jsonObject(with: data) {
                                print("📋 JSON structure: \(json)")
                                
                                // Check if it's an array directly
                                if let companiesArray = json as? [[String: Any]] {
                                    print("📋 Found array with \(companiesArray.count) items")
                                var parsedCompanies: [StudentCompany] = []
                                for companyDict in companiesArray {
                                    if let id = companyDict["c_id"] as? Int,
                                       let name = companyDict["c_name"] as? String {
                                        let email = companyDict["c_email"] as? String ?? ""
                                        let address = companyDict["c_address"] as? String ?? ""
                                        let focalPerson = companyDict["c_focalperson"] as? String ?? ""
                                        let logo = companyDict["c_logo"] as? String
                                            
                                            let status = companyDict["internshipStatus"] as? String ?? "Not Applied"
                                        
                                        parsedCompanies.append(StudentCompany(
                                            id: id,
                                            c_name: name,
                                            c_email: email,
                                            c_address: address,
                                            c_focalperson: focalPerson,
                                                c_logo: logo,
                                                internshipStatus: status
                                        ))
                                    }
                                }
                                    print("✅ Parsed \(parsedCompanies.count) companies manually")
                                self.companies = parsedCompanies
                                    
                                    if parsedCompanies.isEmpty {
                                        errorMessage = "No companies found"
                                    }
                                } else if let jsonDict = json as? [String: Any] {
                                    // Check if it's wrapped in an object
                                    if let companiesArray = jsonDict["companies"] as? [[String: Any]] {
                                        print("📋 Found companies in wrapper object: \(companiesArray.count) items")
                                var parsedCompanies: [StudentCompany] = []
                                for companyDict in companiesArray {
                                    if let id = companyDict["c_id"] as? Int,
                                       let name = companyDict["c_name"] as? String {
                                        let email = companyDict["c_email"] as? String ?? ""
                                        let address = companyDict["c_address"] as? String ?? ""
                                        let focalPerson = companyDict["c_focalperson"] as? String ?? ""
                                        let logo = companyDict["c_logo"] as? String
                                                let status = companyDict["internshipStatus"] as? String ?? "Not Applied"
                                        
                                        parsedCompanies.append(StudentCompany(
                                            id: id,
                                            c_name: name,
                                            c_email: email,
                                            c_address: address,
                                            c_focalperson: focalPerson,
                                                    c_logo: logo,
                                                    internshipStatus: status
                                        ))
                                    }
                                }
                                        print("✅ Parsed \(parsedCompanies.count) companies from wrapper")
                                self.companies = parsedCompanies
                                        
                                        if parsedCompanies.isEmpty {
                                            errorMessage = "No companies found"
                                        }
                            } else {
                                        if !Task.isCancelled {
                                            errorMessage = "Unexpected API response format. Expected array or companies key."
                                            print("❌ Unexpected JSON structure: \(jsonDict.keys)")
                                        }
                            }
                        } else {
                                    if !Task.isCancelled {
                            errorMessage = "Failed to parse JSON response"
                                        print("❌ JSON is not array or dictionary")
                                    }
                                }
                            } else {
                                if !Task.isCancelled {
                                    errorMessage = "Failed to parse JSON response: \(decodeError.localizedDescription)"
                                }
                        }
                    }
                    
                case 404:
                        if !Task.isCancelled {
                    errorMessage = "No companies found"
                    self.companies = []
                            print("⚠️ API returned 404 - No companies found")
                        }
                    
                default:
                        if !Task.isCancelled {
                            if let responseString = String(data: data, encoding: .utf8) {
                                errorMessage = "Server error: \(httpResponse.statusCode) - \(responseString)"
                            } else {
                    errorMessage = "Server error: \(httpResponse.statusCode)"
                }
                            print("❌ Server error: \(httpResponse.statusCode)")
                        }
                    }
                }
            } catch let error as URLError {
                // Handle cancellation separately - don't show error for cancelled requests
                if error.code == .cancelled || Task.isCancelled {
                    print("⚠️ Request was cancelled")
                    // Don't set error message for cancellation
                    return
                }
                // Only show error for real network failures
                if !Task.isCancelled {
                    errorMessage = "Failed to load companies: \(error.localizedDescription)"
                    print("❌ Network error: \(error.localizedDescription)")
            }
        } catch {
                // Handle other errors, but check for cancellation first
                if Task.isCancelled {
                    print("⚠️ Task was cancelled")
                    return
                }
            errorMessage = "Failed to load companies: \(error.localizedDescription)"
                print("❌ Error: \(error.localizedDescription)")
        }
        }
        
        // Wait for the task to complete (but don't throw if cancelled)
        _ = await loadTask?.value
    }
    
    // MARK: - Feedback Status API
    
    struct FeedbackStatus: Codable {
        let hasSubmitted: Bool
        let feedbackId: Int?
        let feedbackStatus: String?
        let feedbackDate: String?
        
        enum CodingKeys: String, CodingKey {
            case hasSubmitted = "HasSubmitted"
            case feedbackId = "feedback_id"
            case feedbackStatus = "feedback_status"
            case feedbackDate = "feedback_date"
        }
    }
    
    @MainActor
    private func fetchAllFeedbackStatuses() async {
        // Fetch feedback status for each company that has a jobinternId
        for company in companies {
            if let jobinternId = company.jobinternId {
                await fetchFeedbackStatus(companyId: company.id, jobinternId: jobinternId)
            } else {
                // Try to get jobinternId from company internships
                if let jobinternId = await getJobinternIdForCompany(companyId: company.id) {
                    // Update company with jobinternId
                    if let index = companies.firstIndex(where: { $0.id == company.id }) {
                        companies[index].jobinternId = jobinternId
                    }
                    await fetchFeedbackStatus(companyId: company.id, jobinternId: jobinternId)
                }
            }
        }
    }
    
    @MainActor
    private func getJobinternIdForCompany(companyId: Int) async -> Int? {
        // Fetch company internships to find the one the student applied to
        guard let url = URL(string: "\(apiBase)/api/company/home/\(companyId)") else {
            return nil
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            if let http = response as? HTTPURLResponse,
               !(200...299).contains(http.statusCode) {
                return nil
            }
            
            struct CompanyHomeResponse: Codable {
                let Status: String
                let Internship: [InternshipInfo]
            }
            
            struct InternshipInfo: Codable {
                let jobintern_id: Int
            }
            
            let decoded = try JSONDecoder().decode(CompanyHomeResponse.self, from: data)
            
            if decoded.Status.lowercased() == "success" {
                // Check each internship to see if student applied
                for internship in decoded.Internship {
                    // Check if student has applied to this internship
                    if await hasStudentApplied(jobinternId: internship.jobintern_id) {
                        return internship.jobintern_id
                    }
                }
            }
        } catch {
            print("Error fetching company internships: \(error)")
        }
        
        return nil
    }
    
    @MainActor
    private func hasStudentApplied(jobinternId: Int) async -> Bool {
        guard let url = URL(string: "\(apiBase)/api/company/internship/applicants/\(jobinternId)") else {
            return false
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            if let http = response as? HTTPURLResponse,
               !(200...299).contains(http.statusCode) {
                return false
            }
            
            // Check if student's regNo is in the applicants list
            if let jsonArray = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
                for applicant in jsonArray {
                    if let regNoFromApi = applicant["Reg_No"] as? String,
                       regNoFromApi == regNo {
                        return true
                    }
                }
            }
        } catch {
            print("Error checking application: \(error)")
        }
        
        return false
    }
    
    @MainActor
    private func fetchFeedbackStatus(companyId: Int, jobinternId: Int) async {
        guard let url = URL(string: "\(apiBase)/api/student/getFeedbackStatus/\(regNo)/\(jobinternId)") else {
            return
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            if let http = response as? HTTPURLResponse,
               !(200...299).contains(http.statusCode) {
                return
            }
            
            let decoder = JSONDecoder()
            let status = try decoder.decode(FeedbackStatus.self, from: data)
            
            feedbackStatuses[companyId] = status
        } catch {
            print("Error fetching feedback status: \(error)")
        }
    }
}

// MARK: - Star Rating View
struct StarRatingView: View {
    let hasSubmitted: Bool
    private let maxStars = 5
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<maxStars, id: \.self) { index in
                Image(systemName: hasSubmitted ? "star.fill" : "star")
                    .font(.system(size: 12))
                    .foregroundColor(hasSubmitted ? .yellow : .gray.opacity(0.3))
            }
            
            Text(hasSubmitted ? "Rated" : "Not Rated")
                .font(.system(size: 11))
                .foregroundColor(.gray)
                .padding(.leading, 4)
        }
    }
}
