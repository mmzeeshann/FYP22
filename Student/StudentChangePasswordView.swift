import SwiftUI

// MARK: - API Models

struct StudentChangePasswordDTO: Codable {
    let RegNo: String
    let OldPassword: String
    let NewPassword: String
    let ConfirmPassword: String
}

struct ChangePasswordResponse: Codable {
    let message: String?
    let success: Bool?
}

// MARK: - Change Password View

struct StudentChangePasswordView: View {
    let regNo: String
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var oldPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var isSubmitting = false
    @State private var errorMessage: String?
    @State private var successMessage: String?
    @State private var showAlert = false
    @State private var showSuccessAlert = false
    
    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Change Password")) {
                    SecureField("Old Password", text: $oldPassword)
                        .textContentType(.password)
                    
                    SecureField("New Password", text: $newPassword)
                        .textContentType(.newPassword)
                    
                    SecureField("Confirm New Password", text: $confirmPassword)
                        .textContentType(.newPassword)
                }
                
                if let errorMessage = errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.system(size: 14))
                    }
                }
                
                Section {
                    Button {
                        Task {
                            await changePassword()
                        }
                    } label: {
                        HStack {
                            Spacer()
                            if isSubmitting {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Change Password")
                                    .fontWeight(.semibold)
                            }
                            Spacer()
                        }
                    }
                    .foregroundColor(.white)
                    .listRowBackground(isFormValid ? Color.blue : Color.gray)
                    .disabled(!isFormValid || isSubmitting)
                }
            }
            .navigationTitle("Change Password")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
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
                Text(successMessage ?? "Password changed successfully")
            }
        }
    }
    
    private var isFormValid: Bool {
        !oldPassword.isEmpty &&
        !newPassword.isEmpty &&
        !confirmPassword.isEmpty &&
        newPassword == confirmPassword &&
        newPassword.count >= 6 // Minimum password length
    }
    
    // MARK: - API Call
    
    @MainActor
    private func changePassword() async {
        isSubmitting = true
        errorMessage = nil
        
        defer { isSubmitting = false }
        
        // Validate passwords match
        if newPassword != confirmPassword {
            errorMessage = "New password and confirm password do not match."
            showAlert = true
            return
        }
        
        // Validate minimum length
        if newPassword.count < 6 {
            errorMessage = "Password must be at least 6 characters long."
            showAlert = true
            return
        }
        
        guard let url = URL(string: "\(apiBase)/api/student/changepassword") else {
            errorMessage = "Invalid URL"
            showAlert = true
            return
        }
        
        let body = StudentChangePasswordDTO(
            RegNo: regNo,
            OldPassword: oldPassword,
            NewPassword: newPassword,
            ConfirmPassword: confirmPassword
        )
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(body)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                if (200...299).contains(httpResponse.statusCode) {
                    // Success
                    if let responseString = String(data: data, encoding: .utf8) {
                        successMessage = responseString
                    } else {
                        successMessage = "Password changed successfully"
                    }
                    showSuccessAlert = true
                    
                    // Clear form on success
                    oldPassword = ""
                    newPassword = ""
                    confirmPassword = ""
                } else {
                    // Error response
                    if let responseString = String(data: data, encoding: .utf8) {
                        errorMessage = responseString
                    } else {
                        errorMessage = "Failed to change password. Server error: \(httpResponse.statusCode)"
                    }
                    showAlert = true
                }
            }
        } catch {
            errorMessage = "Failed to change password: \(error.localizedDescription)"
            showAlert = true
        }
    }
}


