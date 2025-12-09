

import SwiftUI

// MARK: - API MODELS

struct StudentMatchedInternshipsResponse: Codable {
    let Status: String
    let Message: String
    let IsEligible: Bool
    let CGPA: Double?
    let Semester: Int?
    let MatchedCount: Int
    let Internships: [StudentInternship]
}

struct StudentInternship: Codable, Identifiable {
    var id: Int { jobintern_id }

    let jobintern_id: Int
    let jobintern_title: String
    let job_description: String?
    let job_location: String?
    let work_mode: String?
    let employment_type: String?
    let stipend_amount: Double?
    let deadline: String?
    let image_url: String?
    let min_cgpa: Double?
    let Required_Semester: Int?

    let CompanyName: String?
    let CompanyLogo: String?

    let CGPA_OK: Bool
    let Semester_OK: Bool
    let MatchedSkills: [String]
    let MissingSkills: [String]
    let MatchedCourses: [StudentMatchedCourse]
    let MissingCourses: [StudentMatchedCourse]

    var AlreadyApplied: Bool
}

struct StudentMatchedCourse: Codable, Identifiable {
    var id: String {
        (Course_No ?? "") + (Course_Desc ?? "") + (Student_Grade ?? "")
    }

    let Course_No: String?
    let Course_Desc: String?
    let Required_Grade: String?
    let Student_Grade: String?
}

// MARK: - VIEW

struct StudentHome: View {

    let userId: Int
    let regNo: String
    let email: String?

    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"

    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var response: StudentMatchedInternshipsResponse?
    @State private var internships: [StudentInternship] = []
    @State private var searchText = ""

    @State private var alertMessage: String?
    @State private var showAlert = false

    var body: some View {
        VStack(spacing: 0) {
            header

            if isLoading {
                Spacer()
                ProgressView()
                Spacer()
            } else if let errorMessage {
                Spacer()
                Text(errorMessage)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding()
                Spacer()
            } else {
                content
            }
        }
        .background(Color(white: 0.97).ignoresSafeArea())
        .task {
            await fetchInternships()
        }
        .alert("Message", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage ?? "")
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Button {
                // TODO: open drawer
            } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(.black)
            }

            Spacer()

            Text("Student Home")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.black)

            Spacer()

            Circle()
                .fill(Color.mint)
                .overlay(
                    Text(studentInitial)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                )
                .frame(width: 32, height: 32)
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

    // MARK: - Main content

    private var content: some View {
        VStack(spacing: 0) {
            searchBar

            ScrollView {
                VStack(spacing: 16) {

                    if let resp = response {
                        eligibilityBanner(resp)
                    }

                    ForEach(filteredInternships) { item in
                        internshipCard(item)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 80) // for fake tab bar
            }

            bottomBar
        }
    }

    // MARK: - Search bar

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            TextField("Search for internships...", text: $searchText)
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

    // MARK: - Eligibility banner

    private func eligibilityBanner(_ resp: StudentMatchedInternshipsResponse) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: resp.IsEligible ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                .foregroundColor(resp.IsEligible ? .green : .orange)
                .font(.system(size: 20))

            VStack(alignment: .leading, spacing: 4) {
                Text(resp.Message)
                    .font(.system(size: 13, weight: .semibold))
                HStack {
                    if let cgpa = resp.CGPA {
                        Text("CGPA: \(String(format: "%.2f", cgpa))")
                    }
                    if let sem = resp.Semester {
                        Text("Semester: \(sem)")
                    }
                }
                .font(.system(size: 11))
                .foregroundColor(.gray)
            }

            Spacer()
        }
        .padding(10)
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.03), radius: 3, y: 1)
    }

    // MARK: - Internship card

    private func internshipCard(_ item: StudentInternship) -> some View {
        VStack(alignment: .leading, spacing: 8) {

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.jobintern_title)
                        .font(.system(size: 15, weight: .semibold))

                    if let company = item.CompanyName {
                        Text(company)
                            .font(.system(size: 13))
                            .foregroundColor(.blue)
                    }

                    HStack(spacing: 4) {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.system(size: 12))
                        Text(item.job_location ?? "")
                            .font(.system(size: 12))
                    }
                    .foregroundColor(.gray)
                }

                Spacer()

                if let logoPath = item.CompanyLogo,
                   !logoPath.isEmpty,
                   let url = URL(string: apiBase + logoPath) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            ProgressView()
                                .frame(width: 40, height: 40)
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFit()
                                .frame(width: 40, height: 40)
                                .cornerRadius(6)
                        case .failure:
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 40, height: 40)
                        @unknown default:
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 40, height: 40)
                        }
                    }
                } else {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 40, height: 40)
                }
            }

            if let desc = item.job_description, !desc.isEmpty {
                HStack(alignment: .top, spacing: 6) {
                    Text("📝")
                    Text("Description: \(desc)")
                        .font(.system(size: 12))
                }
                .foregroundColor(.black)
            }

            if !item.MatchedSkills.isEmpty {
                HStack(alignment: .top, spacing: 6) {
                    Text("🎯")
                    Text("Skills: \(item.MatchedSkills.joined(separator: ", "))")
                        .font(.system(size: 12))
                }
                .foregroundColor(.black)
            }

            if !item.MatchedCourses.isEmpty {
                let descs = item.MatchedCourses
                    .compactMap { $0.Course_Desc }
                    .joined(separator: ", ")

                if !descs.isEmpty {
                    HStack(alignment: .top, spacing: 6) {
                        Text("📚")
                        Text("Courses: \(descs)")
                            .font(.system(size: 12))
                    }
                    .foregroundColor(.black)
                }
            }

            if let deadline = item.deadline {
                HStack(spacing: 6) {
                    Text("⏰")
                    Text("Deadline: \(formatDate(deadline))")
                        .font(.system(size: 12))
                }
                .foregroundColor(.black)
            }

            // Button
            Button {
                if item.AlreadyApplied {
                    alertMessage = "You have already applied for this internship."
                    showAlert = true
                } else {
                    Task { await applyForInternship(jobId: item.jobintern_id) }
                }
            } label: {
                Text(item.AlreadyApplied ? "Applied" : "Apply Now")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(item.AlreadyApplied ? Color.gray : Color.green)
                    .cornerRadius(6)
            }
            .disabled(item.AlreadyApplied)

        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }

    // MARK: - Bottom bar (fake tab bar, non-functional for now)

    private var bottomBar: some View {
        HStack {
            VStack {
                Image(systemName: "house.fill")
                Text("Home")
            }
            .font(.system(size: 11))
            .foregroundColor(.blue)
            .frame(maxWidth: .infinity)

            VStack {
                Image(systemName: "building.2")
                Text("Companies")
            }
            .font(.system(size: 11))
            .foregroundColor(.gray)
            .frame(maxWidth: .infinity)

            VStack {
                Image(systemName: "bell")
                Text("Notifications")
            }
            .font(.system(size: 11))
            .foregroundColor(.gray)
            .frame(maxWidth: .infinity)
        }
        .padding(.top, 6)
        .padding(.bottom, 8)
        .background(Color.white.shadow(color: Color.black.opacity(0.05), radius: 4, y: -2))
    }

    // MARK: - Helpers

    private var filteredInternships: [StudentInternship] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return internships }
        let lower = q.lowercased()
        return internships.filter {
            $0.jobintern_title.lowercased().contains(lower) ||
            ($0.CompanyName ?? "").lowercased().contains(lower)
        }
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

    @MainActor
    private func fetchInternships() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        guard let url = URL(string: "\(apiBase)/api/student/matched-internships/\(regNo)") else {
            errorMessage = "Invalid URL"
            return
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)

            if let http = response as? HTTPURLResponse,
               !(200...299).contains(http.statusCode) {
                errorMessage = "Server error: \(http.statusCode)"
                return
            }

            let decoded = try JSONDecoder().decode(StudentMatchedInternshipsResponse.self, from: data)
            self.response = decoded
            self.internships = decoded.Internships

        } catch {
            errorMessage = "Failed to load internships: \(error.localizedDescription)"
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

            // generic response: Status + Message
            struct ApplyResponse: Codable {
                let Status: String
                let Message: String
            }

            if let decoded = try? JSONDecoder().decode(ApplyResponse.self, from: data) {
                alertMessage = decoded.Message

                if decoded.Status.lowercased() == "success" {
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




 
