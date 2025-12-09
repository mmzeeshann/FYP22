import SwiftUI

// MARK: - API Models

struct InternshipFeedbackDTO: Codable {
    let AppId: Int
    let StudentRegNo: String
    let Question1Answer: String
    let Question1Comment: String?
    let Question2Answer: String
    let Question2Comment: String?
    let Question3Answer: String
    let Question3Comment: String?
    let OverallFeedback: String?
}

// MARK: - Student Feedback View

struct StudentFeedbackView: View {
    let company: StudentCompany
    let regNo: String
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var question1Answer: String? = nil
    @State private var question1Comment: String = ""
    @State private var question2Answer: String? = nil
    @State private var question2Comment: String = ""
    @State private var question3Answer: String? = nil
    @State private var question3Comment: String = ""
    @State private var overallFeedback: String = ""
    
    @State private var isLoading = false
    @State private var isSubmitting = false
    @State private var errorMessage: String?
    @State private var successMessage: String?
    @State private var showAlert = false
    @State private var showSuccessAlert = false
    @State private var appId: Int? = nil
    @State private var isLoadingAppId = true
    
    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
    
    var body: some View {
        NavigationView {
            ZStack {
                if isLoadingAppId {
                    ProgressView("Loading...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if appId != nil {
                    feedbackForm
                } else {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 50))
                            .foregroundColor(.orange)
                        Text("No Application Found")
                            .font(.system(size: 18, weight: .semibold))
                        Text("You need to have applied for an internship at this company to submit feedback.")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                        
                        Button("Close") {
                            dismiss()
                        }
                        .padding(.horizontal, 30)
                        .padding(.vertical, 10)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                    .padding()
                }
            }
            .navigationTitle("Submit Feedback")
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
            .alert("Error", isPresented: $showAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "An error occurred")
            }
            .alert("Success", isPresented: $showSuccessAlert) {
                Button("OK", role: .cancel) {
                    dismiss()
                }
            } message: {
                Text(successMessage ?? "Feedback submitted successfully")
            }
            .task {
                await fetchApplicationId()
            }
        }
    }
    
    private var feedbackForm: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Question 1
                feedbackQuestionCard(
                    question: "Did the company provide clear instructions for your tasks?",
                    answer: $question1Answer,
                    comment: $question1Comment
                )
                
                // Question 2
                feedbackQuestionCard(
                    question: "Are you satisfied with the work environment and guidance?",
                    answer: $question2Answer,
                    comment: $question2Comment
                )
                
                // Question 3
                feedbackQuestionCard(
                    question: "Would you recommend this company to other students?",
                    answer: $question3Answer,
                    comment: $question3Comment
                )
                
                // Overall Feedback
                VStack(alignment: .leading, spacing: 12) {
                    Text("Additional Comments (optional)")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    TextEditor(text: $overallFeedback)
                        .frame(height: 120)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )
                        .overlay(
                            Group {
                                if overallFeedback.isEmpty {
                                    VStack {
                                        HStack {
                                            Text("Write your overall feedback....")
                                                .foregroundColor(.gray.opacity(0.5))
                                                .padding(.leading, 8)
                                                .padding(.top, 8)
                                            Spacer()
                                        }
                                        Spacer()
                                    }
                                }
                            }
                        )
                }
                .padding()
                .background(Color(white: 0.97))
                .cornerRadius(12)
                
                // Submit Button
                Button {
                    Task {
                        await submitFeedback()
                    }
                } label: {
                    HStack {
                        Spacer()
                        if isSubmitting {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Text("Submit Feedback")
                                .fontWeight(.semibold)
                        }
                        Spacer()
                    }
                    .foregroundColor(.white)
                    .padding(.vertical, 16)
                    .background(isFormValid ? Color.green : Color.gray)
                    .cornerRadius(12)
                }
                .disabled(!isFormValid || isSubmitting)
                .padding(.top, 10)
            }
            .padding()
        }
    }
    
    private func feedbackQuestionCard(question: String, answer: Binding<String?>, comment: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(question)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.primary)
            
            // Yes/No Buttons
            HStack(spacing: 12) {
                Button {
                    answer.wrappedValue = "Yes"
                } label: {
                    Text("Yes")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(answer.wrappedValue == "Yes" ? Color.blue : Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(answer.wrappedValue == "Yes" ? Color.blue : Color.gray.opacity(0.3), lineWidth: 1)
                        )
                        .cornerRadius(8)
                }
                
                Button {
                    answer.wrappedValue = "No"
                } label: {
                    Text("No")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(answer.wrappedValue == "No" ? .white : .blue)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(answer.wrappedValue == "No" ? Color.blue : Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(answer.wrappedValue == "No" ? Color.blue : Color.gray.opacity(0.3), lineWidth: 1)
                        )
                        .cornerRadius(8)
                }
            }
            
            // Optional Comment
            TextField("Additional comment (optional)", text: comment)
                .textFieldStyle(RoundedBorderTextFieldStyle())
        }
        .padding()
        .background(Color(white: 0.97))
        .cornerRadius(12)
    }
    
    private var isFormValid: Bool {
        question1Answer != nil &&
        question2Answer != nil &&
        question3Answer != nil &&
        appId != nil
    }
    
    // MARK: - API Calls
    
    @MainActor
    private func fetchApplicationId() async {
        isLoadingAppId = true
        defer { isLoadingAppId = false }
        
        // First, get company internships to find which one the student applied to
        guard let url = URL(string: "\(apiBase)/api/company/home/\(company.id)") else {
            errorMessage = "Invalid URL"
            showAlert = true
            return
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            if let http = response as? HTTPURLResponse,
               !(200...299).contains(http.statusCode) {
                errorMessage = "Server error: \(http.statusCode)"
                showAlert = true
                return
            }
            
            // Decode to get internships
            struct CompanyHomeResponse: Codable {
                let Status: String
                let Message: String
                let Company: CompanyInfo
                let Internship: [InternshipInfo]
            }
            
            struct CompanyInfo: Codable {
                let c_id: Int
                let c_name: String
            }
            
            struct InternshipInfo: Codable {
                let jobintern_id: Int
                let jobintern_title: String
            }
            
            let decoded = try JSONDecoder().decode(CompanyHomeResponse.self, from: data)
            
            if decoded.Status.lowercased() == "success" {
                // Try to find application ID for each internship
                for internship in decoded.Internship {
                    if let appId = await fetchAppIdForInternship(jobinternId: internship.jobintern_id) {
                        self.appId = appId
                        return
                    }
                }
                // No application found
                self.appId = nil
            } else {
                errorMessage = decoded.Message
                showAlert = true
            }
        } catch {
            errorMessage = "Failed to load application: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    @MainActor
    private func fetchAppIdForInternship(jobinternId: Int) async -> Int? {
        guard let url = URL(string: "\(apiBase)/api/company/internship/applicants/\(jobinternId)") else {
            return nil
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            if let http = response as? HTTPURLResponse,
               !(200...299).contains(http.statusCode) {
                return nil
            }
            
            // Try to decode as array
            if let jsonArray = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] {
                for applicant in jsonArray {
                    if let regNoFromApi = applicant["Reg_No"] as? String,
                       regNoFromApi == regNo {
                        if let appId = applicant["app_id"] as? Int {
                            return appId
                        } else if let appId = applicant["AppId"] as? Int {
                            return appId
                        } else if let appId = applicant["application_id"] as? Int {
                            return appId
                        }
                    }
                }
            }
        } catch {
            print("Error fetching app ID: \(error)")
        }
        
        return nil
    }
    
    @MainActor
    private func submitFeedback() async {
        guard let appId = appId else {
            errorMessage = "Application ID not found"
            showAlert = true
            return
        }
        
        isSubmitting = true
        errorMessage = nil
        
        defer { isSubmitting = false }
        
        guard let url = URL(string: "\(apiBase)/api/student/submit-feedback") else {
            errorMessage = "Invalid URL"
            showAlert = true
            return
        }
        
        let feedbackDTO = InternshipFeedbackDTO(
            AppId: appId,
            StudentRegNo: regNo,
            Question1Answer: question1Answer ?? "",
            Question1Comment: question1Comment.isEmpty ? nil : question1Comment,
            Question2Answer: question2Answer ?? "",
            Question2Comment: question2Comment.isEmpty ? nil : question2Comment,
            Question3Answer: question3Answer ?? "",
            Question3Comment: question3Comment.isEmpty ? nil : question3Comment,
            OverallFeedback: overallFeedback.isEmpty ? nil : overallFeedback
        )
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(feedbackDTO)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                if (200...299).contains(httpResponse.statusCode) {
                    // Success
                    if let responseString = String(data: data, encoding: .utf8) {
                        successMessage = responseString
                    } else {
                        successMessage = "Feedback submitted successfully"
                    }
                    showSuccessAlert = true
                } else {
                    // Error
                    if let responseString = String(data: data, encoding: .utf8) {
                        errorMessage = responseString
                    } else {
                        errorMessage = "Failed to submit feedback. Server error: \(httpResponse.statusCode)"
                    }
                    showAlert = true
                }
            }
        } catch {
            errorMessage = "Failed to submit feedback: \(error.localizedDescription)"
            showAlert = true
        }
    }
}
