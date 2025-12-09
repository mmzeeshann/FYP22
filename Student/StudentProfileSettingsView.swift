import SwiftUI

// MARK: - Update DTO Models

struct StudentPortfolioUpdateDTO: Codable {
    let RegNo: String
    let Skills: [SkillUpdateDTO]
    let Projects: [ProjectUpdateDTO]
    let Technologies: [TechnologyUpdateDTO]
}

struct SkillUpdateDTO: Codable {
    let Id: Int?
    let SkillName: String
    let SkillLevel: String
}

struct ProjectUpdateDTO: Codable {
    let Id: Int?
    let Title: String
    let Description: String
}

struct TechnologyUpdateDTO: Codable {
    let Id: Int?
    let TechName: String
    let ExperienceLevel: String
}

// MARK: - Profile Settings View

struct StudentProfileSettingsView: View {
    let regNo: String
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var portfolio: StudentPortfolioResponse?
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var showAlert = false
    @State private var showSuccessAlert = false
    @State private var successMessage: String?
    
    // Editable data
    @State private var editableSkills: [EditableSkill] = []
    @State private var editableProjects: [EditableProject] = []
    @State private var editableTechnologies: [EditableTechnology] = []
    @State private var isUpdating = false
    
    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
    
    // MARK: - Editable Models
    
    struct EditableSkill: Identifiable {
        let id: UUID = UUID()
        var originalId: Int?
        var skillName: String
        var skillLevel: String
    }
    
    struct EditableProject: Identifiable {
        let id: UUID = UUID()
        var originalId: Int?
        var title: String
        var description: String
    }
    
    struct EditableTechnology: Identifiable {
        let id: UUID = UUID()
        var originalId: Int?
        var techName: String
        var experienceLevel: String
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                if isLoading {
                    ProgressView("Loading profile...")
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
                                await fetchPortfolio()
                            }
                        }
                        .padding(.horizontal, 30)
                        .padding(.vertical, 10)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                    .padding()
                } else if let portfolio = portfolio {
                    ScrollView {
                        VStack(spacing: 20) {
                            // Profile Header
                            profileHeader(portfolio)
                            
                            // Personal Information
                            personalInfoSection(portfolio)
                            
                            // Academic Information
                            academicInfoSection(portfolio)
                            
                            // Projects Section (Editable)
                            editableProjectsSection
                            
                            // Skills Section (Editable)
                            editableSkillsSection
                            
                            // Technologies Section (Editable)
                            editableTechnologiesSection
                            
                            // Update Profile Button
                            updateProfileButton
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Profile Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .task {
                await fetchPortfolio()
            }
            .alert("Error", isPresented: $showAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "An error occurred")
            }
            .alert("Success", isPresented: $showSuccessAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(successMessage ?? "Profile updated successfully")
            }
        }
        .onAppear {
            if let portfolio = portfolio {
                loadEditableData(from: portfolio)
            }
        }
    }
    
    // MARK: - Profile Header
    
    private func profileHeader(_ portfolio: StudentPortfolioResponse) -> some View {
        VStack(spacing: 16) {
            // Profile Picture
            if let profilePic = portfolio.s_profilepic, !profilePic.isEmpty,
               let url = URL(string: apiBase + profilePic) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(width: 100, height: 100)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                    case .failure:
                        defaultProfilePicture(portfolio.FullName)
                    @unknown default:
                        defaultProfilePicture(portfolio.FullName)
                    }
                }
            } else {
                defaultProfilePicture(portfolio.FullName)
            }
            
            VStack(spacing: 4) {
                Text(portfolio.FullName ?? "N/A")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.primary)
                
                Text(portfolio.Reg_No ?? "")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.gray)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    private func defaultProfilePicture(_ name: String?) -> some View {
        Circle()
            .fill(Color.blue)
            .frame(width: 100, height: 100)
            .overlay(
                Text((name?.prefix(1) ?? "S").uppercased())
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(.white)
            )
    }
    
    // MARK: - Personal Information Section
    
    private func personalInfoSection(_ portfolio: StudentPortfolioResponse) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Personal Information")
                .font(.system(size: 18, weight: .semibold))
                .padding(.bottom, 4)
            
            ProfileInfoRow(label: "Email", value: portfolio.s_email ?? "N/A", icon: "envelope.fill")
            ProfileInfoRow(label: "Gender", value: portfolio.Sex ?? "N/A", icon: "person.fill")
            ProfileInfoRow(label: "Degree", value: portfolio.Degree_Received ?? "N/A", icon: "graduationcap.fill")
            ProfileInfoRow(label: "Section", value: portfolio.Section ?? "N/A", icon: "person.3.fill")
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    // MARK: - Academic Information Section
    
    private func academicInfoSection(_ portfolio: StudentPortfolioResponse) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Academic Information")
                .font(.system(size: 18, weight: .semibold))
                .padding(.bottom, 4)
            
            ProfileInfoRow(label: "CGPA", value: String(format: "%.2f", portfolio.CGPA ?? 0.0), icon: "star.fill")
            ProfileInfoRow(label: "Year", value: portfolio.Year ?? "N/A", icon: "calendar")
            ProfileInfoRow(label: "Session", value: portfolio.Sess ?? "N/A", icon: "clock.fill")
            ProfileInfoRow(label: "Semester", value: portfolio.Semester_no ?? "N/A", icon: "book.fill")
            
            if let semesterInfo = portfolio.SemesterInfo {
                Divider()
                    .padding(.vertical, 4)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Semester Details")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.gray)
                    
                    if let startSem = semesterInfo.StartSemester {
                        ProfileInfoRow(label: "Start Semester", value: startSem, icon: "play.circle.fill")
                    }
                    if let currentSem = semesterInfo.CurrentSemester {
                        ProfileInfoRow(label: "Current Semester", value: currentSem, icon: "arrow.right.circle.fill")
                    }
                    if let semNumber = semesterInfo.SemesterNumber {
                        ProfileInfoRow(label: "Semester Number", value: "\(semNumber)", icon: "number.circle.fill")
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    // MARK: - Projects Section
    
    private func projectsSection(_ projects: [StudentProject]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Projects")
                .font(.system(size: 18, weight: .semibold))
                .padding(.bottom, 4)
            
            ForEach(projects) { project in
                ProjectCard(project: project)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    // MARK: - Skills Section
    
    private func skillsSection(_ skills: [StudentSkill]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Skills")
                .font(.system(size: 18, weight: .semibold))
                .padding(.bottom, 4)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(skills) { skill in
                    SkillCard(skill: skill)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    // MARK: - Technologies Section
    
    private func technologiesSection(_ technologies: [StudentTechnology]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Technologies")
                .font(.system(size: 18, weight: .semibold))
                .padding(.bottom, 4)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(technologies) { tech in
                    TechnologyCard(technology: tech)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    // MARK: - Load Editable Data
    
    private func loadEditableData(from portfolio: StudentPortfolioResponse) {
        // Load Skills
        editableSkills = (portfolio.Skills ?? []).map { skill in
            EditableSkill(
                originalId: skill.id,
                skillName: skill.skill_name ?? "",
                skillLevel: skill.skill_level ?? ""
            )
        }
        
        // Load Projects
        editableProjects = (portfolio.Projects ?? []).map { project in
            EditableProject(
                originalId: project.id,
                title: project.p_title ?? "",
                description: project.p_description ?? ""
            )
        }
        
        // Load Technologies
        editableTechnologies = (portfolio.Technologies ?? []).map { tech in
            EditableTechnology(
                originalId: tech.id,
                techName: tech.tech_name ?? "",
                experienceLevel: tech.tech_level ?? ""
            )
        }
    }
    
    // MARK: - Editable Sections
    
    private var editableProjectsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Projects")
                    .font(.system(size: 18, weight: .semibold))
                Spacer()
                Button {
                    editableProjects.append(EditableProject(originalId: nil, title: "", description: ""))
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.blue)
                        .font(.system(size: 20))
                }
            }
            .padding(.bottom, 4)
            
            ForEach(editableProjects) { project in
                EditableProjectCard(project: project) { updatedProject in
                    if let index = editableProjects.firstIndex(where: { $0.id == project.id }) {
                        editableProjects[index] = updatedProject
                    }
                } onDelete: {
                    editableProjects.removeAll { $0.id == project.id }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    private var editableSkillsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Skills")
                    .font(.system(size: 18, weight: .semibold))
                Spacer()
                Button {
                    editableSkills.append(EditableSkill(originalId: nil, skillName: "", skillLevel: ""))
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.blue)
                        .font(.system(size: 20))
                }
            }
            .padding(.bottom, 4)
            
            ForEach(editableSkills) { skill in
                EditableSkillCard(skill: skill) { updatedSkill in
                    if let index = editableSkills.firstIndex(where: { $0.id == skill.id }) {
                        editableSkills[index] = updatedSkill
                    }
                } onDelete: {
                    editableSkills.removeAll { $0.id == skill.id }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    private var editableTechnologiesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Technologies")
                    .font(.system(size: 18, weight: .semibold))
                Spacer()
                Button {
                    editableTechnologies.append(EditableTechnology(originalId: nil, techName: "", experienceLevel: ""))
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.blue)
                        .font(.system(size: 20))
                }
            }
            .padding(.bottom, 4)
            
            ForEach(editableTechnologies) { tech in
                EditableTechnologyCard(technology: tech) { updatedTech in
                    if let index = editableTechnologies.firstIndex(where: { $0.id == tech.id }) {
                        editableTechnologies[index] = updatedTech
                    }
                } onDelete: {
                    editableTechnologies.removeAll { $0.id == tech.id }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    private var updateProfileButton: some View {
        Button {
            Task {
                await updatePortfolio()
            }
        } label: {
            HStack {
                Spacer()
                if isUpdating {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Update Profile")
                        .fontWeight(.semibold)
                }
                Spacer()
            }
            .foregroundColor(.white)
            .padding(.vertical, 16)
            .background(Color.blue)
            .cornerRadius(12)
        }
        .disabled(isUpdating)
        .padding(.top, 10)
    }
    
    // MARK: - API Call
    
    @MainActor
    private func fetchPortfolio() async {
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        guard let url = URL(string: "\(apiBase)/api/student/getPortfolio/\(regNo)") else {
            errorMessage = "Invalid URL"
            showAlert = true
            return
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            if let httpResponse = response as? HTTPURLResponse {
                switch httpResponse.statusCode {
                case 200:
                    do {
                        let decoder = JSONDecoder()
                        let decodedPortfolio = try decoder.decode(StudentPortfolioResponse.self, from: data)
                        portfolio = decodedPortfolio
                        loadEditableData(from: decodedPortfolio)
                    } catch {
                        errorMessage = "Failed to decode portfolio data: \(error.localizedDescription)"
                        showAlert = true
                    }
                case 404:
                    errorMessage = "Portfolio not found"
                    showAlert = true
                default:
                    if let responseString = String(data: data, encoding: .utf8) {
                        errorMessage = "Server error: \(httpResponse.statusCode) - \(responseString)"
                    } else {
                        errorMessage = "Server error: \(httpResponse.statusCode)"
                    }
                    showAlert = true
                }
            }
        } catch {
            errorMessage = "Failed to load portfolio: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    // MARK: - Update Portfolio API
    
    @MainActor
    private func updatePortfolio() async {
        isUpdating = true
        errorMessage = nil
        
        defer { isUpdating = false }
        
        // Validate data
        let validSkills = editableSkills.filter { !$0.skillName.isEmpty && !$0.skillLevel.isEmpty }
        let validProjects = editableProjects.filter { !$0.title.isEmpty }
        let validTechnologies = editableTechnologies.filter { !$0.techName.isEmpty && !$0.experienceLevel.isEmpty }
        
        guard let url = URL(string: "\(apiBase)/api/student/updatePortfolio") else {
            errorMessage = "Invalid URL"
            showAlert = true
            return
        }
        
        let updateDTO = StudentPortfolioUpdateDTO(
            RegNo: regNo,
            Skills: validSkills.map { SkillUpdateDTO(Id: $0.originalId, SkillName: $0.skillName, SkillLevel: $0.skillLevel) },
            Projects: validProjects.map { ProjectUpdateDTO(Id: $0.originalId, Title: $0.title, Description: $0.description) },
            Technologies: validTechnologies.map { TechnologyUpdateDTO(Id: $0.originalId, TechName: $0.techName, ExperienceLevel: $0.experienceLevel) }
        )
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(updateDTO)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                if (200...299).contains(httpResponse.statusCode) {
                    // Success
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let message = json["message"] as? String {
                        successMessage = message
                    } else {
                        successMessage = "Portfolio updated successfully!"
                    }
                    showSuccessAlert = true
                    
                    // Refresh portfolio data
                    await fetchPortfolio()
                } else {
                    // Error response
                    if let responseString = String(data: data, encoding: .utf8) {
                        errorMessage = responseString
                    } else {
                        errorMessage = "Failed to update portfolio. Server error: \(httpResponse.statusCode)"
                    }
                    showAlert = true
                }
            }
        } catch {
            errorMessage = "Failed to update portfolio: \(error.localizedDescription)"
            showAlert = true
        }
    }
}

// MARK: - Supporting Views

struct ProfileInfoRow: View {
    let label: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)
                Text(value)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.primary)
            }
            
            Spacer()
        }
    }
}

struct ProjectCard: View {
    let project: StudentProject
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "folder.fill")
                    .foregroundColor(.blue)
                Text(project.p_title ?? "Untitled Project")
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
            }
            
            if let description = project.p_description, !description.isEmpty {
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .lineLimit(3)
            }
        }
        .padding()
        .background(Color(white: 0.97))
        .cornerRadius(8)
    }
}

struct SkillCard: View {
    let skill: StudentSkill
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(skill.skill_name ?? "N/A")
                .font(.system(size: 14, weight: .semibold))
            
            if let level = skill.skill_level {
                Text(level)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(white: 0.97))
        .cornerRadius(8)
    }
}

struct TechnologyCard: View {
    let technology: StudentTechnology
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(technology.tech_name ?? "N/A")
                .font(.system(size: 14, weight: .semibold))
            
            if let level = technology.tech_level {
                Text(level)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(white: 0.97))
        .cornerRadius(8)
    }
}

// MARK: - Editable Card Views

struct EditableProjectCard: View {
    @State var project: StudentProfileSettingsView.EditableProject
    let onUpdate: (StudentProfileSettingsView.EditableProject) -> Void
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                TextField("Project Title", text: $project.title)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .onChange(of: project.title) { _ in
                        onUpdate(project)
                    }
                
                Button {
                    onDelete()
                } label: {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
            
            TextEditor(text: $project.description)
                .frame(height: 80)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
                .onChange(of: project.description) { _ in
                    onUpdate(project)
                }
        }
        .padding()
        .background(Color(white: 0.97))
        .cornerRadius(8)
    }
}

struct EditableSkillCard: View {
    @State var skill: StudentProfileSettingsView.EditableSkill
    let onUpdate: (StudentProfileSettingsView.EditableSkill) -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            TextField("Skill Name", text: $skill.skillName)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .onChange(of: skill.skillName) { _ in
                    onUpdate(skill)
                }
            
            TextField("Level", text: $skill.skillLevel)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .frame(width: 100)
                .onChange(of: skill.skillLevel) { _ in
                    onUpdate(skill)
                }
            
            Button {
                onDelete()
            } label: {
                Image(systemName: "trash")
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color(white: 0.97))
        .cornerRadius(8)
    }
}

struct EditableTechnologyCard: View {
    @State var technology: StudentProfileSettingsView.EditableTechnology
    let onUpdate: (StudentProfileSettingsView.EditableTechnology) -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            TextField("Technology Name", text: $technology.techName)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .onChange(of: technology.techName) { _ in
                    onUpdate(technology)
                }
            
            TextField("Level", text: $technology.experienceLevel)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .frame(width: 100)
                .onChange(of: technology.experienceLevel) { _ in
                    onUpdate(technology)
                }
            
            Button {
                onDelete()
            } label: {
                Image(systemName: "trash")
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color(white: 0.97))
        .cornerRadius(8)
    }
}

