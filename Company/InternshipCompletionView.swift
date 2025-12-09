import SwiftUI

// MARK: - Internship Completion View
// Note: MarkCompleteRequest is defined in AttendanceManagementView.swift

struct InternshipCompletionView: View {
    let appId: Int
    let studentName: String
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var completionStatus: CompletionStatus = .completed
    @State private var remarks: String = ""
    @State private var isSubmitting = false
    @State private var errorMessage: String?
    @State private var showingSuccessAlert = false
    
    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
    
    enum CompletionStatus {
        case completed
        case notCompleted
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Completion Status Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Completion Status")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        HStack(spacing: 12) {
                            // Completed Button
                            Button {
                                completionStatus = .completed
                            } label: {
                                Text("Completed")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(completionStatus == .completed ? .white : Color(red: 0.0, green: 0.7, blue: 0.7))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(completionStatus == .completed ? Color(red: 0.0, green: 0.7, blue: 0.7) : Color.white)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color(red: 0.0, green: 0.7, blue: 0.7), lineWidth: completionStatus == .completed ? 0 : 1)
                                    )
                                    .cornerRadius(12)
                            }
                            
                            // Not Completed Button
                            Button {
                                completionStatus = .notCompleted
                            } label: {
                                Text("Not Completed")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(completionStatus == .notCompleted ? .white : Color(red: 0.0, green: 0.7, blue: 0.7))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(completionStatus == .notCompleted ? Color(red: 0.0, green: 0.7, blue: 0.7) : Color.white)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color(red: 0.0, green: 0.7, blue: 0.7), lineWidth: completionStatus == .notCompleted ? 0 : 1)
                                    )
                                    .cornerRadius(12)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    
                    // Remarks Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Remarks")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        ZStack(alignment: .topLeading) {
                            if remarks.isEmpty {
                                Text("Write feedback or remarks...")
                                    .font(.system(size: 16))
                                    .foregroundColor(.gray.opacity(0.6))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 12)
                            }
                            
                            TextEditor(text: $remarks)
                                .font(.system(size: 16))
                                .frame(minHeight: 120)
                                .padding(4)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                        }
                    }
                    .padding(.horizontal)
                    
                    // Submit Button
                    Button {
                        Task {
                            await submitFeedback()
                        }
                    } label: {
                        HStack {
                            if isSubmitting {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Submit Feedback")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color(red: 0.0, green: 0.7, blue: 0.7)) // Teal color
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                    .disabled(isSubmitting)
                    
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .font(.system(size: 14))
                            .foregroundColor(.red)
                            .padding(.horizontal)
                    }
                }
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("Internship Completion")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.primary)
                    }
                }
            }
        }
        .alert("Success", isPresented: $showingSuccessAlert) {
            Button("OK") {
                dismiss()
            }
        } message: {
            Text("Feedback submitted successfully.")
        }
    }
    
    // MARK: - API Functions
    
    @MainActor
    private func submitFeedback() async {
        isSubmitting = true
        errorMessage = nil
        
        defer { isSubmitting = false }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        let dateString = dateFormatter.string(from: Date())
        
        guard let url = URL(string: "\(apiBase)/api/company/internship/complete") else {
            errorMessage = "API endpoint not available"
            return
        }
        
        // Note: MarkCompleteRequest requires CompletionDate as String (not optional)
        // For "Not Completed" status, we'll send empty string
        let body = MarkCompleteRequest(
            AppId: appId,
            CompletionDate: completionStatus == .completed ? dateString : "",
            FinalRemarks: remarks.isEmpty ? nil : remarks
        )
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(body)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                if (200...299).contains(httpResponse.statusCode) {
                    showingSuccessAlert = true
                } else {
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let message = json["Message"] as? String ?? json["message"] as? String {
                        errorMessage = message
                    } else {
                        errorMessage = "Failed to submit feedback"
                    }
                }
            }
        } catch {
            errorMessage = "Error: \(error.localizedDescription)"
        }
    }
}

