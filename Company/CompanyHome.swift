////
////  CompanyHome.swift
////  FYPILOMS
////
////  Created by Malik Zeeshan on 24/11/2025.
////
//
//import SwiftUI
//
//// MARK: - API Models (match JSON keys from /api/company/home/{companyId})
//
//struct CompanyHomeResponse: Codable {
//    let Message: String
//    let Status: String
//    let Company: CompanySummary
//    let Internship: [CompanyInternship]
//}
//
//struct CompanySummary: Codable {
//    let c_id: Int
//    let c_name: String
//    let c_email: String
//    let c_address: String?
//    let c_logo: String?
//}
//
//struct CompanyInternship: Codable, Identifiable {
//    var id: Int { jobintern_id }
//
//    let jobintern_id: Int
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
//    let status: String?
//    let approval_status: String?
//    let approval_date: String?
//    let deadline: String?
//    let post_date: String?
//    let image_url: String?
//
//    let Skills: [CompanySkill]
//    let CourseRequirements: [CompanyCourseRequirement]
//    let ApprovedBy: String?
//}
//
//struct CompanySkill: Codable, Identifiable {
//    var id: String { skill_name + (language_or_framework ?? "") }
//
//    let skill_name: String
//    let language_or_framework: String?
//    let required_count: Int?
//}
//
//struct CompanyCourseRequirement: Codable, Identifiable {
//    var id: String { (Course_No ?? "") + (Course_Desc ?? "") }
//
//    let Course_No: String?
//    let Course_Desc: String?
//    let Required_Grade: String?
//}
//
//// MARK: - View
//
//struct CompanyHome: View {
//
//    // passed from Login route
//    let userId: Int
//    let companyId: Int
//    let email: String?
//
//    // UI state
//    @State private var isLoading = true
//    @State private var errorMessage: String?
//    @State private var dashboard: CompanyHomeResponse?
//    @State private var searchText = ""
//
//    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
//
//    var body: some View {
//        VStack(spacing: 0) {
//            header
//
//            if isLoading {
//                Spacer()
//                ProgressView()
//                Spacer()
//            } else if let errorMessage {
//                Spacer()
//                Text(errorMessage)
//                    .foregroundColor(.red)
//                    .multilineTextAlignment(.center)
//                    .padding()
//                Spacer()
//            } else if let dashboard {
//                ScrollView {
//                    VStack(spacing: 16) {
//                        welcomeCard(company: dashboard.Company)
//
//                        searchBar
//
//                        overviewCard(internships: dashboard.Internship)
//
//                        ForEach(filteredInternships(from: dashboard.Internship)) { internship in
//                            internshipCard(internship)
//                        }
//                    }
//                    .padding(.horizontal, 16)
//                    .padding(.top, 16)
//                    .padding(.bottom, 8)
//                }
//            } else {
//                Spacer()
//                Text("No data.")
//                Spacer()
//            }
//        }
//        .background(Color(white: 0.97).ignoresSafeArea())
//        .task {
//            await fetchDashboard()
//        }
//    }
//
//    // MARK: - Header
//
//    private var header: some View {
//        HStack {
//            Button(action: {
//                // TODO: open side menu
//            }) {
//                Image(systemName: "line.3.horizontal")
//                    .font(.system(size: 22, weight: .medium))
//                    .foregroundColor(.black)
//            }
//
//            Spacer()
//
//            VStack(spacing: 2) {
//                Text(dashboard?.Company.c_name ?? "Company Home")
//                    .font(.system(size: 18, weight: .semibold))
//                    .foregroundColor(.black)
//
//                Text(dashboard?.Company.c_email ?? email ?? "")
//                    .font(.system(size: 11))
//                    .foregroundColor(.gray)
//            }
//
//            Spacer()
//
//            if let logoPath = dashboard?.Company.c_logo,
//               !logoPath.isEmpty,
//               let url = URL(string: apiBase + logoPath) {
//                AsyncImage(url: url) { phase in
//                    switch phase {
//                    case .empty:
//                        ProgressView()
//                            .frame(width: 32, height: 32)
//                    case .success(let image):
//                        image
//                            .resizable()
//                            .scaledToFill()
//                            .frame(width: 32, height: 32)
//                            .clipShape(Circle())
//                    case .failure:
//                        placeholderLogo
//                    @unknown default:
//                        placeholderLogo
//                    }
//                }
//            } else {
//                placeholderLogo
//            }
//        }
//        .padding(.horizontal, 16)
//        .padding(.vertical, 12)
//        .background(Color.white)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    private var placeholderLogo: some View {
//        Circle()
//            .fill(Color.gray.opacity(0.3))
//            .overlay(
//                Text(initialsText)
//                    .font(.system(size: 12, weight: .bold))
//                    .foregroundColor(.white)
//            )
//            .frame(width: 32, height: 32)
//    }
//
//    private var initialsText: String {
//        if let name = dashboard?.Company.c_name, !name.isEmpty {
//            let comps = name.split(separator: " ")
//            let initials = comps.prefix(2).compactMap { $0.first }.map { String($0) }
//            return initials.joined().uppercased()
//        }
//        if let email = email, let first = email.first {
//            return String(first).uppercased()
//        }
//        return "C"
//    }
//
//    // MARK: - Welcome card
//
//    private func welcomeCard(company: CompanySummary) -> some View {
//        VStack(alignment: .leading, spacing: 6) {
//            Text("Welcome, \(company.c_name)")
//                .font(.system(size: 16, weight: .semibold))
//
//            Text("User ID: \(userId)")
//                .font(.system(size: 12))
//                .foregroundColor(.gray)
//
//            if let address = company.c_address, !address.isEmpty {
//                Text("Address: \(address)")
//                    .font(.system(size: 12))
//                    .foregroundColor(.gray)
//            }
//        }
//        .padding(12)
//        .frame(maxWidth: .infinity, alignment: .leading)
//        .background(Color.white)
//        .cornerRadius(10)
//        .shadow(color: Color.black.opacity(0.04), radius: 3, y: 1)
//    }
//
//    // MARK: - Search Bar
//
//    private var searchBar: some View {
//        HStack {
//            Image(systemName: "magnifyingglass")
//                .foregroundColor(.gray)
//            TextField("Search internships...", text: $searchText)
//                .font(.system(size: 14))
//        }
//        .padding(.horizontal, 12)
//        .frame(height: 40)
//        .background(Color.white)
//        .cornerRadius(20)
//        .shadow(color: Color.black.opacity(0.03), radius: 3, y: 1)
//    }
//
//    // MARK: - Overview
//
//    private func overviewCard(internships: [CompanyInternship]) -> some View {
//        let totalPosted = internships.count
//        let approvedActive = internships.filter {
//            ($0.status ?? "").lowercased() == "active" &&
//            ($0.approval_status ?? "").lowercased() == "approved"
//        }.count
//        let pending = internships.filter {
//            ($0.approval_status ?? "").lowercased() == "pending"
//        }.count
//        let rejected = internships.filter {
//            ($0.approval_status ?? "").lowercased() == "rejected"
//        }.count
//
//        return VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                Spacer()
//                Text("Internship Overview")
//                    .font(.system(size: 16, weight: .semibold))
//                    .foregroundColor(Color.blue)
//                Spacer()
//            }
//
//            statRow(title: "Total Posted", value: totalPosted, color: .black)
//            statRow(title: "Approved & Active", value: approvedActive, color: .green)
//            statRow(title: "Pending", value: pending, color: .orange)
//            statRow(title: "Rejected", value: rejected, color: .red)
//        }
//        .padding(16)
//        .background(Color.white)
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    private func statRow(title: String, value: Int, color: Color) -> some View {
//        HStack {
//            Text(title)
//                .font(.system(size: 14))
//                .foregroundColor(.gray)
//            Spacer()
//            Text("\(value)")
//                .font(.system(size: 16, weight: .semibold))
//                .foregroundColor(color)
//        }
//    }
//
//    // MARK: - Internship Card
//
//    private func internshipCard(_ item: CompanyInternship) -> some View {
//        VStack(alignment: .leading, spacing: 8) {
//            // Title + type + location
//            Text(item.jobintern_title)
//                .font(.system(size: 15, weight: .semibold))
//                .foregroundColor(.black)
//
//            Text("\(item.job_type ?? "internship") • \(item.job_location ?? "")")
//                .font(.system(size: 12))
//                .foregroundColor(.gray)
//
//            HStack {
//                Text("Status: \(item.status ?? "-")")
//                    .font(.system(size: 13, weight: .medium))
//                    .foregroundColor(.green)
//
//                Spacer()
//
//                Text("Approval: \(item.approval_status ?? "-")")
//                    .font(.system(size: 13, weight: .medium))
//                    .foregroundColor(.blue)
//            }
//
//            if let weeks = item.estimated_duration_weeks {
//                Text("Duration: \(weeks) wks")
//                    .font(.system(size: 12))
//                    .foregroundColor(.gray)
//            }
//
//            if let approvedBy = item.ApprovedBy {
//                Text("Approved by: \(approvedBy)")
//                    .font(.system(size: 11))
//                    .foregroundColor(.gray)
//            }
//
//            Divider()
//                .padding(.vertical, 4)
//
//            // Tech requirements
//            if !item.Skills.isEmpty {
//                Text("Tech Requirements :")
//                    .font(.system(size: 13, weight: .semibold))
//                    .foregroundColor(.black)
//
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(item.Skills) { skill in
//                        HStack {
//                            Text(skill.skill_name)
//                                .font(.system(size: 12))
//                            Spacer()
//                            if let count = skill.required_count {
//                                Text("\(count)")
//                                    .font(.system(size: 12, weight: .semibold))
//                            }
//                        }
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.blue.opacity(0.06))
//                        .cornerRadius(6)
//                    }
//                }
//            }
//
//            // Course requirements
//            if !item.CourseRequirements.isEmpty {
//                Text("Course Requirements :")
//                    .font(.system(size: 13, weight: .semibold))
//                    .foregroundColor(.black)
//                    .padding(.top, 6)
//
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(item.CourseRequirements) { course in
//                        HStack {
//                            Text(course.Course_Desc ?? "")
//                                .font(.system(size: 12))
//                            Spacer()
//                            Text(course.Required_Grade ?? "")
//                                .font(.system(size: 12, weight: .bold))
//                        }
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.blue.opacity(0.06))
//                        .cornerRadius(6)
//                    }
//                }
//            }
//
//            // Buttons
//            HStack(spacing: 8) {
//                Button("Applicants") {
//                    // TODO: hit /company/internship/applicants/{jobintern_id}
//                }
//                .buttonStyle(CompanyPrimaryButtonStyle())
//
//                Button("Edit") {
//                    // TODO: open edit screen for this internship
//                }
//                .buttonStyle(CompanySecondaryButtonStyle())
//
//                Button("View Scheduled") {
//                    // TODO: open scheduled interviews view
//                }
//                .buttonStyle(CompanySecondaryDisabledButtonStyle())
//            }
//            .padding(.top, 8)
//        }
//        .padding(16)
//        .background(Color.white)
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    // MARK: - Helpers
//
//    private func filteredInternships(from list: [CompanyInternship]) -> [CompanyInternship] {
//        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else {
//            return list
//        }
//        let query = searchText.lowercased()
//        return list.filter { $0.jobintern_title.lowercased().contains(query) }
//    }
//
//    @MainActor
//    private func fetchDashboard() async {
//        isLoading = true
//        errorMessage = nil
//        defer { isLoading = false }
//
//        guard let url = URL(string: "\(apiBase)/api/company/home/\(companyId)") else {
//            errorMessage = "Invalid URL"
//            return
//        }
//
//        do {
//            let (data, response) = try await URLSession.shared.data(from: url)
//
//            if let http = response as? HTTPURLResponse,
//               !(200...299).contains(http.statusCode) {
//                errorMessage = "Server error: \(http.statusCode)"
//                return
//            }
//
//            let decoded = try JSONDecoder().decode(CompanyHomeResponse.self, from: data)
//
//            if decoded.Status.lowercased() != "success" {
//                errorMessage = decoded.Message
//                return
//            }
//
//            dashboard = decoded
//
//        } catch {
//            errorMessage = "Failed to load data: \(error.localizedDescription)"
//        }
//    }
//}
//
//// MARK: - Button Styles
//
//struct CompanyPrimaryButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .font(.system(size: 13, weight: .semibold))
//            .foregroundColor(.white)
//            .padding(.horizontal, 12)
//            .padding(.vertical, 8)
//            .background(Color.green.opacity(configuration.isPressed ? 0.8 : 1.0))
//            .cornerRadius(8)
//    }
//}
//
//struct CompanySecondaryButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .font(.system(size: 13, weight: .semibold))
//            .foregroundColor(.white)
//            .padding(.horizontal, 16)
//            .padding(.vertical, 8)
//            .background(Color.blue.opacity(configuration.isPressed ? 0.8 : 1.0))
//            .cornerRadius(8)
//    }
//}
//
//struct CompanySecondaryDisabledButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .font(.system(size: 13, weight: .semibold))
//            .foregroundColor(.white)
//            .padding(.horizontal, 12)
//            .padding(.vertical, 8)
//            .background(Color.gray.opacity(configuration.isPressed ? 0.7 : 0.9))
//            .cornerRadius(8)
//    }
//}
//
//
//  CompanyHome.swift
//  FYPILOMS
//
//  Created by Malik Zeeshan on 24/11/2025.
//
//
//  CompanyHome.swift
//  FYPILOMS
//
//  Created by Malik Zeeshan on 24/11/2025.
//








//
//
//import SwiftUI
//
//// MARK: - API Models (match JSON keys from /api/company/home/{companyId})
//
//struct CompanyHomeResponse: Codable {
//    let Message: String
//    let Status: String
//    let Company: CompanySummary
//    let Internship: [CompanyInternship]
//}
//
//struct CompanySummary: Codable {
//    let c_id: Int
//    let c_name: String
//    let c_email: String
//    let c_address: String?
//    let c_logo: String?
//}
//
//struct CompanyInternship: Codable, Identifiable {
//    var id: Int { jobintern_id }
//
//    let jobintern_id: Int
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
//    let status: String?
//    let approval_status: String?
//    let approval_date: String?
//    let deadline: String?
//    let post_date: String?
//    let image_url: String?
//
//    let Skills: [CompanySkill]
//    let CourseRequirements: [CompanyCourseRequirement]
//    let ApprovedBy: String?
//}
//
//struct CompanySkill: Codable, Identifiable {
//    var id: String { skill_name + (language_or_framework ?? "") }
//
//    let skill_name: String
//    let language_or_framework: String?
//    let required_count: Int?
//}
//
//struct CompanyCourseRequirement: Codable, Identifiable {
//    var id: String { (Course_No ?? "") + (Course_Desc ?? "") }
//
//    let Course_No: String?
//    let Course_Desc: String?
//    let Required_Grade: String?
//}
//
//// MARK: - Tab Enum
//
//enum CompanyTab {
//    case home
//    case internships
//    case internees
//}
//
//// MARK: - View
//
//struct CompanyHome: View {
//
//    // passed from Login route
//    let userId: Int
//    let companyId: Int
//    let email: String?
//
//    // UI state
//    @State private var isLoading = true
//    @State private var errorMessage: String?
//    @State private var dashboard: CompanyHomeResponse?
//    @State private var searchText = ""
//
//    // bottom tabs
//    @State private var selectedTab: CompanyTab = .home
//    @State private var navigateToPosting = false
//
//
//    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
//
//    var body: some View {
//        VStack(spacing: 0) {
//            header
//
//            // main content for selected tab
//            mainContent
//
//            bottomTabBar
//        }
//        .background(Color(white: 0.97).ignoresSafeArea())
//        .task {
//            await fetchDashboard()
//        }
//    }
//
//    // MARK: - Header
//
//    private var header: some View {
//        HStack {
//            Button(action: {
//                // TODO: open side menu
//            }) {
//                Image(systemName: "line.3.horizontal")
//                    .font(.system(size: 22, weight: .medium))
//                    .foregroundColor(.black)
//            }
//
//            Spacer()
//
//            VStack(spacing: 2) {
//                Text(dashboard?.Company.c_name ?? "Company Home")
//                    .font(.system(size: 18, weight: .semibold))
//                    .foregroundColor(.black)
//
//                Text(dashboard?.Company.c_email ?? email ?? "")
//                    .font(.system(size: 11))
//                    .foregroundColor(.gray)
//            }
//
//            Spacer()
//
//            if let logoPath = dashboard?.Company.c_logo,
//               !logoPath.isEmpty,
//               let url = URL(string: apiBase + logoPath) {
//                AsyncImage(url: url) { phase in
//                    switch phase {
//                    case .empty:
//                        ProgressView()
//                            .frame(width: 32, height: 32)
//                    case .success(let image):
//                        image
//                            .resizable()
//                            .scaledToFill()
//                            .frame(width: 32, height: 32)
//                            .clipShape(Circle())
//                    case .failure:
//                        placeholderLogo
//                    @unknown default:
//                        placeholderLogo
//                    }
//                }
//            } else {
//                placeholderLogo
//            }
//        }
//        .padding(.horizontal, 16)
//        .padding(.vertical, 12)
//        .background(Color.white)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    private var placeholderLogo: some View {
//        Circle()
//            .fill(Color.gray.opacity(0.3))
//            .overlay(
//                Text(initialsText)
//                    .font(.system(size: 12, weight: .bold))
//                    .foregroundColor(.white)
//            )
//            .frame(width: 32, height: 32)
//    }
//
//    private var initialsText: String {
//        if let name = dashboard?.Company.c_name, !name.isEmpty {
//            let comps = name.split(separator: " ")
//            let initials = comps.prefix(2).compactMap { $0.first }.map { String($0) }
//            return initials.joined().uppercased()
//        }
//        if let email = email, let first = email.first {
//            return String(first).uppercased()
//        }
//        return "C"
//    }
//
//    // MARK: - MAIN CONTENT SWITCH
//
//    @ViewBuilder
//    private var mainContent: some View {
//        switch selectedTab {
//        case .home:
//            homeTabContent
//        case .internships:
//            internshipsTabContent
//        case .internees:
//            interneesTabContent
//        }
//    }
//
//    // MARK: - HOME TAB CONTENT (existing dashboard)
//
//    private var homeTabContent: some View {
//        Group {
//            if isLoading {
//                Spacer()
//                ProgressView()
//                Spacer()
//            } else if let errorMessage {
//                Spacer()
//                Text(errorMessage)
//                    .foregroundColor(.red)
//                    .multilineTextAlignment(.center)
//                    .padding()
//                Spacer()
//            } else if let dashboard {
//                ScrollView {
//                    VStack(spacing: 16) {
//                        welcomeCard(company: dashboard.Company)
//
//                        searchBar
//
//                        overviewCard(internships: dashboard.Internship)
//
//                        ForEach(filteredInternships(from: dashboard.Internship)) { internship in
//                            internshipCard(internship)
//                        }
//                    }
//                    .padding(.horizontal, 16)
//                    .padding(.top, 16)
//                    .padding(.bottom, 8)
//                }
//            } else {
//                Spacer()
//                Text("No data.")
//                Spacer()
//            }
//        }
//    }
//
//    // MARK: - INTERNSHIPS TAB CONTENT
//
//    private var internshipsTabContent: some View {
//        // later you can reuse same list but maybe different filters/edit/post
//        VStack {
//            if let dashboard {
//                ScrollView {
//                    VStack(spacing: 12) {
//                        // simple list for now
//                        ForEach(dashboard.Internship) { internship in
//                            internshipCard(internship)
//                        }
//                    }
//                    .padding(.horizontal, 16)
//                    .padding(.top, 16)
//                }
//            } else if isLoading {
//                Spacer()
//                ProgressView()
//                Spacer()
//            } else {
//                Spacer()
//                Text("No internships found.")
//                    .foregroundColor(.gray)
//                Spacer()
//            }
//        }
//    }
//
//    // MARK: - INTERNEES TAB CONTENT (placeholder)
//
//    private var interneesTabContent: some View {
//        VStack {
//            Spacer()
//            Text("Internees screen coming soon")
//                .font(.system(size: 14))
//                .foregroundColor(.gray)
//            Spacer()
//        }
//    }
//
//    // MARK: - Welcome card
//
//    private func welcomeCard(company: CompanySummary) -> some View {
//        VStack(alignment: .leading, spacing: 6) {
//            Text("Welcome, \(company.c_name)")
//                .font(.system(size: 16, weight: .semibold))
//
//            Text("User ID: \(userId)")
//                .font(.system(size: 12))
//                .foregroundColor(.gray)
//
//            if let address = company.c_address, !address.isEmpty {
//                Text("Address: \(address)")
//                    .font(.system(size: 12))
//                    .foregroundColor(.gray)
//            }
//        }
//        .padding(12)
//        .frame(maxWidth: .infinity, alignment: .leading)
//        .background(Color.white)
//        .cornerRadius(10)
//        .shadow(color: Color.black.opacity(0.04), radius: 3, y: 1)
//    }
//
//    // MARK: - Search Bar
//
//    private var searchBar: some View {
//        HStack {
//            Image(systemName: "magnifyingglass")
//                .foregroundColor(.gray)
//            TextField("Search internships...", text: $searchText)
//                .font(.system(size: 14))
//        }
//        .padding(.horizontal, 12)
//        .frame(height: 40)
//        .background(Color.white)
//        .cornerRadius(20)
//        .shadow(color: Color.black.opacity(0.03), radius: 3, y: 1)
//    }
//
//    // MARK: - Overview
//
//    private func overviewCard(internships: [CompanyInternship]) -> some View {
//        let totalPosted = internships.count
//        let approvedActive = internships.filter {
//            ($0.status ?? "").lowercased() == "active" &&
//            ($0.approval_status ?? "").lowercased() == "approved"
//        }.count
//        let pending = internships.filter {
//            ($0.approval_status ?? "").lowercased() == "pending"
//        }.count
//        let rejected = internships.filter {
//            ($0.approval_status ?? "").lowercased() == "rejected"
//        }.count
//
//        return VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                Spacer()
//                Text("Internship Overview")
//                    .font(.system(size: 16, weight: .semibold))
//                    .foregroundColor(Color.blue)
//                Spacer()
//            }
//
//            statRow(title: "Total Posted", value: totalPosted, color: .black)
//            statRow(title: "Approved & Active", value: approvedActive, color: .green)
//            statRow(title: "Pending", value: pending, color: .orange)
//            statRow(title: "Rejected", value: rejected, color: .red)
//        }
//        .padding(16)
//        .background(Color.white)
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    private func statRow(title: String, value: Int, color: Color) -> some View {
//        HStack {
//            Text(title)
//                .font(.system(size: 14))
//                .foregroundColor(.gray)
//            Spacer()
//            Text("\(value)")
//                .font(.system(size: 16, weight: .semibold))
//                .foregroundColor(color)
//        }
//    }
//
//    // MARK: - Internship Card
//
//    private func internshipCard(_ item: CompanyInternship) -> some View {
//        VStack(alignment: .leading, spacing: 8) {
//            // Title + type + location
//            Text(item.jobintern_title)
//                .font(.system(size: 15, weight: .semibold))
//                .foregroundColor(.black)
//
//            Text("\(item.job_type ?? "internship") • \(item.job_location ?? "")")
//                .font(.system(size: 12))
//                .foregroundColor(.gray)
//
//            HStack {
//                Text("Status: \(item.status ?? "-")")
//                    .font(.system(size: 13, weight: .medium))
//                    .foregroundColor(.green)
//
//                Spacer()
//
//                Text("Approval: \(item.approval_status ?? "-")")
//                    .font(.system(size: 13, weight: .medium))
//                    .foregroundColor(.blue)
//            }
//
//            if let weeks = item.estimated_duration_weeks {
//                Text("Duration: \(weeks) wks")
//                    .font(.system(size: 12))
//                    .foregroundColor(.gray)
//            }
//
//            if let approvedBy = item.ApprovedBy {
//                Text("Approved by: \(approvedBy)")
//                    .font(.system(size: 11))
//                    .foregroundColor(.gray)
//            }
//
//            Divider()
//                .padding(.vertical, 4)
//
//            // Tech requirements
//            if !item.Skills.isEmpty {
//                Text("Tech Requirements :")
//                    .font(.system(size: 13, weight: .semibold))
//                    .foregroundColor(.black)
//
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(item.Skills) { skill in
//                        HStack {
//                            Text(skill.skill_name)
//                                .font(.system(size: 12))
//                            Spacer()
//                            if let count = skill.required_count {
//                                Text("\(count)")
//                                    .font(.system(size: 12, weight: .semibold))
//                            }
//                        }
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.blue.opacity(0.06))
//                        .cornerRadius(6)
//                    }
//                }
//            }
//
//            // Course requirements
//            if !item.CourseRequirements.isEmpty {
//                Text("Course Requirements :")
//                    .font(.system(size: 13, weight: .semibold))
//                    .foregroundColor(.black)
//                    .padding(.top, 6)
//
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(item.CourseRequirements) { course in
//                        HStack {
//                            Text(course.Course_Desc ?? "")
//                                .font(.system(size: 12))
//                            Spacer()
//                            Text(course.Required_Grade ?? "")
//                                .font(.system(size: 12, weight: .bold))
//                        }
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.blue.opacity(0.06))
//                        .cornerRadius(6)
//                    }
//                }
//            }
//
//            // Buttons
//            HStack(spacing: 8) {
//                Button("Applicants") {
//                    // TODO: hit /company/internship/applicants/{jobintern_id}
//                }
//                .buttonStyle(CompanyPrimaryButtonStyle())
//
//                Button("Edit") {
//                    // TODO: open edit screen for this internship
//                }
//                .buttonStyle(CompanySecondaryButtonStyle())
//
//                Button("View Scheduled") {
//                    // TODO: open scheduled interviews view
//                }
//                .buttonStyle(CompanySecondaryDisabledButtonStyle())
//            }
//            .padding(.top, 8)
//        }
//        .padding(16)
//        .background(Color.white)
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    // MARK: - Helpers
//
//    private func filteredInternships(from list: [CompanyInternship]) -> [CompanyInternship] {
//        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else {
//            return list
//        }
//        let query = searchText.lowercased()
//        return list.filter { $0.jobintern_title.lowercased().contains(query) }
//    }
//
//    @MainActor
//    private func fetchDashboard() async {
//        isLoading = true
//        errorMessage = nil
//        defer { isLoading = false }
//
//        guard let url = URL(string: "\(apiBase)/api/company/home/\(companyId)") else {
//            errorMessage = "Invalid URL"
//            return
//        }
//
//        do {
//            let (data, response) = try await URLSession.shared.data(from: url)
//
//            if let http = response as? HTTPURLResponse,
//               !(200...299).contains(http.statusCode) {
//                errorMessage = "Server error: \(http.statusCode)"
//                return
//            }
//
//            let decoded = try JSONDecoder().decode(CompanyHomeResponse.self, from: data)
//
//            if decoded.Status.lowercased() != "success" {
//                errorMessage = decoded.Message
//                return
//            }
//
//            dashboard = decoded
//
//        } catch {
//            errorMessage = "Failed to load data: \(error.localizedDescription)"
//        }
//    }
//
//    // MARK: - Bottom Tab Bar
//
//    private var bottomTabBar: some View {
//        HStack {
//            tabButton(
//                icon: "house.fill",
//                title: "Home",
//                tab: .home
//            )
//
//            Spacer()
//
//            Button {
//                selectedTab = .internships
//                navigateToPosting = true     // <-- open posting screen
//            } label: {
//                VStack(spacing: 3) {
//                    Image(systemName: "graduationcap.fill")
//                        .font(.system(size: 18, weight: .semibold))
//                    Text("Internships")
//                        .font(.system(size: 11, weight: .medium))
//                }
//                .foregroundColor(selectedTab == .internships ? Color.blue : Color.gray)
//            }
//
//            Spacer()
//
//            tabButton(
//                icon: "person.3.fill",
//                title: "Internees",
//                tab: .internees
//            )
//        }
//        .padding(.horizontal, 32)
//        .padding(.top, 6)
//        .padding(.bottom, 10)
//        .background(Color.white)
//        .shadow(color: Color.black.opacity(0.08), radius: 4, y: -2)
//        .navigationDestination(isPresented: $navigateToPosting) {
//            CompanyInternshipPostingView()
//        }
//
//    }
//
//    private func tabButton(icon: String, title: String, tab: CompanyTab) -> some View {
//        let isSelected = (selectedTab == tab)
//        return Button {
//            selectedTab = tab
//        } label: {
//            VStack(spacing: 3) {
//                Image(systemName: icon)
//                    .font(.system(size: 18, weight: .semibold))
//                Text(title)
//                    .font(.system(size: 11, weight: .medium))
//            }
//            .foregroundColor(isSelected ? Color.blue : Color.gray)
//        }
//    }
//}
//
//// MARK: - Button Styles
//
//struct CompanyPrimaryButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .font(.system(size: 13, weight: .semibold))
//            .foregroundColor(.white)
//            .padding(.horizontal, 12)
//            .padding(.vertical, 8)
//            .background(Color.green.opacity(configuration.isPressed ? 0.8 : 1.0))
//            .cornerRadius(8)
//    }
//}
//
//struct CompanySecondaryButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .font(.system(size: 13, weight: .semibold))
//            .foregroundColor(.white)
//            .padding(.horizontal, 16)
//            .padding(.vertical, 8)
//            .background(Color.blue.opacity(configuration.isPressed ? 0.8 : 1.0))
//            .cornerRadius(8)
//    }
//}
//
//struct CompanySecondaryDisabledButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .font(.system(size: 13, weight: .semibold))
//            .foregroundColor(.white)
//            .padding(.horizontal, 12)
//            .padding(.vertical, 8)
//            .background(Color.gray.opacity(configuration.isPressed ? 0.7 : 0.9))
//            .cornerRadius(8)
//    }
//}

//
//
//import SwiftUI
//
//// MARK: - API Models (match JSON keys from /api/company/home/{companyId})
//
//struct CompanyHomeResponse: Codable {
//    let Message: String
//    let Status: String
//    let Company: CompanySummary
//    let Internship: [CompanyInternship]
//}
//
//struct CompanySummary: Codable {
//    let c_id: Int
//    let c_name: String
//    let c_email: String
//    let c_address: String?
//    let c_logo: String?
//}
//
//struct CompanyInternship: Codable, Identifiable {
//    var id: Int { jobintern_id }
//
//    let jobintern_id: Int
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
//    let status: String?
//    let approval_status: String?
//    let approval_date: String?
//    let deadline: String?
//    let post_date: String?
//    let image_url: String?
//
//    let Skills: [CompanySkill]
//    let CourseRequirements: [CompanyCourseRequirement]
//    let ApprovedBy: String?
//}
//
//struct CompanySkill: Codable, Identifiable {
//    var id: String { skill_name + (language_or_framework ?? "") }
//
//    let skill_name: String
//    let language_or_framework: String?
//    let required_count: Int?
//}
//
//struct CompanyCourseRequirement: Codable, Identifiable {
//    var id: String { (Course_No ?? "") + (Course_Desc ?? "") }
//
//    let Course_No: String?
//    let Course_Desc: String?
//    let Required_Grade: String?
//}
//
//// MARK: - Main Company Home View
//
//struct CompanyHome: View {
//
//    // passed from Login route
//    let userId: Int
//    let companyId: Int
//    let email: String?
//
//    var body: some View {
//        TabView {
//            CompanyHomeDashboard(userId: userId, companyId: companyId, email: email)
//                .tabItem {
//                    Label("Home", systemImage: "house.fill")
//                }
//
//            CompanyInternshipsView(userId: userId, companyId: companyId, email: email)
//                .tabItem {
//                    Label("Internships", systemImage: "graduationcap.fill")
//                }
//
//            CompanyInternees(companyId: companyId, userId: userId)
//                .tabItem {
//                    Label("Internees", systemImage: "person.3.fill")
//                }
//        }
//        .accentColor(.blue)
//    }
//}
//
//// MARK: - Company Home Dashboard (Home Tab)
//
//struct CompanyHomeDashboard: View {
//    let userId: Int
//    let companyId: Int
//    let email: String?
//
//    @State private var isLoading = true
//    @State private var errorMessage: String?
//    @State private var dashboard: CompanyHomeResponse?
//    @State private var searchText = ""
//    @State private var showingApplicants = false
//    @State private var selectedInternshipId: Int?
//    @State private var selectedInternshipTitle: String?
//
//    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
//
//    var body: some View {
//        NavigationView {
//            VStack(spacing: 0) {
//                header
//
//                if isLoading {
//                    Spacer()
//                    ProgressView()
//                    Spacer()
//                } else if let errorMessage {
//                    Spacer()
//                    Text(errorMessage)
//                        .foregroundColor(.red)
//                        .multilineTextAlignment(.center)
//                        .padding()
//                    Spacer()
//                } else if let dashboard {
//                    ScrollView {
//                        VStack(spacing: 16) {
//                            welcomeCard(company: dashboard.Company)
//
//                            searchBar
//
//                            overviewCard(internships: dashboard.Internship)
//
//                            ForEach(filteredInternships(from: dashboard.Internship)) { internship in
//                                internshipCard(internship)
//                            }
//                        }
//                        .padding(.horizontal, 16)
//                        .padding(.top, 16)
//                        .padding(.bottom, 8)
//                    }
//                } else {
//                    Spacer()
//                    Text("No data.")
//                    Spacer()
//                }
//            }
//            .background(Color(white: 0.97).ignoresSafeArea())
//            .navigationBarHidden(true)
//            .task {
//                await fetchDashboard()
//            }
//            .navigationDestination(isPresented: $showingApplicants) {
//                if let internshipId = selectedInternshipId,
//                   let internshipTitle = selectedInternshipTitle {
//                    CompanyApplicants(
//                        companyId: companyId,
//                        userId: userId,
//                        internshipId: internshipId,
//                        internshipTitle: internshipTitle
//                    )
//                }
//            }
//        }
//    }
//
//    private var header: some View {
//        HStack {
//            Button(action: {
//                // TODO: open side menu
//            }) {
//                Image(systemName: "line.3.horizontal")
//                    .font(.system(size: 22, weight: .medium))
//                    .foregroundColor(.black)
//            }
//
//            Spacer()
//
//            VStack(spacing: 2) {
//                Text(dashboard?.Company.c_name ?? "Company Home")
//                    .font(.system(size: 18, weight: .semibold))
//                    .foregroundColor(.black)
//
//                Text(dashboard?.Company.c_email ?? email ?? "")
//                    .font(.system(size: 11))
//                    .foregroundColor(.gray)
//            }
//
//            Spacer()
//
//            if let logoPath = dashboard?.Company.c_logo,
//               !logoPath.isEmpty,
//               let url = URL(string: apiBase + logoPath) {
//                AsyncImage(url: url) { phase in
//                    switch phase {
//                    case .empty:
//                        ProgressView()
//                            .frame(width: 32, height: 32)
//                    case .success(let image):
//                        image
//                            .resizable()
//                            .scaledToFill()
//                            .frame(width: 32, height: 32)
//                            .clipShape(Circle())
//                    case .failure:
//                        placeholderLogo
//                    @unknown default:
//                        placeholderLogo
//                    }
//                }
//            } else {
//                placeholderLogo
//            }
//        }
//        .padding(.horizontal, 16)
//        .padding(.vertical, 12)
//        .background(Color.white)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    private var placeholderLogo: some View {
//        Circle()
//            .fill(Color.gray.opacity(0.3))
//            .overlay(
//                Text(initialsText)
//                    .font(.system(size: 12, weight: .bold))
//                    .foregroundColor(.white)
//            )
//            .frame(width: 32, height: 32)
//    }
//
//    private var initialsText: String {
//        if let name = dashboard?.Company.c_name, !name.isEmpty {
//            let comps = name.split(separator: " ")
//            let initials = comps.prefix(2).compactMap { $0.first }.map { String($0) }
//            return initials.joined().uppercased()
//        }
//        if let email = email, let first = email.first {
//            return String(first).uppercased()
//        }
//        return "C"
//    }
//
//    private func welcomeCard(company: CompanySummary) -> some View {
//        VStack(alignment: .leading, spacing: 6) {
//            Text("Welcome, \(company.c_name)")
//                .font(.system(size: 16, weight: .semibold))
//
//            Text("User ID: \(userId)")
//                .font(.system(size: 12))
//                .foregroundColor(.gray)
//
//            if let address = company.c_address, !address.isEmpty {
//                Text("Address: \(address)")
//                    .font(.system(size: 12))
//                    .foregroundColor(.gray)
//            }
//        }
//        .padding(12)
//        .frame(maxWidth: .infinity, alignment: .leading)
//        .background(Color.white)
//        .cornerRadius(10)
//        .shadow(color: Color.black.opacity(0.04), radius: 3, y: 1)
//    }
//
//    private var searchBar: some View {
//        HStack {
//            Image(systemName: "magnifyingglass")
//                .foregroundColor(.gray)
//            TextField("Search internships...", text: $searchText)
//                .font(.system(size: 14))
//        }
//        .padding(.horizontal, 12)
//        .frame(height: 40)
//        .background(Color.white)
//        .cornerRadius(20)
//        .shadow(color: Color.black.opacity(0.03), radius: 3, y: 1)
//    }
//
//    private func overviewCard(internships: [CompanyInternship]) -> some View {
//        let totalPosted = internships.count
//        let approvedActive = internships.filter {
//            ($0.status ?? "").lowercased() == "active" &&
//            ($0.approval_status ?? "").lowercased() == "approved"
//        }.count
//        let pending = internships.filter {
//            ($0.approval_status ?? "").lowercased() == "pending"
//        }.count
//        let rejected = internships.filter {
//            ($0.approval_status ?? "").lowercased() == "rejected"
//        }.count
//
//        return VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                Spacer()
//                Text("Internship Overview")
//                    .font(.system(size: 16, weight: .semibold))
//                    .foregroundColor(Color.blue)
//                Spacer()
//            }
//
//            statRow(title: "Total Posted", value: totalPosted, color: .black)
//            statRow(title: "Approved & Active", value: approvedActive, color: .green)
//            statRow(title: "Pending", value: pending, color: .orange)
//            statRow(title: "Rejected", value: rejected, color: .red)
//        }
//        .padding(16)
//        .background(Color.white)
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    private func statRow(title: String, value: Int, color: Color) -> some View {
//        HStack {
//            Text(title)
//                .font(.system(size: 14))
//                .foregroundColor(.gray)
//            Spacer()
//            Text("\(value)")
//                .font(.system(size: 16, weight: .semibold))
//                .foregroundColor(color)
//        }
//    }
//
//    private func internshipCard(_ item: CompanyInternship) -> some View {
//        VStack(alignment: .leading, spacing: 8) {
//            // Title + type + location
//            Text(item.jobintern_title)
//                .font(.system(size: 15, weight: .semibold))
//                .foregroundColor(.black)
//
//            Text("\(item.job_type ?? "internship") • \(item.job_location ?? "")")
//                .font(.system(size: 12))
//                .foregroundColor(.gray)
//
//            HStack {
//                Text("Status: \(item.status ?? "-")")
//                    .font(.system(size: 13, weight: .medium))
//                    .foregroundColor(.green)
//
//                Spacer()
//
//                Text("Approval: \(item.approval_status ?? "-")")
//                    .font(.system(size: 13, weight: .medium))
//                    .foregroundColor(.blue)
//            }
//
//            if let weeks = item.estimated_duration_weeks {
//                Text("Duration: \(weeks) wks")
//                    .font(.system(size: 12))
//                    .foregroundColor(.gray)
//            }
//
//            if let approvedBy = item.ApprovedBy {
//                Text("Approved by: \(approvedBy)")
//                    .font(.system(size: 11))
//                    .foregroundColor(.gray)
//            }
//
//            Divider()
//                .padding(.vertical, 4)
//
//            // Tech requirements
//            if !item.Skills.isEmpty {
//                Text("Tech Requirements :")
//                    .font(.system(size: 13, weight: .semibold))
//                    .foregroundColor(.black)
//
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(item.Skills) { skill in
//                        HStack {
//                            Text(skill.skill_name)
//                                .font(.system(size: 12))
//                            Spacer()
//                            if let count = skill.required_count {
//                                Text("\(count)")
//                                    .font(.system(size: 12, weight: .semibold))
//                            }
//                        }
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.blue.opacity(0.06))
//                        .cornerRadius(6)
//                    }
//                }
//            }
//
//            // Course requirements
//            if !item.CourseRequirements.isEmpty {
//                Text("Course Requirements :")
//                    .font(.system(size: 13, weight: .semibold))
//                    .foregroundColor(.black)
//                    .padding(.top, 6)
//
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(item.CourseRequirements) { course in
//                        HStack {
//                            Text(course.Course_Desc ?? "")
//                                .font(.system(size: 12))
//                            Spacer()
//                            Text(course.Required_Grade ?? "")
//                                .font(.system(size: 12, weight: .bold))
//                        }
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.blue.opacity(0.06))
//                        .cornerRadius(6)
//                    }
//                }
//            }
//
//            // Buttons
//            HStack(spacing: 8) {
//                       Button("Applicants") {
//                           selectedInternshipId = item.jobintern_id
//                           selectedInternshipTitle = item.jobintern_title
//                           showingApplicants = true
//                       }
//                       .buttonStyle(CompanyPrimaryButtonStyle())
//
//                       Button("Edit") {
//                           // TODO: open edit screen for this internship
//                       }
//                       .buttonStyle(CompanySecondaryButtonStyle())
//
//                       NavigationLink(destination: CompanyScheduledInterviews(
//                           companyId: companyId,
//                           userId: userId,
//                           internshipId: item.jobintern_id,
//                           internshipTitle: item.jobintern_title
//                       )) {
//                           Text("View Scheduled")
//                               .font(.system(size: 13, weight: .semibold))
//                               .foregroundColor(.white)
//                               .padding(.horizontal, 12)
//                               .padding(.vertical, 8)
//                               .background(Color.blue)
//                               .cornerRadius(8)
//                       }
//                   }
//                   .padding(.top, 8)        }
//        .padding(16)
//        .background(Color.white)
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    private func filteredInternships(from list: [CompanyInternship]) -> [CompanyInternship] {
//        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else {
//            return list
//        }
//        let query = searchText.lowercased()
//        return list.filter { $0.jobintern_title.lowercased().contains(query) }
//    }
//
//    @MainActor
//    private func fetchDashboard() async {
//        isLoading = true
//        errorMessage = nil
//        defer { isLoading = false }
//
//        guard let url = URL(string: "\(apiBase)/api/company/home/\(companyId)") else {
//            errorMessage = "Invalid URL"
//            return
//        }
//
//        do {
//            let (data, response) = try await URLSession.shared.data(from: url)
//
//            if let http = response as? HTTPURLResponse,
//               !(200...299).contains(http.statusCode) {
//                errorMessage = "Server error: \(http.statusCode)"
//                return
//            }
//
//            let decoded = try JSONDecoder().decode(CompanyHomeResponse.self, from: data)
//
//            if decoded.Status.lowercased() != "success" {
//                errorMessage = decoded.Message
//                return
//            }
//
//            dashboard = decoded
//
//        } catch {
//            errorMessage = "Failed to load data: \(error.localizedDescription)"
//        }
//    }
//}
//
//// MARK: - Company Internships View (Internships Tab)
//
//struct CompanyInternshipsView: View {
//    let userId: Int
//    let companyId: Int
//    let email: String?
//
//    @State private var isLoading = true
//    @State private var errorMessage: String?
//    @State private var dashboard: CompanyHomeResponse?
//    @State private var showingPostingView = false
//    @State private var showingApplicants = false
//    @State private var selectedInternshipId: Int?
//    @State private var selectedInternshipTitle: String?
//
//    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
//
//    var body: some View {
//        NavigationView {
//            VStack {
//                if isLoading {
//                    Spacer()
//                    ProgressView()
//                    Spacer()
//                } else if let errorMessage {
//                    Spacer()
//                    Text(errorMessage)
//                        .foregroundColor(.red)
//                        .multilineTextAlignment(.center)
//                        .padding()
//                    Spacer()
//                } else if let dashboard {
//                    if dashboard.Internship.isEmpty {
//                        emptyStateView
//                    } else {
//                        internshipsListView(internships: dashboard.Internship)
//                    }
//                } else {
//                    emptyStateView
//                }
//            }
//            .navigationTitle("Internships")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    Button(action: {
//                        showingPostingView = true
//                    }) {
//                        Image(systemName: "plus.circle.fill")
//                            .font(.system(size: 20))
//                            .foregroundColor(.blue)
//                    }
//                }
//            }
//            .sheet(isPresented: $showingPostingView) {
//                CompanyInternshipPostingView(companyId: companyId)
//            }
//            .navigationDestination(isPresented: $showingApplicants) {
//                if let internshipId = selectedInternshipId,
//                   let internshipTitle = selectedInternshipTitle {
//                    CompanyApplicants(
//                        companyId: companyId,
//                        userId: userId,
//                        internshipId: internshipId,
//                        internshipTitle: internshipTitle
//                    )
//                }
//            }
//            .task {
//                await fetchDashboard()
//            }
//        }
//    }
//
//    private var emptyStateView: some View {
//        VStack(spacing: 20) {
//            Spacer()
//
//            Image(systemName: "graduationcap")
//                .font(.system(size: 60))
//                .foregroundColor(.gray.opacity(0.5))
//
//            Text("No Internships Posted Yet")
//                .font(.system(size: 18, weight: .medium))
//                .foregroundColor(.gray)
//
//            Text("Start by posting your first internship opportunity")
//                .font(.system(size: 14))
//                .foregroundColor(.gray.opacity(0.8))
//                .multilineTextAlignment(.center)
//                .padding(.horizontal, 40)
//
//            Button(action: {
//                showingPostingView = true
//            }) {
//                HStack {
//                    Image(systemName: "plus.circle.fill")
//                        .foregroundColor(.white)
//                    Text("Post New Internship")
//                        .font(.system(size: 16, weight: .semibold))
//                        .foregroundColor(.white)
//                }
//                .padding(.horizontal, 20)
//                .padding(.vertical, 12)
//                .background(Color.blue)
//                .cornerRadius(10)
//            }
//            .padding(.top, 10)
//
//            Spacer()
//        }
//    }
//
//    private func internshipsListView(internships: [CompanyInternship]) -> some View {
//        ScrollView {
//            VStack(spacing: 12) {
//                ForEach(internships) { internship in
//                    internshipCard(internship)
//                }
//            }
//            .padding(.horizontal, 16)
//            .padding(.top, 16)
//            .padding(.bottom, 16)
//        }
//    }
//
//    private func internshipCard(_ item: CompanyInternship) -> some View {
//        VStack(alignment: .leading, spacing: 8) {
//            // Title + type + location
//            Text(item.jobintern_title)
//                .font(.system(size: 15, weight: .semibold))
//                .foregroundColor(.black)
//
//            Text("\(item.job_type ?? "internship") • \(item.job_location ?? "")")
//                .font(.system(size: 12))
//                .foregroundColor(.gray)
//
//            HStack {
//                Text("Status: \(item.status ?? "-")")
//                    .font(.system(size: 13, weight: .medium))
//                    .foregroundColor(.green)
//
//                Spacer()
//
//                Text("Approval: \(item.approval_status ?? "-")")
//                    .font(.system(size: 13, weight: .medium))
//                    .foregroundColor(.blue)
//            }
//
//            if let weeks = item.estimated_duration_weeks {
//                Text("Duration: \(weeks) wks")
//                    .font(.system(size: 12))
//                    .foregroundColor(.gray)
//            }
//
//            if let approvedBy = item.ApprovedBy {
//                Text("Approved by: \(approvedBy)")
//                    .font(.system(size: 11))
//                    .foregroundColor(.gray)
//            }
//
//            Divider()
//                .padding(.vertical, 4)
//
//            // Tech requirements
//            if !item.Skills.isEmpty {
//                Text("Tech Requirements :")
//                    .font(.system(size: 13, weight: .semibold))
//                    .foregroundColor(.black)
//
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(item.Skills) { skill in
//                        HStack {
//                            Text(skill.skill_name)
//                                .font(.system(size: 12))
//                            Spacer()
//                            if let count = skill.required_count {
//                                Text("\(count)")
//                                    .font(.system(size: 12, weight: .semibold))
//                            }
//                        }
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.blue.opacity(0.06))
//                        .cornerRadius(6)
//                    }
//                }
//            }
//
//            // Course requirements
//            if !item.CourseRequirements.isEmpty {
//                Text("Course Requirements :")
//                    .font(.system(size: 13, weight: .semibold))
//                    .foregroundColor(.black)
//                    .padding(.top, 6)
//
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(item.CourseRequirements) { course in
//                        HStack {
//                            Text(course.Course_Desc ?? "")
//                                .font(.system(size: 12))
//                            Spacer()
//                            Text(course.Required_Grade ?? "")
//                                .font(.system(size: 12, weight: .bold))
//                        }
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.blue.opacity(0.06))
//                        .cornerRadius(6)
//                    }
//                }
//            }
//
//            // Buttons
//            HStack(spacing: 8) {
//                Button("Applicants") {
//                    selectedInternshipId = item.jobintern_id
//                    selectedInternshipTitle = item.jobintern_title
//                    showingApplicants = true
//                }
//                .buttonStyle(CompanyPrimaryButtonStyle())
//
//                Button("Edit") {
//                    // TODO: open edit screen for this internship
//                }
//                .buttonStyle(CompanySecondaryButtonStyle())
//
//                Button("View Scheduled") {
//                    // TODO: open scheduled interviews view
//                }
//                .buttonStyle(CompanySecondaryDisabledButtonStyle())
//            }
//            .padding(.top, 8)
//        }
//        .padding(16)
//        .background(Color.white)
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    @MainActor
//    private func fetchDashboard() async {
//        isLoading = true
//        errorMessage = nil
//        defer { isLoading = false }
//
//        guard let url = URL(string: "\(apiBase)/api/company/home/\(companyId)") else {
//            errorMessage = "Invalid URL"
//            return
//        }
//
//        do {
//            let (data, response) = try await URLSession.shared.data(from: url)
//
//            if let http = response as? HTTPURLResponse,
//               !(200...299).contains(http.statusCode) {
//                errorMessage = "Server error: \(http.statusCode)"
//                return
//            }
//
//            let decoded = try JSONDecoder().decode(CompanyHomeResponse.self, from: data)
//
//            if decoded.Status.lowercased() != "success" {
//                errorMessage = decoded.Message
//                return
//            }
//
//            dashboard = decoded
//
//        } catch {
//            errorMessage = "Failed to load data: \(error.localizedDescription)"
//        }
//    }
//}
//
//// MARK: - Button Styles
//
//struct CompanyPrimaryButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .font(.system(size: 13, weight: .semibold))
//            .foregroundColor(.white)
//            .padding(.horizontal, 12)
//            .padding(.vertical, 8)
//            .background(Color.green.opacity(configuration.isPressed ? 0.8 : 1.0))
//            .cornerRadius(8)
//    }
//}
//
//struct CompanySecondaryButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .font(.system(size: 13, weight: .semibold))
//            .foregroundColor(.white)
//            .padding(.horizontal, 16)
//            .padding(.vertical, 8)
//            .background(Color.blue.opacity(configuration.isPressed ? 0.8 : 1.0))
//            .cornerRadius(8)
//    }
//}
//
//struct CompanySecondaryDisabledButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .font(.system(size: 13, weight: .semibold))
//            .foregroundColor(.white)
//            .padding(.horizontal, 12)
//            .padding(.vertical, 8)
//            .background(Color.gray.opacity(configuration.isPressed ? 0.7 : 0.9))
//            .cornerRadius(8)
//    }
//}






//import SwiftUI
//
//// MARK: - API Models (match JSON keys from /api/company/home/{companyId})
//
//struct CompanyHomeResponse: Codable {
//    let Message: String
//    let Status: String
//    let Company: CompanySummary
//    let Internship: [CompanyInternship]
//}
//
//struct CompanySummary: Codable {
//    let c_id: Int
//    let c_name: String
//    let c_email: String
//    let c_address: String?
//    let c_logo: String?
//}
//
//struct CompanyInternship: Codable, Identifiable {
//    var id: Int { jobintern_id }
//
//    let jobintern_id: Int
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
//    let status: String?
//    let approval_status: String?
//    let approval_date: String?
//    let deadline: String?
//    let post_date: String?
//    let image_url: String?
//
//    let Skills: [CompanySkill]
//    let CourseRequirements: [CompanyCourseRequirement]
//    let ApprovedBy: String?
//}
//
//struct CompanySkill: Codable, Identifiable {
//    var id: String { skill_name + (language_or_framework ?? "") }
//
//    let skill_name: String
//    let language_or_framework: String?
//    let required_count: Int?
//}
//
//struct CompanyCourseRequirement: Codable, Identifiable {
//    var id: String { (Course_No ?? "") + (Course_Desc ?? "") }
//
//    let Course_No: String?
//    let Course_Desc: String?
//    let Required_Grade: String?
//}
//
//// MARK: - View Model for Dashboard
//
//class CompanyDashboardViewModel: ObservableObject {
//    let userId: Int
//    let companyId: Int
//    let email: String?
//
//    @Published var isLoading = true
//    @Published var errorMessage: String?
//    @Published var dashboard: CompanyHomeResponse?
//    @Published var searchText = ""
//
//    let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
//
//    init(userId: Int = 0, companyId: Int = 0, email: String? = nil) {
//        self.userId = userId
//        self.companyId = companyId
//        self.email = email
//    }
//
//    @MainActor
//    func fetchDashboard() async {
//        isLoading = true
//        errorMessage = nil
//        defer { isLoading = false }
//
//        guard let url = URL(string: "\(apiBase)/api/company/home/\(companyId)") else {
//            errorMessage = "Invalid URL"
//            return
//        }
//
//        do {
//            let (data, response) = try await URLSession.shared.data(from: url)
//
//            if let http = response as? HTTPURLResponse,
//               !(200...299).contains(http.statusCode) {
//                errorMessage = "Server error: \(http.statusCode)"
//                return
//            }
//
//            let decoded = try JSONDecoder().decode(CompanyHomeResponse.self, from: data)
//
//            if decoded.Status.lowercased() != "success" {
//                errorMessage = decoded.Message
//                return
//            }
//
//            dashboard = decoded
//
//        } catch {
//            errorMessage = "Failed to load data: \(error.localizedDescription)"
//        }
//    }
//
//    var filteredInternships: [CompanyInternship] {
//        guard let internships = dashboard?.Internship else { return [] }
//
//        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else {
//            return internships
//        }
//        let query = searchText.lowercased()
//        return internships.filter { $0.jobintern_title.lowercased().contains(query) }
//    }
//
//    var initialsText: String {
//        if let name = dashboard?.Company.c_name, !name.isEmpty {
//            let comps = name.split(separator: " ")
//            let initials = comps.prefix(2).compactMap { $0.first }.map { String($0) }
//            return initials.joined().uppercased()
//        }
//        if let email = email, let first = email.first {
//            return String(first).uppercased()
//        }
//        return "C"
//    }
//}
//
//// MARK: - Main Company Home View
//
//struct CompanyHome: View {
//    // passed from Login route
//    let userId: Int
//    let companyId: Int
//    let email: String?
//
//    @StateObject private var dashboardViewModel: CompanyDashboardViewModel
//
//    init(userId: Int, companyId: Int, email: String?) {
//        self.userId = userId
//        self.companyId = companyId
//        self.email = email
//        _dashboardViewModel = StateObject(wrappedValue: CompanyDashboardViewModel(
//            userId: userId,
//            companyId: companyId,
//            email: email
//        ))
//    }
//
//    var body: some View {
//        TabView {
//            CompanyHomeDashboard(viewModel: dashboardViewModel)
//                .tabItem {
//                    Label("Home", systemImage: "house.fill")
//                }
//
//            CompanyInternshipsView(viewModel: dashboardViewModel)
//                .tabItem {
//                    Label("Internships", systemImage: "graduationcap.fill")
//                }
//
//            CompanyInternees(companyId: companyId, userId: userId)
//                .tabItem {
//                    Label("Internees", systemImage: "person.3.fill")
//                }
//        }
//        .accentColor(.blue)
//        .onAppear {
//            // Tab bar appearance fix
//            let appearance = UITabBarAppearance()
//            appearance.configureWithOpaqueBackground()
//            appearance.backgroundColor = UIColor.systemBackground
//
//            UITabBar.appearance().standardAppearance = appearance
//            UITabBar.appearance().scrollEdgeAppearance = appearance
//        }
//    }
//}
//
//// MARK: - Company Home Dashboard (Home Tab)
//
//struct CompanyHomeDashboard: View {
//    @ObservedObject var viewModel: CompanyDashboardViewModel
//
//    @State private var showingApplicants = false
//    @State private var selectedInternshipId: Int?
//    @State private var selectedInternshipTitle: String?
//
//    // Sidebar state
//    @State private var isSidebarOpen = false
//
//    var body: some View {
//        NavigationView {
//            ZStack(alignment: .leading) {
//
//                // MAIN CONTENT
//                VStack(spacing: 0) {
//                    header
//
//                    // 🔍 Search bar upar, header ke neeche
//                    searchBar
//                        .padding(.horizontal, 16)
//                        .padding(.top, 8)
//
//                    if viewModel.isLoading {
//                        Spacer()
//                        ProgressView()
//                        Spacer()
//                    } else if let errorMessage = viewModel.errorMessage {
//                        Spacer()
//                        Text(errorMessage)
//                            .foregroundColor(.red)
//                            .multilineTextAlignment(.center)
//                            .padding()
//                        Spacer()
//                    } else if let dashboard = viewModel.dashboard {
//                        ScrollView {
//                            VStack(spacing: 16) {
//                                // 👇 Filhal welcome card ko comment kiya hua:
//                                // welcomeCard(company: dashboard.Company)
//
//                                overviewCard(internships: dashboard.Internship)
//
//                                ForEach(viewModel.filteredInternships) { internship in
//                                    internshipCard(internship)
//                                }
//                            }
//                            .padding(.horizontal, 16)
//                            .padding(.top, 16)
//                            .padding(.bottom, 8)
//                        }
//                    } else {
//                        Spacer()
//                        Text("No data.")
//                        Spacer()
//                    }
//                }
//                .background(Color(white: 0.97).ignoresSafeArea())
//                .navigationBarHidden(true)
//                .task {
//                    await viewModel.fetchDashboard()
//                }
//                .navigationDestination(isPresented: $showingApplicants) {
//                    if let internshipId = selectedInternshipId,
//                       let internshipTitle = selectedInternshipTitle {
//                        CompanyApplicants(
//                            companyId: viewModel.companyId,
//                            userId: viewModel.userId,
//                            internshipId: internshipId,
//                            internshipTitle: internshipTitle
//                        )
//                    }
//                }
//                .blur(radius: isSidebarOpen ? 2 : 0)
//                .disabled(isSidebarOpen)
//
//                // SIDEBAR OVERLAY
//                if isSidebarOpen {
//                    // Dimmed background
//                    Color.black.opacity(0.3)
//                        .ignoresSafeArea()
//                        .onTapGesture {
//                            withAnimation(.easeInOut) {
//                                isSidebarOpen = false
//                            }
//                        }
//
//                    // Sidebar content
//                    VStack(alignment: .leading, spacing: 24) {
//                        HStack(spacing: 12) {
//                            Circle()
//                                .fill(Color.blue.opacity(0.2))
//                                .frame(width: 40, height: 40)
//                                .overlay(
//                                    Text(viewModel.initialsText)
//                                        .font(.system(size: 16, weight: .bold))
//                                        .foregroundColor(.blue)
//                                )
//
//                            VStack(alignment: .leading, spacing: 4) {
//                                Text(viewModel.dashboard?.Company.c_name ?? "Company")
//                                    .font(.system(size: 16, weight: .semibold))
//                                Text(viewModel.dashboard?.Company.c_email ?? viewModel.email ?? "")
//                                    .font(.system(size: 11))
//                                    .foregroundColor(.gray)
//                            }
//                        }
//                        .padding(.top, 40)
//
//                        Button {
//                            // TODO: yahan logout ka actual logic lagao
//                            print("Logout tapped")
//                        } label: {
//                            HStack {
//                                Image(systemName: "arrowshape.turn.up.left.fill")
//                                Text("Logout")
//                            }
//                            .font(.system(size: 16, weight: .semibold))
//                        }
//
//                        Spacer()
//                    }
//                    .padding(.horizontal, 16)
//                    .frame(width: 240, alignment: .leading)
//                    .background(Color.white)
//                    .ignoresSafeArea(edges: .vertical)
//                    .shadow(color: Color.black.opacity(0.2), radius: 8, x: 2, y: 0)
//                    .transition(.move(edge: .leading))
//                }
//            }
//            .animation(.easeInOut, value: isSidebarOpen)
//        }
//    }
//
//    private var header: some View {
//        HStack {
//            Button(action: {
//                // Sidebar open/close
//                withAnimation(.easeInOut) {
//                    isSidebarOpen.toggle()
//                }
//            }) {
//                Image(systemName: "line.3.horizontal")
//                    .font(.system(size: 22, weight: .medium))
//                    .foregroundColor(.black)
//            }
//
//            Spacer()
//
//            VStack(spacing: 2) {
//                Text(viewModel.dashboard?.Company.c_name ?? "Company Home")
//                    .font(.system(size: 18, weight: .semibold))
//                    .foregroundColor(.black)
//
//                Text(viewModel.dashboard?.Company.c_email ?? viewModel.email ?? "")
//                    .font(.system(size: 11))
//                    .foregroundColor(.gray)
//            }
//
//            Spacer()
//
//            if let logoPath = viewModel.dashboard?.Company.c_logo,
//               !logoPath.isEmpty,
//               let url = URL(string: viewModel.apiBase + logoPath) {
//                AsyncImage(url: url) { phase in
//                    switch phase {
//                    case .empty:
//                        ProgressView()
//                            .frame(width: 32, height: 32)
//                    case .success(let image):
//                        image
//                            .resizable()
//                            .scaledToFill()
//                            .frame(width: 32, height: 32)
//                            .clipShape(Circle())
//                    case .failure:
//                        placeholderLogo
//                    @unknown default:
//                        placeholderLogo
//                    }
//                }
//            } else {
//                placeholderLogo
//            }
//        }
//        .padding(.horizontal, 16)
//        .padding(.vertical, 12)
//        .background(Color.white)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    private var placeholderLogo: some View {
//        Circle()
//            .fill(Color.gray.opacity(0.3))
//            .overlay(
//                Text(viewModel.initialsText)
//                    .font(.system(size: 12, weight: .bold))
//                    .foregroundColor(.white)
//            )
//            .frame(width: 32, height: 32)
//    }
//
//    private var searchBar: some View {
//        HStack {
//            Image(systemName: "magnifyingglass")
//                .foregroundColor(.gray)
//            TextField("Search internships...", text: $viewModel.searchText)
//                .font(.system(size: 14))
//        }
//        .padding(.horizontal, 12)
//        .frame(height: 40)
//        .background(Color.white)
//        .cornerRadius(20)
//        .shadow(color: Color.black.opacity(0.03), radius: 3, y: 1)
//    }
//
//    // Welcome card function rehne diya, sirf use comment kiya hai
//    private func welcomeCard(company: CompanySummary) -> some View {
//        VStack(spacing: 6) {
//            Text("Welcome, \(company.c_name)")
//                .font(.system(size: 16, weight: .semibold))
//                .multilineTextAlignment(.center)
//        }
//        .padding(12)
//        .frame(maxWidth: .infinity)
//        .background(Color.white)
//        .cornerRadius(10)
//        .shadow(color: Color.black.opacity(0.04), radius: 3, y: 1)
//    }
//
//    private func overviewCard(internships: [CompanyInternship]) -> some View {
//        let totalPosted = internships.count
//        let approvedActive = internships.filter {
//            ($0.status ?? "").lowercased() == "active" &&
//            ($0.approval_status ?? "").lowercased() == "approved"
//        }.count
//        let pending = internships.filter {
//            ($0.approval_status ?? "").lowercased() == "pending"
//        }.count
//        let rejected = internships.filter {
//            ($0.approval_status ?? "").lowercased() == "rejected"
//        }.count
//
//        return VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                Spacer()
//                Text("Internship Overview")
//                    .font(.system(size: 16, weight: .semibold))
//                    .foregroundColor(Color.blue)
//                Spacer()
//            }
//
//            statRow(title: "Total Posted", value: totalPosted, color: .black)
//            statRow(title: "Approved & Active", value: approvedActive, color: .green)
//            statRow(title: "Pending", value: pending, color: .orange)
//            statRow(title: "Rejected", value: rejected, color: .red)
//        }
//        .padding(16)
//        .background(Color.white)
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    private func statRow(title: String, value: Int, color: Color) -> some View {
//        HStack {
//            Text(title)
//                .font(.system(size: 14))
//                .foregroundColor(.gray)
//            Spacer()
//            Text("\(value)")
//                .font(.system(size: 16, weight: .semibold))
//                .foregroundColor(color)
//        }
//    }
//
//    private func internshipCard(_ item: CompanyInternship) -> some View {
//        VStack(alignment: .leading, spacing: 8) {
//            // Title + type + location
//            Text(item.jobintern_title)
//                .font(.system(size: 15, weight: .semibold))
//                .foregroundColor(.black)
//
//            Text("\(item.job_type ?? "internship") • \(item.job_location ?? "")")
//                .font(.system(size: 12))
//                .foregroundColor(.gray)
//
//            HStack {
//                Text("Status: \(item.status ?? "-")")
//                    .font(.system(size: 13, weight: .medium))
//                    .foregroundColor(.green)
//
//                Spacer()
//
//                Text("Approval: \(item.approval_status ?? "-")")
//                    .font(.system(size: 13, weight: .medium))
//                    .foregroundColor(.blue)
//            }
//
//            if let weeks = item.estimated_duration_weeks {
//                Text("Duration: \(weeks) wks")
//                    .font(.system(size: 12))
//                    .foregroundColor(.gray)
//            }
//
//            if let approvedBy = item.ApprovedBy {
//                Text("Approved by: \(approvedBy)")
//                    .font(.system(size: 11))
//                    .foregroundColor(.gray)
//            }
//
//            Divider()
//                .padding(.vertical, 4)
//
//            // Tech requirements
//            if !item.Skills.isEmpty {
//                Text("Tech Requirements :")
//                    .font(.system(size: 13, weight: .semibold))
//                    .foregroundColor(.black)
//
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(item.Skills) { skill in
//                        HStack {
//                            Text(skill.skill_name)
//                                .font(.system(size: 12))
//                            Spacer()
//                            if let count = skill.required_count {
//                                Text("\(count)")
//                                    .font(.system(size: 12, weight: .semibold))
//                            }
//                        }
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.blue.opacity(0.06))
//                        .cornerRadius(6)
//                    }
//                }
//            }
//
//            // Course requirements
//            if !item.CourseRequirements.isEmpty {
//                Text("Course Requirements :")
//                    .font(.system(size: 13, weight: .semibold))
//                    .foregroundColor(.black)
//                    .padding(.top, 6)
//
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(item.CourseRequirements) { course in
//                        HStack {
//                            Text(course.Course_Desc ?? "")
//                                .font(.system(size: 12))
//                            Spacer()
//                            Text(course.Required_Grade ?? "")
//                                .font(.system(size: 12, weight: .bold))
//                        }
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.blue.opacity(0.06))
//                        .cornerRadius(6)
//                    }
//                }
//            }
//
//            // Buttons
//            HStack(spacing: 8) {
//                Button("Applicants") {
//                    selectedInternshipId = item.jobintern_id
//                    selectedInternshipTitle = item.jobintern_title
//                    showingApplicants = true
//                }
//                .buttonStyle(CompanyPrimaryButtonStyle())
//
//                Button("Edit") {
//                    // TODO: open edit screen for this internship
//                }
//                .buttonStyle(CompanySecondaryButtonStyle())
//
//                Button("View Scheduled") {
//                    // TODO: open scheduled interviews view
//                }
//                .buttonStyle(CompanySecondaryDisabledButtonStyle())
//            }
//            .padding(.top, 8)
//        }
//        .padding(16)
//        .background(Color.white)
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//}
//
//// MARK: - Company Internships View (Internships Tab)
//
//struct CompanyInternshipsView: View {
//    @ObservedObject var viewModel: CompanyDashboardViewModel
//
//    @State private var showingPostingView = false
//    @State private var showingApplicants = false
//    @State private var selectedInternshipId: Int?
//    @State private var selectedInternshipTitle: String?
//
//    var body: some View {
//        NavigationView {
//            VStack {
//                if viewModel.isLoading {
//                    Spacer()
//                    ProgressView()
//                    Spacer()
//                } else if let errorMessage = viewModel.errorMessage {
//                    Spacer()
//                    Text(errorMessage)
//                        .foregroundColor(.red)
//                        .multilineTextAlignment(.center)
//                        .padding()
//                    Spacer()
//                } else if let dashboard = viewModel.dashboard {
//                    if dashboard.Internship.isEmpty {
//                        emptyStateView
//                    } else {
//                        internshipsListView(internships: dashboard.Internship)
//                    }
//                } else {
//                    emptyStateView
//                }
//            }
//            .navigationTitle("Internships")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    Button(action: {
//                        showingPostingView = true
//                    }) {
//                        Image(systemName: "plus.circle.fill")
//                            .font(.system(size: 20))
//                            .foregroundColor(.blue)
//                    }
//                }
//            }
//            .sheet(isPresented: $showingPostingView) {
//                CompanyInternshipPostingView(companyId: viewModel.companyId)
//            }
//            .sheet(isPresented: $showingApplicants) {
//                if let internshipId = selectedInternshipId,
//                   let internshipTitle = selectedInternshipTitle {
//                    CompanyApplicants(
//                        companyId: viewModel.companyId,
//                        userId: viewModel.userId,
//                        internshipId: internshipId,
//                        internshipTitle: internshipTitle
//                    )
//                }
//            }
//            .task {
//                if viewModel.dashboard == nil {
//                    await viewModel.fetchDashboard()
//                }
//            }
//        }
//    }
//
//    private var emptyStateView: some View {
//        VStack(spacing: 20) {
//            Spacer()
//
//            Image(systemName: "graduationcap")
//                .font(.system(size: 60))
//                .foregroundColor(.gray.opacity(0.5))
//
//            Text("No Internships Posted Yet")
//                .font(.system(size: 18, weight: .medium))
//                .foregroundColor(.gray)
//
//            Text("Start by posting your first internship opportunity")
//                .font(.system(size: 14))
//                .foregroundColor(.gray.opacity(0.8))
//                .multilineTextAlignment(.center)
//                .padding(.horizontal, 40)
//
//            Button(action: {
//                showingPostingView = true
//            }) {
//                HStack {
//                    Image(systemName: "plus.circle.fill")
//                        .foregroundColor(.white)
//                    Text("Post New Internship")
//                        .font(.system(size: 16, weight: .semibold))
//                        .foregroundColor(.white)
//                }
//                .padding(.horizontal, 20)
//                .padding(.vertical, 12)
//                .background(Color.blue)
//                .cornerRadius(10)
//            }
//            .padding(.top, 10)
//
//            Spacer()
//        }
//    }
//
//    private func internshipsListView(internships: [CompanyInternship]) -> some View {
//        ScrollView {
//            VStack(spacing: 12) {
//                ForEach(internships) { internship in
//                    internshipCard(internship)
//                }
//            }
//            .padding(.horizontal, 16)
//            .padding(.top, 16)
//            .padding(.bottom, 16)
//        }
//    }
//
//    private func internshipCard(_ item: CompanyInternship) -> some View {
//        VStack(alignment: .leading, spacing: 8) {
//            // Title + type + location
//            Text(item.jobintern_title)
//                .font(.system(size: 15, weight: .semibold))
//                .foregroundColor(.black)
//
//            Text("\(item.job_type ?? "internship") • \(item.job_location ?? "")")
//                .font(.system(size: 12))
//                .foregroundColor(.gray)
//
//            HStack {
//                Text("Status: \(item.status ?? "-")")
//                    .font(.system(size: 13, weight: .medium))
//                    .foregroundColor(.green)
//
//                Spacer()
//
//                Text("Approval: \(item.approval_status ?? "-")")
//                    .font(.system(size: 13, weight: .medium))
//                    .foregroundColor(.blue)
//            }
//
//            if let weeks = item.estimated_duration_weeks {
//                Text("Duration: \(weeks) wks")
//                    .font(.system(size: 12))
//                    .foregroundColor(.gray)
//            }
//
//            if let approvedBy = item.ApprovedBy {
//                Text("Approved by: \(approvedBy)")
//                    .font(.system(size: 11))
//                    .foregroundColor(.gray)
//            }
//
//            Divider()
//                .padding(.vertical, 4)
//
//            // Tech requirements
//            if !item.Skills.isEmpty {
//                Text("Tech Requirements :")
//                    .font(.system(size: 13, weight: .semibold))
//                    .foregroundColor(.black)
//
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(item.Skills) { skill in
//                        HStack {
//                            Text(skill.skill_name)
//                                .font(.system(size: 12))
//                            Spacer()
//                            if let count = skill.required_count {
//                                Text("\(count)")
//                                    .font(.system(size: 12, weight: .semibold))
//                            }
//                        }
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.blue.opacity(0.06))
//                        .cornerRadius(6)
//                    }
//                }
//            }
//
//            // Course requirements
//            if !item.CourseRequirements.isEmpty {
//                Text("Course Requirements :")
//                    .font(.system(size: 13, weight: .semibold))
//                    .foregroundColor(.black)
//                    .padding(.top, 6)
//
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(item.CourseRequirements) { course in
//                        HStack {
//                            Text(course.Course_Desc ?? "")
//                                .font(.system(size: 12))
//                            Spacer()
//                            Text(course.Required_Grade ?? "")
//                                .font(.system(size: 12, weight: .bold))
//                        }
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.blue.opacity(0.06))
//                        .cornerRadius(6)
//                    }
//                }
//            }
//
//            // Buttons
//            HStack(spacing: 8) {
//                Button("Applicants") {
//                    selectedInternshipId = item.jobintern_id
//                    selectedInternshipTitle = item.jobintern_title
//                    showingApplicants = true
//                }
//                .buttonStyle(CompanyPrimaryButtonStyle())
//
//                Button("Edit") {
//                    // TODO: open edit screen for this internship
//                }
//                .buttonStyle(CompanySecondaryButtonStyle())
//
//                Button("View Scheduled") {
//                    // TODO: open scheduled interviews view
//                }
//                .buttonStyle(CompanySecondaryDisabledButtonStyle())
//            }
//            .padding(.top, 8)
//        }
//        .padding(16)
//        .background(Color.white)
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//}
//
//// MARK: - Button Styles
//
//struct CompanyPrimaryButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .font(.system(size: 13, weight: .semibold))
//            .foregroundColor(.white)
//            .padding(.horizontal, 12)
//            .padding(.vertical, 8)
//            .background(Color.green.opacity(configuration.isPressed ? 0.8 : 1.0))
//            .cornerRadius(8)
//    }
//}
//
//struct CompanySecondaryButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .font(.system(size: 13, weight: .semibold))
//            .foregroundColor(.white)
//            .padding(.horizontal, 16)
//            .padding(.vertical, 8)
//            .background(Color.blue.opacity(configuration.isPressed ? 0.8 : 1.0))
//            .cornerRadius(8)
//    }
//}
//
//struct CompanySecondaryDisabledButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .font(.system(size: 13, weight: .semibold))
//            .foregroundColor(.white)
//            .padding(.horizontal, 12)
//            .padding(.vertical, 8)
//            .background(Color.gray.opacity(configuration.isPressed ? 0.7 : 0.9))
//            .cornerRadius(8)
//    }
//}






//
//  CompanyHome.swift
//  FYPILOMS
//
//  Created by Muhammad Zeeshan on 2025
//

//
//
////working just before view schedule
//import SwiftUI
//
//// MARK: - API Models (match JSON keys from /api/company/home/{companyId})
//
//struct CompanyHomeResponse: Codable {
//    let Message: String
//    let Status: String
//    let Company: CompanySummary
//    let Internship: [CompanyInternship]
//}
//
//struct CompanySummary: Codable {
//    let c_id: Int
//    let c_name: String
//    let c_email: String
//    let c_address: String?
//    let c_logo: String?
//}
//
//struct CompanyInternship: Codable, Identifiable {
//    var id: Int { jobintern_id }
//
//    let jobintern_id: Int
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
//    let status: String?
//    let approval_status: String?
//    let approval_date: String?
//    let deadline: String?
//    let post_date: String?
//    let image_url: String?
//
//    let Skills: [CompanySkill]
//    let CourseRequirements: [CompanyCourseRequirement]
//    let ApprovedBy: String?
//}
//
//struct CompanySkill: Codable, Identifiable {
//    var id: String { skill_name + (language_or_framework ?? "") }
//
//    let skill_name: String
//    let language_or_framework: String?
//    let required_count: Int?
//}
//
//struct CompanyCourseRequirement: Codable, Identifiable {
//    var id: String { (Course_No ?? "") + (Course_Desc ?? "") }
//
//    let Course_No: String?
//    let Course_Desc: String?
//    let Required_Grade: String?
//}
//
//// MARK: - View Model for Dashboard
//
//class CompanyDashboardViewModel: ObservableObject {
//    let userId: Int
//    let companyId: Int
//    let email: String?
//
//    @Published var isLoading = true
//    @Published var errorMessage: String?
//    @Published var dashboard: CompanyHomeResponse?
//    @Published var searchText = ""
//
//    let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
//
//    init(userId: Int = 0, companyId: Int = 0, email: String? = nil) {
//        self.userId = userId
//        self.companyId = companyId
//        self.email = email
//    }
//
//    @MainActor
//    func fetchDashboard() async {
//        isLoading = true
//        errorMessage = nil
//        defer { isLoading = false }
//
//        guard let url = URL(string: "\(apiBase)/api/company/home/\(companyId)") else {
//            errorMessage = "Invalid URL"
//            return
//        }
//
//        do {
//            let (data, response) = try await URLSession.shared.data(from: url)
//
//            if let http = response as? HTTPURLResponse,
//               !(200...299).contains(http.statusCode) {
//                errorMessage = "Server error: \(http.statusCode)"
//                return
//            }
//
//            let decoded = try JSONDecoder().decode(CompanyHomeResponse.self, from: data)
//
//            if decoded.Status.lowercased() != "success" {
//                errorMessage = decoded.Message
//                return
//            }
//
//            dashboard = decoded
//
//        } catch {
//            errorMessage = "Failed to load data: \(error.localizedDescription)"
//        }
//    }
//
//    var filteredInternships: [CompanyInternship] {
//        guard let internships = dashboard?.Internship else { return [] }
//
//        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else {
//            return internships
//        }
//        let query = searchText.lowercased()
//        return internships.filter { $0.jobintern_title.lowercased().contains(query) }
//    }
//
//    var initialsText: String {
//        if let name = dashboard?.Company.c_name, !name.isEmpty {
//            let comps = name.split(separator: " ")
//            let initials = comps.prefix(2).compactMap { $0.first }.map { String($0) }
//            return initials.joined().uppercased()
//        }
//        if let email = email, let first = email.first {
//            return String(first).uppercased()
//        }
//        return "C"
//    }
//}
//
//// MARK: - Main Company Home View
//
//struct CompanyHome: View {
//    let companyId: Int
//        let userId: Int
//        let internshipId: Int
//        let internshipTitle: String
//    // passed from Login route
//
//    let email: String?
//
//    @StateObject private var dashboardViewModel: CompanyDashboardViewModel
//    @Environment(\.dismiss) private var dismiss
//
//    init(userId: Int, companyId: Int, email: String?) {
//        self.userId = userId
//        self.companyId = companyId
//        self.email = email
//        _dashboardViewModel = StateObject(wrappedValue: CompanyDashboardViewModel(
//            userId: userId,
//            companyId: companyId,
//            email: email
//        ))
//    }
//
//    var body: some View {
//        TabView {
//            CompanyHomeDashboard(viewModel: dashboardViewModel, dismiss: dismiss)
//                .tabItem {
//                    Label("Home", systemImage: "house.fill")
//                }
//
//            CompanyInternshipsView(viewModel: dashboardViewModel)
//                .tabItem {
//                    Label("Internships", systemImage: "graduationcap.fill")
//                }
//
//            CompanyInternees(companyId: companyId, userId: userId)
//                .tabItem {
//                    Label("Internees", systemImage: "person.3.fill")
//                }
//        }
//        .accentColor(.blue)
//        .navigationBarBackButtonHidden(true)
//        .onAppear {
//            // Tab bar appearance fix
//            let appearance = UITabBarAppearance()
//            appearance.configureWithOpaqueBackground()
//            appearance.backgroundColor = UIColor.systemBackground
//
//            UITabBar.appearance().standardAppearance = appearance
//            UITabBar.appearance().scrollEdgeAppearance = appearance
//        }
//    }
//}
//
//// MARK: - Company Home Dashboard (Home Tab)
//
//// MARK: - Company Home Dashboard (Home Tab)
//
//struct CompanyHomeDashboard: View {
//    @ObservedObject var viewModel: CompanyDashboardViewModel
//    let dismiss: DismissAction
//
//    @State private var showingApplicants = false
//    @State private var selectedInternshipId: Int?
//    @State private var selectedInternshipTitle: String?
//
//    // Sidebar state
//    @State private var isSidebarOpen = false
//
//    var body: some View {
//        ZStack {
//            // MAIN CONTENT
//            VStack(spacing: 0) {
//                header
//
//                // 🔍 Search bar upar, header ke neeche
//                searchBar
//                    .padding(.horizontal, 16)
//                    .padding(.top, 8)
//
//                if viewModel.isLoading {
//                    Spacer()
//                    ProgressView()
//                    Spacer()
//                } else if let errorMessage = viewModel.errorMessage {
//                    Spacer()
//                    Text(errorMessage)
//                        .foregroundColor(.red)
//                        .multilineTextAlignment(.center)
//                        .padding()
//                    Spacer()
//                } else if let dashboard = viewModel.dashboard {
//                    ScrollView {
//                        VStack(spacing: 16) {
//                            overviewCard(internships: dashboard.Internship)
//
//                            ForEach(viewModel.filteredInternships) { internship in
//                                internshipCard(internship)
//                            }
//                        }
//                        .padding(.horizontal, 16)
//                        .padding(.top, 16)
//                        .padding(.bottom, 8)
//                    }
//                } else {
//                    Spacer()
//                    Text("No data.")
//                    Spacer()
//                }
//            }
//            .background(Color(white: 0.97).ignoresSafeArea())
//            .navigationBarHidden(true)
//            .task {
//                await viewModel.fetchDashboard()
//            }
//            .navigationDestination(isPresented: $showingApplicants) {
//                if let internshipId = selectedInternshipId,
//                   let internshipTitle = selectedInternshipTitle {
//                    CompanyApplicants(
//                        companyId: viewModel.companyId,
//                        userId: viewModel.userId,
//                        internshipId: internshipId,
//                        internshipTitle: internshipTitle
//                    )
//                }
//            }
//            .offset(x: isSidebarOpen ? 200 : 0) // CHANGED: from 250 to 200
//            .animation(.easeInOut(duration: 0.3), value: isSidebarOpen)
//            .disabled(isSidebarOpen)
//
//            // Side Menu
//            if isSidebarOpen {
//                Color.black.opacity(0.3)
//                    .ignoresSafeArea()
//                    .onTapGesture {
//                        withAnimation {
//                            isSidebarOpen = false
//                        }
//                    }
//
//                HStack(spacing: 0) {
//                    sideMenu
//                    Spacer()
//                }
//                .transition(.move(edge: .leading))
//            }
//        }
//    }
//
//    private var header: some View {
//        HStack {
//            Button(action: {
//                withAnimation {
//                    isSidebarOpen.toggle()
//                }
//            }) {
//                Image(systemName: "line.3.horizontal")
//                    .font(.system(size: 22, weight: .medium))
//                    .foregroundColor(.black)
//            }
//
//            Spacer()
//
//            VStack(spacing: 2) {
//                Text(viewModel.dashboard?.Company.c_name ?? "Company Home")
//                    .font(.system(size: 18, weight: .semibold))
//                    .foregroundColor(.black)
//
//                Text(viewModel.dashboard?.Company.c_email ?? viewModel.email ?? "")
//                    .font(.system(size: 11))
//                    .foregroundColor(.gray)
//            }
//
//            Spacer()
//
//            if let logoPath = viewModel.dashboard?.Company.c_logo,
//               !logoPath.isEmpty,
//               let url = URL(string: viewModel.apiBase + logoPath) {
//                AsyncImage(url: url) { phase in
//                    switch phase {
//                    case .empty:
//                        ProgressView()
//                            .frame(width: 32, height: 32)
//                    case .success(let image):
//                        image
//                            .resizable()
//                            .scaledToFill()
//                            .frame(width: 32, height: 32)
//                            .clipShape(Circle())
//                    case .failure:
//                        placeholderLogo
//                    @unknown default:
//                        placeholderLogo
//                    }
//                }
//            } else {
//                placeholderLogo
//            }
//        }
//        .padding(.horizontal, 16)
//        .padding(.vertical, 12)
//        .background(Color.white)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    private var placeholderLogo: some View {
//        Circle()
//            .fill(Color.gray.opacity(0.3))
//            .overlay(
//                Text(viewModel.initialsText)
//                    .font(.system(size: 12, weight: .bold))
//                    .foregroundColor(.white)
//            )
//            .frame(width: 32, height: 32)
//    }
//
//    private var searchBar: some View {
//        HStack {
//            Image(systemName: "magnifyingglass")
//                .foregroundColor(.gray)
//            TextField("Search internships...", text: $viewModel.searchText)
//                .font(.system(size: 14))
//        }
//        .padding(.horizontal, 12)
//        .frame(height: 40)
//        .background(Color.white)
//        .cornerRadius(20)
//        .shadow(color: Color.black.opacity(0.03), radius: 3, y: 1)
//    }
//
//    // MARK: - Side Menu
//    var sideMenu: some View {
//        VStack(alignment: .leading, spacing: 0) {
//            // Header with company info
//            HStack(spacing: 12) {
//                if let logoPath = viewModel.dashboard?.Company.c_logo,
//                   !logoPath.isEmpty,
//                   let url = URL(string: viewModel.apiBase + logoPath) {
//                    AsyncImage(url: url) { phase in
//                        switch phase {
//                        case .empty:
//                            placeholderMenuLogo
//                        case .success(let image):
//                            image
//                                .resizable()
//                                .scaledToFill()
//                                .frame(width: 40, height: 40)
//                                .clipShape(Circle())
//                        case .failure:
//                            placeholderMenuLogo
//                        @unknown default:
//                            placeholderMenuLogo
//                        }
//                    }
//                    .frame(width: 40, height: 40)
//                    .clipShape(Circle())
//                } else {
//                    placeholderMenuLogo
//                }
//
//                VStack(alignment: .leading, spacing: 2) {
//                    Text(viewModel.dashboard?.Company.c_name ?? "Company")
//                        .font(.system(size: 14, weight: .semibold))
//                        .foregroundColor(.white)
//                    Text(viewModel.dashboard?.Company.c_email ?? viewModel.email ?? "")
//                        .font(.system(size: 10))
//                        .foregroundColor(.white.opacity(0.8))
//                }
//            }
//            .padding(.horizontal, 16)
//            .padding(.top, 60) // Includes safe area
//            .padding(.bottom, 20)
//            .background(Color.blue)
//
//            // Menu Items
//            VStack(alignment: .leading, spacing: 0) {
//                // Actions Section
//                Text("ACTIONS")
//                    .font(.system(size: 12, weight: .semibold))
//                    .foregroundColor(.gray)
//                    .padding(.horizontal, 16)
//                    .padding(.top, 20)
//                    .padding(.bottom, 8)
//
//                // Logout Action
//                Button(action: {
//                    logout()
//                }) {
//                    HStack {
//                        Image(systemName: "rectangle.portrait.and.arrow.right")
//                            .font(.system(size: 16))
//                            .foregroundColor(.red)
//                            .frame(width: 24)
//
//                        Text("Logout")
//                            .font(.system(size: 15, weight: .medium))
//                            .foregroundColor(.primary)
//
//                        Spacer()
//
//                        Image(systemName: "chevron.right")
//                            .font(.caption)
//                            .foregroundColor(.gray)
//                    }
//                    .padding(.horizontal, 16)
//                    .padding(.vertical, 12)
//                }
//
//                Spacer()
//            }
//            .background(Color.white)
//            .frame(maxHeight: .infinity)
//        }
//        .frame(width: 200)
//        .frame(maxHeight: .infinity)
//        .background(Color.white)
//        .edgesIgnoringSafeArea(.all) // CHANGED: from .vertical to .all
//    }
//
//    private var placeholderMenuLogo: some View {
//        Circle()
//            .fill(Color.white.opacity(0.2))
//            .frame(width: 40, height: 40)
//            .overlay(
//                Text(viewModel.initialsText)
//                    .font(.system(size: 16, weight: .bold))
//                    .foregroundColor(.white)
//            )
//    }
//
//    // MARK: - Functions
//
//    func logout() {
//        withAnimation {
//            isSidebarOpen = false
//        }
//
//        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
//            dismiss()
//        }
//    }
//
//    // Rest of the code remains the same...
//
//    // Welcome card function rehne diya, sirf use comment kiya hai
//    private func welcomeCard(company: CompanySummary) -> some View {
//        VStack(spacing: 6) {
//            Text("Welcome, \(company.c_name)")
//                .font(.system(size: 16, weight: .semibold))
//                .multilineTextAlignment(.center)
//        }
//        .padding(12)
//        .frame(maxWidth: .infinity)
//        .background(Color.white)
//        .cornerRadius(10)
//        .shadow(color: Color.black.opacity(0.04), radius: 3, y: 1)
//    }
//
//    private func overviewCard(internships: [CompanyInternship]) -> some View {
//        let totalPosted = internships.count
//        let approvedActive = internships.filter {
//            ($0.status ?? "").lowercased() == "active" &&
//            ($0.approval_status ?? "").lowercased() == "approved"
//        }.count
//        let pending = internships.filter {
//            ($0.approval_status ?? "").lowercased() == "pending"
//        }.count
//        let rejected = internships.filter {
//            ($0.approval_status ?? "").lowercased() == "rejected"
//        }.count
//
//        return VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                Spacer()
//                Text("Internship Overview")
//                    .font(.system(size: 16, weight: .semibold))
//                    .foregroundColor(Color.blue)
//                Spacer()
//            }
//
//            statRow(title: "Total Posted", value: totalPosted, color: .black)
//            statRow(title: "Approved & Active", value: approvedActive, color: .green)
//            statRow(title: "Pending", value: pending, color: .orange)
//            statRow(title: "Rejected", value: rejected, color: .red)
//        }
//        .padding(16)
//        .background(Color.white)
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    private func statRow(title: String, value: Int, color: Color) -> some View {
//        HStack {
//            Text(title)
//                .font(.system(size: 14))
//                .foregroundColor(.gray)
//            Spacer()
//            Text("\(value)")
//                .font(.system(size: 16, weight: .semibold))
//                .foregroundColor(color)
//        }
//    }
//
//    private func internshipCard(_ item: CompanyInternship) -> some View {
//        VStack(alignment: .leading, spacing: 8) {
//            // Title + type + location
//            Text(item.jobintern_title)
//                .font(.system(size: 15, weight: .semibold))
//                .foregroundColor(.black)
//
//            Text("\(item.job_type ?? "internship") • \(item.job_location ?? "")")
//                .font(.system(size: 12))
//                .foregroundColor(.gray)
//
//            HStack {
//                Text("Status: \(item.status ?? "-")")
//                    .font(.system(size: 13, weight: .medium))
//                    .foregroundColor(.green)
//
//                Spacer()
//
//                Text("Approval: \(item.approval_status ?? "-")")
//                    .font(.system(size: 13, weight: .medium))
//                    .foregroundColor(.blue)
//            }
//
//            if let weeks = item.estimated_duration_weeks {
//                Text("Duration: \(weeks) wks")
//                    .font(.system(size: 12))
//                    .foregroundColor(.gray)
//            }
//
//            if let approvedBy = item.ApprovedBy {
//                Text("Approved by: \(approvedBy)")
//                    .font(.system(size: 11))
//                    .foregroundColor(.gray)
//            }
//
//            Divider()
//                .padding(.vertical, 4)
//
//            // Tech requirements
//            if !item.Skills.isEmpty {
//                Text("Tech Requirements :")
//                    .font(.system(size: 13, weight: .semibold))
//                    .foregroundColor(.black)
//
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(item.Skills) { skill in
//                        HStack {
//                            Text(skill.skill_name)
//                                .font(.system(size: 12))
//                            Spacer()
//                            if let count = skill.required_count {
//                                Text("\(count)")
//                                    .font(.system(size: 12, weight: .semibold))
//                            }
//                        }
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.blue.opacity(0.06))
//                        .cornerRadius(6)
//                    }
//                }
//            }
//
//            // Course requirements
//            if !item.CourseRequirements.isEmpty {
//                Text("Course Requirements :")
//                    .font(.system(size: 13, weight: .semibold))
//                    .foregroundColor(.black)
//                    .padding(.top, 6)
//
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(item.CourseRequirements) { course in
//                        HStack {
//                            Text(course.Course_Desc ?? "")
//                                .font(.system(size: 12))
//                            Spacer()
//                            Text(course.Required_Grade ?? "")
//                                .font(.system(size: 12, weight: .bold))
//                        }
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.blue.opacity(0.06))
//                        .cornerRadius(6)
//                    }
//                }
//            }
//
//            // Buttons
//            HStack(spacing: 8) {
//                Button("Applicants") {
//                    selectedInternshipId = item.jobintern_id
//                    selectedInternshipTitle = item.jobintern_title
//                    showingApplicants = true
//                }
//                .buttonStyle(CompanyPrimaryButtonStyle())
//
//                Button("Edit") {
//                    // TODO: open edit screen for this internship
//                }
//                .buttonStyle(CompanySecondaryButtonStyle())
//
//                NavigationLink(destination: CompanyScheduledInterviews(
//                    companyId: companyId,
//                    userId: userId,
//                    internshipId: internshipId,
//                    internshipTitle: internshipTitle
//                )) {
//                    Text("View Scheduled")
//                }
//                .buttonStyle(CompanySecondaryDisabledButtonStyle())
//            }
//            .padding(.top, 8)
//        }
//        .padding(16)
//        .background(Color.white)
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//}
//
//// MARK: - Company Internships View (Internships Tab)
//
//struct CompanyInternshipsView: View {
//    @ObservedObject var viewModel: CompanyDashboardViewModel
//
//    @State private var showingPostingView = false
//    @State private var showingApplicants = false
//    @State private var selectedInternshipId: Int?
//    @State private var selectedInternshipTitle: String?
//
//    var body: some View {
//        NavigationView {
//            VStack {
//                if viewModel.isLoading {
//                    Spacer()
//                    ProgressView()
//                    Spacer()
//                } else if let errorMessage = viewModel.errorMessage {
//                    Spacer()
//                    Text(errorMessage)
//                        .foregroundColor(.red)
//                        .multilineTextAlignment(.center)
//                        .padding()
//                    Spacer()
//                } else if let dashboard = viewModel.dashboard {
//                    if dashboard.Internship.isEmpty {
//                        emptyStateView
//                    } else {
//                        internshipsListView(internships: dashboard.Internship)
//                    }
//                } else {
//                    emptyStateView
//                }
//            }
//            .navigationTitle("Internships")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    Button(action: {
//                        showingPostingView = true
//                    }) {
//                        Image(systemName: "plus.circle.fill")
//                            .font(.system(size: 20))
//                            .foregroundColor(.blue)
//                    }
//                }
//            }
//            .sheet(isPresented: $showingPostingView) {
//                CompanyInternshipPostingView(companyId: viewModel.companyId)
//            }
//            .sheet(isPresented: $showingApplicants) {
//                if let internshipId = selectedInternshipId,
//                   let internshipTitle = selectedInternshipTitle {
//                    CompanyApplicants(
//                        companyId: viewModel.companyId,
//                        userId: viewModel.userId,
//                        internshipId: internshipId,
//                        internshipTitle: internshipTitle
//                    )
//                }
//            }
//            .task {
//                if viewModel.dashboard == nil {
//                    await viewModel.fetchDashboard()
//                }
//            }
//        }
//    }
//
//    private var emptyStateView: some View {
//        VStack(spacing: 20) {
//            Spacer()
//
//            Image(systemName: "graduationcap")
//                .font(.system(size: 60))
//                .foregroundColor(.gray.opacity(0.5))
//
//            Text("No Internships Posted Yet")
//                .font(.system(size: 18, weight: .medium))
//                .foregroundColor(.gray)
//
//            Text("Start by posting your first internship opportunity")
//                .font(.system(size: 14))
//                .foregroundColor(.gray.opacity(0.8))
//                .multilineTextAlignment(.center)
//                .padding(.horizontal, 40)
//
//            Button(action: {
//                showingPostingView = true
//            }) {
//                HStack {
//                    Image(systemName: "plus.circle.fill")
//                        .foregroundColor(.white)
//                    Text("Post New Internship")
//                        .font(.system(size: 16, weight: .semibold))
//                        .foregroundColor(.white)
//                }
//                .padding(.horizontal, 20)
//                .padding(.vertical, 12)
//                .background(Color.blue)
//                .cornerRadius(10)
//            }
//            .padding(.top, 10)
//
//            Spacer()
//        }
//    }
//
//    private func internshipsListView(internships: [CompanyInternship]) -> some View {
//        ScrollView {
//            VStack(spacing: 12) {
//                ForEach(internships) { internship in
//                    internshipCard(internship)
//                }
//            }
//            .padding(.horizontal, 16)
//            .padding(.top, 16)
//            .padding(.bottom, 16)
//        }
//    }
//
//    private func internshipCard(_ item: CompanyInternship) -> some View {
//        VStack(alignment: .leading, spacing: 8) {
//            // Title + type + location
//            Text(item.jobintern_title)
//                .font(.system(size: 15, weight: .semibold))
//                .foregroundColor(.black)
//
//            Text("\(item.job_type ?? "internship") • \(item.job_location ?? "")")
//                .font(.system(size: 12))
//                .foregroundColor(.gray)
//
//            HStack {
//                Text("Status: \(item.status ?? "-")")
//                    .font(.system(size: 13, weight: .medium))
//                    .foregroundColor(.green)
//
//                Spacer()
//
//                Text("Approval: \(item.approval_status ?? "-")")
//                    .font(.system(size: 13, weight: .medium))
//                    .foregroundColor(.blue)
//            }
//
//            if let weeks = item.estimated_duration_weeks {
//                Text("Duration: \(weeks) wks")
//                    .font(.system(size: 12))
//                    .foregroundColor(.gray)
//            }
//
//            if let approvedBy = item.ApprovedBy {
//                Text("Approved by: \(approvedBy)")
//                    .font(.system(size: 11))
//                    .foregroundColor(.gray)
//            }
//
//            Divider()
//                .padding(.vertical, 4)
//
//            // Tech requirements
//            if !item.Skills.isEmpty {
//                Text("Tech Requirements :")
//                    .font(.system(size: 13, weight: .semibold))
//                    .foregroundColor(.black)
//
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(item.Skills) { skill in
//                        HStack {
//                            Text(skill.skill_name)
//                                .font(.system(size: 12))
//                            Spacer()
//                            if let count = skill.required_count {
//                                Text("\(count)")
//                                    .font(.system(size: 12, weight: .semibold))
//                            }
//                        }
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.blue.opacity(0.06))
//                        .cornerRadius(6)
//                    }
//                }
//            }
//
//            // Course requirements
//            if !item.CourseRequirements.isEmpty {
//                Text("Course Requirements :")
//                    .font(.system(size: 13, weight: .semibold))
//                    .foregroundColor(.black)
//                    .padding(.top, 6)
//
//                VStack(alignment: .leading, spacing: 4) {
//                    ForEach(item.CourseRequirements) { course in
//                        HStack {
//                            Text(course.Course_Desc ?? "")
//                                .font(.system(size: 12))
//                            Spacer()
//                            Text(course.Required_Grade ?? "")
//                                .font(.system(size: 12, weight: .bold))
//                        }
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.blue.opacity(0.06))
//                        .cornerRadius(6)
//                    }
//                }
//            }
//
//            // Buttons
//            HStack(spacing: 8) {
//                Button("Applicants") {
//                    selectedInternshipId = item.jobintern_id
//                    selectedInternshipTitle = item.jobintern_title
//                    showingApplicants = true
//                }
//                .buttonStyle(CompanyPrimaryButtonStyle())
//
//                Button("Edit") {
//                    // TODO: open edit screen for this internship
//                }
//                .buttonStyle(CompanySecondaryButtonStyle())
//
//                Button("View Scheduled") {
//                    // TODO: open scheduled interviews view
//                }
//                .buttonStyle(CompanySecondaryDisabledButtonStyle())
//            }
//            .padding(.top, 8)
//        }
//        .padding(16)
//        .background(Color.white)
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//}
//
//// MARK: - Button Styles
//
//struct CompanyPrimaryButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .font(.system(size: 13, weight: .semibold))
//            .foregroundColor(.white)
//            .padding(.horizontal, 12)
//            .padding(.vertical, 8)
//            .background(Color.green.opacity(configuration.isPressed ? 0.8 : 1.0))
//            .cornerRadius(8)
//    }
//}
//
//struct CompanySecondaryButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .font(.system(size: 13, weight: .semibold))
//            .foregroundColor(.white)
//            .padding(.horizontal, 16)
//            .padding(.vertical, 8)
//            .background(Color.blue.opacity(configuration.isPressed ? 0.8 : 1.0))
//            .cornerRadius(8)
//    }
//}
//
//struct CompanySecondaryDisabledButtonStyle: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration.label
//            .font(.system(size: 13, weight: .semibold))
//            .foregroundColor(.white)
//            .padding(.horizontal, 12)
//            .padding(.vertical, 8)
//            .background(Color.gray.opacity(configuration.isPressed ? 0.7 : 0.9))
//            .cornerRadius(8)
//    }
//}
//
//// MARK: - Menu Row Component (Reused from ADHome)
//struct MenuRoww: View {
//    let icon: String
//    let title: String
//    let color: Color
//    let action: () -> Void
//
//    var body: some View {
//        Button(action: action) {
//            HStack {
//                Image(systemName: icon)
//                    .font(.system(size: 18))
//                    .foregroundColor(color)
//                    .frame(width: 24)
//
//                Text(title)
//                    .font(.body)
//                    .foregroundColor(.primary)
//                    .fontWeight(.medium)
//
//                Spacer()
//
//                Image(systemName: "chevron.right")
//                    .font(.caption)
//                    .foregroundColor(.gray)
//            }
//            .padding(.horizontal, 20)
//            .padding(.vertical, 12)
//        }
//        .background(Color.white)
//    }
//}
//
//// MARK: - Preview
//struct CompanyHome_Previews: PreviewProvider {
//    static var previews: some View {
//        CompanyHome(userId: 1, companyId: 1, email: "company@example.com")
//    }
//}

import SwiftUI

// MARK: - API Models (match JSON keys from /api/company/home/{companyId})

struct CompanyHomeResponse: Codable {
    let Message: String
    let Status: String
    let Company: CompanySummary
    let Internship: [CompanyInternship]
}

struct CompanySummary: Codable {
    let c_id: Int
    let c_name: String
    let c_email: String
    let c_address: String?
    let c_logo: String?
    let c_focalperson: String?
}

struct CompanyInternship: Codable, Identifiable {
    var id: Int { jobintern_id }

    let jobintern_id: Int
    let jobintern_title: String
    let job_description: String?
    let job_type: String?
    let job_location: String?
    let work_mode: String?
    let stipend_amount: Double?
    let employment_type: String?
    let estimated_duration_weeks: Int?
    let min_cgpa: Double?
    let Required_Semester: Int?
    let status: String?
    let approval_status: String?
    let approval_date: String?
    let deadline: String?
    let post_date: String?
    let image_url: String?

    let Skills: [CompanySkill]
    let CourseRequirements: [CompanyCourseRequirement]
    let ApprovedBy: String?
}

struct CompanySkill: Codable, Identifiable {
    var id: String { skill_name + (language_or_framework ?? "") }

    let skill_name: String
    let language_or_framework: String?
    let required_count: Int?
}

struct CompanyCourseRequirement: Codable, Identifiable {
    var id: String { (Course_No ?? "") + (Course_Desc ?? "") }

    let Course_No: String?
    let Course_Desc: String?
    let Required_Grade: String?
}

// MARK: - View Model for Dashboard

class CompanyDashboardViewModel: ObservableObject {
    let userId: Int
    let companyId: Int
    let email: String?
    
    @Published var isLoading = true
    @Published var errorMessage: String?
    @Published var dashboard: CompanyHomeResponse?
    @Published var searchText = ""
    
    let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
    
    init(userId: Int = 0, companyId: Int = 0, email: String? = nil) {
        self.userId = userId
        self.companyId = companyId
        self.email = email
    }
    
    @MainActor
    func fetchDashboard() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        guard let url = URL(string: "\(apiBase)/api/company/home/\(companyId)") else {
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

            let decoded = try JSONDecoder().decode(CompanyHomeResponse.self, from: data)

            if decoded.Status.lowercased() != "success" {
                errorMessage = decoded.Message
                return
            }

            // Debug logging to verify focal person is in response
            let company = decoded.Company
            print("🔵 Company data loaded:")
            print("   Name: \(company.c_name)")
            print("   Email: \(company.c_email)")
            print("   Address: \(company.c_address ?? "nil")")
            print("   Focal Person: \(company.c_focalperson ?? "nil")")
            print("   Logo: \(company.c_logo ?? "nil")")

            dashboard = decoded

        } catch {
            errorMessage = "Failed to load data: \(error.localizedDescription)"
        }
    }
    
    var filteredInternships: [CompanyInternship] {
        guard let internships = dashboard?.Internship else { return [] }
        
        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else {
            return internships
        }
        let query = searchText.lowercased()
        return internships.filter { $0.jobintern_title.lowercased().contains(query) }
    }
    
    var initialsText: String {
        if let name = dashboard?.Company.c_name, !name.isEmpty {
            let comps = name.split(separator: " ")
            let initials = comps.prefix(2).compactMap { $0.first }.map { String($0) }
            return initials.joined().uppercased()
        }
        if let email = email, let first = email.first {
            return String(first).uppercased()
        }
        return "C"
    }
}

// MARK: - Main Company Home View

struct CompanyHome: View {
    // These are passed from Login
    let userId: Int
    let companyId: Int
    let email: String?
    
    @StateObject private var dashboardViewModel: CompanyDashboardViewModel
    @Environment(\.dismiss) private var dismiss
    
    init(userId: Int, companyId: Int, email: String?) {
        self.userId = userId
        self.companyId = companyId
        self.email = email
        _dashboardViewModel = StateObject(wrappedValue: CompanyDashboardViewModel(
            userId: userId,
            companyId: companyId,
            email: email
        ))
    }

    var body: some View {
        TabView {
            CompanyHomeDashboard(
                viewModel: dashboardViewModel,
                dismiss: dismiss,
                companyId: companyId,
                userId: userId
            )
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            
            CompanyInternshipsView(viewModel: dashboardViewModel)
                .tabItem {
                    Label("Internships", systemImage: "graduationcap.fill")
                }
            
            CompanyInternees(companyId: companyId, userId: userId)
                .tabItem {
                    Label("Internees", systemImage: "person.3.fill")
                }
        }
        .accentColor(.blue)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            // Tab bar appearance fix
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor.systemBackground
            
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

// MARK: - Company Home Dashboard (Home Tab)

struct CompanyHomeDashboard: View {
    @ObservedObject var viewModel: CompanyDashboardViewModel
    let dismiss: DismissAction
    
    // These are passed from CompanyHome
    let companyId: Int
    let userId: Int
    
    @State private var showingApplicants = false
    @State private var selectedInternshipId: Int?
    @State private var selectedInternshipTitle: String?
    
    // For "View Scheduled" navigation
    @State private var showingScheduledInterviews = false
    @State private var selectedScheduledInternshipId: Int?
    @State private var selectedScheduledInternshipTitle: String?
    
    // For editing internship
    @State private var showingEditInternship = false
    @State private var internshipToEdit: CompanyInternship?
    
    // Sidebar state
    @State private var isSidebarOpen = false
    @State private var showingChangePassword = false
    @State private var showingProfileSettings = false
    
    var body: some View {
        ZStack {
            // MAIN CONTENT
            VStack(spacing: 0) {
                header
                
                // 🔍 Search bar upar, header ke neeche
                searchBar
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                
                if viewModel.isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else if let errorMessage = viewModel.errorMessage {
                    Spacer()
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding()
                    Spacer()
                } else if let dashboard = viewModel.dashboard {
                    ScrollView {
                        VStack(spacing: 16) {
                            overviewCard(internships: dashboard.Internship)

                            ForEach(viewModel.filteredInternships) { internship in
                                internshipCard(internship)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .padding(.bottom, 8)
                    }
                } else {
                    Spacer()
                    Text("No data.")
                    Spacer()
                }
            }
            .background(Color(white: 0.97).ignoresSafeArea())
            .navigationBarHidden(true)
            .task {
                await viewModel.fetchDashboard()
            }
            // Navigation for Applicants
            .navigationDestination(isPresented: $showingApplicants) {
                if let internshipId = selectedInternshipId,
                   let internshipTitle = selectedInternshipTitle {
                    CompanyApplicants(
                        companyId: companyId,
                        userId: userId,
                        internshipId: internshipId,
                        internshipTitle: internshipTitle
                    )
                }
            }
            // Navigation for Scheduled Interviews
            .navigationDestination(isPresented: $showingScheduledInterviews) {
                if let internshipId = selectedScheduledInternshipId,
                   let internshipTitle = selectedScheduledInternshipTitle {
                    CompanyScheduledInterviews(
                        companyId: companyId,
                        userId: userId,
                        internshipId: internshipId,
                        internshipTitle: internshipTitle
                    )
                }
            }
            .sheet(isPresented: $showingEditInternship) {
                if let internship = internshipToEdit {
                    CompanyInternshipPostingView(
                        companyId: companyId,
                        internshipToEdit: internship
                    )
                    .onDisappear {
                        Task {
                            await viewModel.fetchDashboard()
                        }
                    }
                }
            }
            .sheet(isPresented: $showingChangePassword) {
                CompanyChangePasswordView(companyId: companyId)
            }
            .sheet(isPresented: $showingProfileSettings) {
                CompanyProfileSettingsView(
                    companyId: companyId,
                    initialCompanyName: viewModel.dashboard?.Company.c_name,
                    initialEmail: viewModel.dashboard?.Company.c_email,
                    initialAddress: viewModel.dashboard?.Company.c_address,
                    initialFocalPerson: viewModel.dashboard?.Company.c_focalperson,
                    initialLogo: viewModel.dashboard?.Company.c_logo
                )
                .onDisappear {
                    // Refresh dashboard after profile update
                    Task {
                        await viewModel.fetchDashboard()
                    }
                }
            }
            .offset(x: isSidebarOpen ? 200 : 0)
            .animation(.easeInOut(duration: 0.3), value: isSidebarOpen)
            .disabled(isSidebarOpen)
            
            // Side Menu
            if isSidebarOpen {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation {
                            isSidebarOpen = false
                        }
                    }
                
                HStack(spacing: 0) {
                    sideMenu
                    Spacer()
                }
                .transition(.move(edge: .leading))
            }
        }
    }
    
    private var header: some View {
        HStack {
            Button(action: {
                withAnimation {
                    isSidebarOpen.toggle()
                }
            }) {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(.black)
            }

            Spacer()

            VStack(spacing: 2) {
                Text(viewModel.dashboard?.Company.c_name ?? "Company Home")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.black)

                Text(viewModel.dashboard?.Company.c_email ?? viewModel.email ?? "")
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
            }

            Spacer()

            if let logoPath = viewModel.dashboard?.Company.c_logo,
               !logoPath.isEmpty,
               let url = URL(string: viewModel.apiBase + logoPath) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(width: 32, height: 32)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 32, height: 32)
                            .clipShape(Circle())
                    case .failure:
                        placeholderLogo
                    @unknown default:
                        placeholderLogo
                    }
                }
            } else {
                placeholderLogo
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }

    private var placeholderLogo: some View {
        Circle()
            .fill(Color.gray.opacity(0.3))
            .overlay(
                Text(viewModel.initialsText)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
            )
            .frame(width: 32, height: 32)
    }
    
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            TextField("Search internships...", text: $viewModel.searchText)
                .font(.system(size: 14))
        }
        .padding(.horizontal, 12)
        .frame(height: 40)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.03), radius: 3, y: 1)
    }

    // MARK: - Side Menu
    var sideMenu: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header with company info
            HStack(spacing: 12) {
                if let logoPath = viewModel.dashboard?.Company.c_logo,
                   !logoPath.isEmpty,
                   let url = URL(string: viewModel.apiBase + logoPath) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            placeholderMenuLogo
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 40, height: 40)
                                .clipShape(Circle())
                        case .failure:
                            placeholderMenuLogo
                        @unknown default:
                            placeholderMenuLogo
                        }
                    }
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
                } else {
                    placeholderMenuLogo
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(viewModel.dashboard?.Company.c_name ?? "Company")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    Text(viewModel.dashboard?.Company.c_email ?? viewModel.email ?? "")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 60)
            .padding(.bottom, 20)
            .background(Color.blue)

            // Menu Items
            VStack(alignment: .leading, spacing: 0) {
                // Actions Section
                Text("ACTIONS")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.gray)
                    .padding(.horizontal, 16)
                    .padding(.top, 20)
                    .padding(.bottom, 8)
                
                // Change Password Action
                Button(action: {
                    withAnimation {
                        isSidebarOpen = false
                    }
                    showingChangePassword = true
                }) {
                    HStack {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.blue)
                            .frame(width: 24)
                        
                        Text("Change Password")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
                
                Divider()
                    .padding(.leading, 40)
                
                // Profile Settings Action
                Button(action: {
                    withAnimation {
                        isSidebarOpen = false
                    }
                    showingProfileSettings = true
                }) {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.blue)
                            .frame(width: 24)
                        
                        Text("Profile Settings")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
                
                Divider()
                    .padding(.leading, 40)
                
                // Logout Action
                Button(action: {
                    logout()
                }) {
                    HStack {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .font(.system(size: 16))
                            .foregroundColor(.red)
                            .frame(width: 24)
                        
                        Text("Logout")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
                
                Spacer()
            }
            .background(Color.white)
            .frame(maxHeight: .infinity)
        }
        .frame(width: 200)
        .frame(maxHeight: .infinity)
        .background(Color.white)
        .edgesIgnoringSafeArea(.all)
    }
    
    private var placeholderMenuLogo: some View {
        Circle()
            .fill(Color.white.opacity(0.2))
            .frame(width: 40, height: 40)
            .overlay(
                Text(viewModel.initialsText)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
            )
    }
    
    // MARK: - Functions
    
    func logout() {
        withAnimation {
            isSidebarOpen = false
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            dismiss()
        }
    }
    
    // Welcome card function rehne diya, sirf use comment kiya hai
    private func welcomeCard(company: CompanySummary) -> some View {
        VStack(spacing: 6) {
            Text("Welcome, \(company.c_name)")
                .font(.system(size: 16, weight: .semibold))
                .multilineTextAlignment(.center)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.04), radius: 3, y: 1)
    }

    private func overviewCard(internships: [CompanyInternship]) -> some View {
        let totalPosted = internships.count
        let approvedActive = internships.filter {
            ($0.status ?? "").lowercased() == "active" &&
            ($0.approval_status ?? "").lowercased() == "approved"
        }.count
        let pending = internships.filter {
            ($0.approval_status ?? "").lowercased() == "pending"
        }.count
        let rejected = internships.filter {
            ($0.approval_status ?? "").lowercased() == "rejected"
        }.count

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Spacer()
                Text("Internship Overview")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color.blue)
                Spacer()
            }

            statRow(title: "Total Posted", value: totalPosted, color: .black)
            statRow(title: "Approved & Active", value: approvedActive, color: .green)
            statRow(title: "Pending", value: pending, color: .orange)
            statRow(title: "Rejected", value: rejected, color: .red)
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }

    private func statRow(title: String, value: Int, color: Color) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.gray)
            Spacer()
            Text("\(value)")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(color)
        }
    }

    private func internshipCard(_ item: CompanyInternship) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            // Title + type + location
            Text(item.jobintern_title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.black)

            Text("\(item.job_type ?? "internship") • \(item.job_location ?? "")")
                .font(.system(size: 12))
                .foregroundColor(.gray)

            HStack {
                Text("Status: \(item.status ?? "-")")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.green)

                Spacer()

                Text("Approval: \(item.approval_status ?? "-")")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.blue)
            }

            if let weeks = item.estimated_duration_weeks {
                Text("Duration: \(weeks) wks")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }

            if let approvedBy = item.ApprovedBy {
                Text("Approved by: \(approvedBy)")
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
            }

            Divider()
                .padding(.vertical, 4)

            // Tech requirements
            if !item.Skills.isEmpty {
                Text("Tech Requirements :")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.black)

                VStack(alignment: .leading, spacing: 4) {
                    ForEach(item.Skills) { skill in
                        HStack {
                            Text(skill.skill_name)
                                .font(.system(size: 12))
                            Spacer()
                            if let count = skill.required_count {
                                Text("\(count)")
                                    .font(.system(size: 12, weight: .semibold))
                            }
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.06))
                        .cornerRadius(6)
                    }
                }
            }

            // Course requirements
            if !item.CourseRequirements.isEmpty {
                Text("Course Requirements :")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.black)
                    .padding(.top, 6)

                VStack(alignment: .leading, spacing: 4) {
                    ForEach(item.CourseRequirements) { course in
                        HStack {
                            Text(course.Course_Desc ?? "")
                                .font(.system(size: 12))
                            Spacer()
                            Text(course.Required_Grade ?? "")
                                .font(.system(size: 12, weight: .bold))
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.06))
                        .cornerRadius(6)
                    }
                }
            }

            // Buttons
            HStack(spacing: 8) {
                Button("Applicants") {
                    selectedInternshipId = item.jobintern_id
                    selectedInternshipTitle = item.jobintern_title
                    showingApplicants = true
                }
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.green)
                .cornerRadius(8)
       
                Button {
                    internshipToEdit = item
                    showingEditInternship = true
                } label: {
                    Text("Edit")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                .background(Color.blue)
                .cornerRadius(8)

                Button("View Scheduled") {
                    selectedScheduledInternshipId = item.jobintern_id
                    selectedScheduledInternshipTitle = item.jobintern_title
                    showingScheduledInterviews = true
                }
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.gray)
                .cornerRadius(8)
            }
            .padding(.top, 8)
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
}

// MARK: - Company Internships View (Internships Tab)

struct CompanyInternshipsView: View {
    @ObservedObject var viewModel: CompanyDashboardViewModel
    
    @State private var showingPostingView = false
    @State private var showingApplicants = false
    @State private var selectedInternshipId: Int?
    @State private var selectedInternshipTitle: String?
    
    // For "View Scheduled" navigation
    @State private var showingScheduledInterviews = false
    @State private var selectedScheduledInternshipId: Int?
    @State private var selectedScheduledInternshipTitle: String?
    
    // For editing internship
    @State private var showingEditInternship = false
    @State private var internshipToEdit: CompanyInternship?
    
    var body: some View {
        NavigationView {
            VStack {
                if viewModel.isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else if let errorMessage = viewModel.errorMessage {
                    Spacer()
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding()
                    Spacer()
                } else if let dashboard = viewModel.dashboard {
                    if dashboard.Internship.isEmpty {
                        emptyStateView
                    } else {
                        internshipsListView(internships: dashboard.Internship)
                    }
                } else {
                    emptyStateView
                }
            }
            .navigationTitle("Internships")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingPostingView = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.blue)
                    }
                }
            }
            .sheet(isPresented: $showingPostingView) {
                CompanyInternshipPostingView(companyId: viewModel.companyId)
                    .onDisappear {
                        Task {
                            await viewModel.fetchDashboard()
                        }
                    }
            }
            .sheet(isPresented: $showingEditInternship) {
                if let internship = internshipToEdit {
                    CompanyInternshipPostingView(
                        companyId: viewModel.companyId,
                        internshipToEdit: internship
                    )
                    .onDisappear {
                        Task {
                            await viewModel.fetchDashboard()
                        }
                    }
                }
            }
            .sheet(isPresented: $showingApplicants) {
                if let internshipId = selectedInternshipId,
                   let internshipTitle = selectedInternshipTitle {
                    CompanyApplicants(
                        companyId: viewModel.companyId,
                        userId: viewModel.userId,
                        internshipId: internshipId,
                        internshipTitle: internshipTitle
                    )
                }
            }
            .navigationDestination(isPresented: $showingScheduledInterviews) {
                if let internshipId = selectedScheduledInternshipId,
                   let internshipTitle = selectedScheduledInternshipTitle {
                    CompanyScheduledInterviews(
                        companyId: viewModel.companyId,
                        userId: viewModel.userId,
                        internshipId: internshipId,
                        internshipTitle: internshipTitle
                    )
                }
            }
            .task {
                if viewModel.dashboard == nil {
                    await viewModel.fetchDashboard()
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "graduationcap")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("No Internships Posted Yet")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.gray)
            
            Text("Start by posting your first internship opportunity")
                .font(.system(size: 14))
                .foregroundColor(.gray.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: {
                showingPostingView = true
            }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.white)
                    Text("Post New Internship")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color.blue)
                .cornerRadius(10)
            }
            .padding(.top, 10)
            
            Spacer()
        }
    }
    
    private func internshipsListView(internships: [CompanyInternship]) -> some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(internships) { internship in
                    internshipCard(internship)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 16)
        }
    }
    
    private func internshipCard(_ item: CompanyInternship) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            // Title + type + location
            Text(item.jobintern_title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.black)

            Text("\(item.job_type ?? "internship") • \(item.job_location ?? "")")
                .font(.system(size: 12))
                .foregroundColor(.gray)

            HStack {
                Text("Status: \(item.status ?? "-")")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.green)

                Spacer()

                Text("Approval: \(item.approval_status ?? "-")")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.blue)
            }

            if let weeks = item.estimated_duration_weeks {
                Text("Duration: \(weeks) wks")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }

            if let approvedBy = item.ApprovedBy {
                Text("Approved by: \(approvedBy)")
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
            }

            Divider()
                .padding(.vertical, 4)

            // Tech requirements
            if !item.Skills.isEmpty {
                Text("Tech Requirements :")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.black)

                VStack(alignment: .leading, spacing: 4) {
                    ForEach(item.Skills) { skill in
                        HStack {
                            Text(skill.skill_name)
                                .font(.system(size: 12))
                            Spacer()
                            if let count = skill.required_count {
                                Text("\(count)")
                                    .font(.system(size: 12, weight: .semibold))
                            }
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.06))
                        .cornerRadius(6)
                    }
                }
            }

            // Course requirements
            if !item.CourseRequirements.isEmpty {
                Text("Course Requirements :")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.black)
                    .padding(.top, 6)

                VStack(alignment: .leading, spacing: 4) {
                    ForEach(item.CourseRequirements) { course in
                        HStack {
                            Text(course.Course_Desc ?? "")
                                .font(.system(size: 12))
                            Spacer()
                            Text(course.Required_Grade ?? "")
                                .font(.system(size: 12, weight: .bold))
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.06))
                        .cornerRadius(6)
                    }
                }
            }

            // Buttons
            HStack(spacing: 8) {
                Button("Applicants") {
                    selectedInternshipId = item.jobintern_id
                    selectedInternshipTitle = item.jobintern_title
                    showingApplicants = true
                }
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.green)
                .cornerRadius(8)
    
                Button {
                    internshipToEdit = item
                    showingEditInternship = true
                } label: {
                    Text("Edit")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                .background(Color.blue)
                .cornerRadius(8)

                Button("View Scheduled") {
                    selectedScheduledInternshipId = item.jobintern_id
                    selectedScheduledInternshipTitle = item.jobintern_title
                    showingScheduledInterviews = true
                }
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.gray)
                .cornerRadius(8)
            }
            .padding(.top, 8)
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
}

// MARK: - Button Styles

struct CompanyPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.green.opacity(configuration.isPressed ? 0.8 : 1.0))
            .cornerRadius(8)
    }
}

struct CompanySecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.blue.opacity(configuration.isPressed ? 0.8 : 1.0))
            .cornerRadius(8)
    }
}

struct CompanySecondaryDisabledButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.gray.opacity(configuration.isPressed ? 0.7 : 0.9))
            .cornerRadius(8)
    }
}

// MARK: - Menu Row Component (Reused from ADHome)
struct MenuRoww: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(color)
                    .frame(width: 24)
                
                Text(title)
                    .font(.body)
                    .foregroundColor(.primary)
                    .fontWeight(.medium)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .background(Color.white)
    }
}

// MARK: - Preview
struct CompanyHome_Previews: PreviewProvider {
    static var previews: some View {
        CompanyHome(userId: 1, companyId: 1, email: "company@example.com")
    }
}
