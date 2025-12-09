import SwiftUI
import PhotosUI

// MARK: - Network Models for Signup
struct CompanySignupRequest: Codable {
    let Email: String
    let Password: String
    let Name: String
    let FocalPerson: String
    let Address: String
}

struct CompanySignupResponse: Codable {
    let message: String
}

// MARK: - SignUp View
struct SignUp: View {
    @Environment(\.dismiss) private var dismiss
    @State private var companyName = ""
    @State private var focalPerson = ""
    @State private var email = ""
    @State private var address = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    
    // Logo upload state
    @State private var selectedLogo: UIImage?
    @State private var showImagePicker = false
    
    // UI state
    @State private var isLoading = false
    @State private var showSuccessAlert = false
    @State private var showErrorAlert = false
    @State private var alertMessage = ""
    
    // Validation state
    @State private var passwordsMatch = true
    
    // Callback for successful signup
    var onSuccess: ((String) -> Void)?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Title
                    VStack(spacing: 8) {
                        Text("Company Sign Up")
                            .font(.system(size: 32, weight: .bold))
                        Text("Connect and grow")
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 20)
                    
                    // Logo upload
                    VStack(spacing: 12) {
                        if let logo = selectedLogo {
                            Image(uiImage: logo)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 100)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                                .onTapGesture {
                                    showImagePicker = true
                                }
                        } else {
                            VStack {
                                Image(systemName: "building.2")
                                    .font(.system(size: 32))
                                    .foregroundColor(.mint)
                                Text("Upload Logo")
                                    .font(.caption)
                            }
                            .frame(width: 100, height: 100)
                            .background(Color.gray.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                            .onTapGesture {
                                showImagePicker = true
                            }
                        }
                        
                        Text("Tap to upload company logo")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(.bottom, 8)
                    
                    // Form fields
                    VStack(spacing: 16) {
                        // Company Name
                        HStack {
                            Image(systemName: "building.2")
                                .foregroundColor(.gray)
                            TextField("Company Name", text: $companyName)
                                .autocapitalization(.words)
                        }
                        .padding()
                        .frame(height: 54)
                        .background(Color(white: 0.96))
                        .cornerRadius(8)
                        
                        // Focal Person
                        HStack {
                            Image(systemName: "person")
                                .foregroundColor(.gray)
                            TextField("Focal Person", text: $focalPerson)
                                .autocapitalization(.words)
                        }
                        .padding()
                        .frame(height: 54)
                        .background(Color(white: 0.96))
                        .cornerRadius(8)
                        
                        // Email
                        HStack {
                            Image(systemName: "envelope")
                                .foregroundColor(.gray)
                            TextField("Email", text: $email)
                                .autocapitalization(.none)
                                .keyboardType(.emailAddress)
                        }
                        .padding()
                        .frame(height: 54)
                        .background(Color(white: 0.96))
                        .cornerRadius(8)
                        
                        // Address
                        HStack {
                            Image(systemName: "location")
                                .foregroundColor(.gray)
                            TextField("Address", text: $address)
                                .autocapitalization(.words)
                        }
                        .padding()
                        .frame(height: 54)
                        .background(Color(white: 0.96))
                        .cornerRadius(8)
                        
                        // Password
                        HStack {
                            Image(systemName: "lock")
                                .foregroundColor(.gray)
                            SecureField("Password", text: $password)
                                .onChange(of: password) { _ in
                                    checkPasswordsMatch()
                                }
                        }
                        .padding()
                        .frame(height: 54)
                        .background(Color(white: 0.96))
                        .cornerRadius(8)
                        
                        // Confirm Password
                        HStack {
                            Image(systemName: "lock.rotation")
                                .foregroundColor(passwordsMatch ? .gray : .red)
                            SecureField("Confirm Password", text: $confirmPassword)
                                .onChange(of: confirmPassword) { _ in
                                    checkPasswordsMatch()
                                }
                        }
                        .padding()
                        .frame(height: 54)
                        .background(Color(white: 0.96))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(passwordsMatch ? Color.clear : Color.red, lineWidth: 1)
                        )
                        .cornerRadius(8)
                        
                        if !passwordsMatch {
                            Text("Passwords do not match")
                                .font(.caption)
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 4)
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Sign Up Button
                    Button {
                        Task { await signUp() }
                    } label: {
                        if isLoading {
                            ProgressView()
                                .tint(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                        } else {
                            Text("Sign Up")
                                .foregroundColor(.white)
                                .font(.system(size: 18, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                    }
                    .background(Color.mint)
                    .cornerRadius(8)
                    .padding(.horizontal, 24)
                    .disabled(!isFormValid || isLoading)
                    .opacity(isFormValid ? 1 : 0.5)
                    
                    // Sign In link
                    HStack(spacing: 4) {
                        Text("Already have an account?")
                            .foregroundColor(.gray)
                        Button("Sign in") {
                            dismiss()
                        }
                        .foregroundColor(.mint)
                    }
                    .padding(.top, 8)
                    
                    Spacer()
                }
                .padding(.bottom, 40)
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarTitle("Sign Up")
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(selectedImage: $selectedLogo)
            }
            .alert("Success", isPresented: $showSuccessAlert) {
                Button("OK") {
                    // Call the success callback with the email
                    onSuccess?(email)
                    dismiss()
                }
            } message: {
                Text(alertMessage)
            }
            .alert("Error", isPresented: $showErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    // MARK: - Validation
    private var isFormValid: Bool {
        return !companyName.isEmpty &&
               !focalPerson.isEmpty &&
               !email.isEmpty &&
               !address.isEmpty &&
               !password.isEmpty &&
               !confirmPassword.isEmpty &&
               password == confirmPassword
    }
    
    private func checkPasswordsMatch() {
        passwordsMatch = password == confirmPassword
    }
    
    // MARK: - API Call
    @MainActor
    private func signUp() async {
        // Validate passwords match
        guard password == confirmPassword else {
            alertMessage = "Passwords do not match"
            showErrorAlert = true
            return
        }
        
        // Validate email format
        guard email.contains("@") && email.contains(".") else {
            alertMessage = "Please enter a valid email address"
            showErrorAlert = true
            return
        }
        
        // Validate password length (optional)
        guard password.count >= 6 else {
            alertMessage = "Password must be at least 6 characters"
            showErrorAlert = true
            return
        }
        
        guard let url = URL(string: "http://10.211.55.6/ILOMSAppWebApi/api/auth/companysignup") else {
            alertMessage = "Invalid URL"
            showErrorAlert = true
            return
        }
        
        isLoading = true
        
        // Create boundary for multipart form data
        let boundary = "Boundary-\(UUID().uuidString)"
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        // Create multipart form data
        var body = Data()
        
        // Add text fields
        let fields: [String: String] = [
            "Email": email,
            "Password": password,
            "Name": companyName,
            "FocalPerson": focalPerson,
            "Address": address
        ]
        
        for (key, value) in fields {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }
        
        // Add image if selected
        if let image = selectedLogo,
           let imageData = image.jpegData(compressionQuality: 0.8) {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"file\"; filename=\"logo.jpg\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            body.append(imageData)
            body.append("\r\n".data(using: .utf8)!)
        }
        
        // Close boundary
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        do {
            let (responseData, response) = try await URLSession.shared.upload(for: request, from: body)
            
            if let httpResponse = response as? HTTPURLResponse {
                if (200...299).contains(httpResponse.statusCode) {
                    // Success
                    if let decoded = try? JSONDecoder().decode(CompanySignupResponse.self, from: responseData) {
                        alertMessage = decoded.message
                    } else {
                        alertMessage = "Company registered successfully!"
                    }
                    showSuccessAlert = true
                } else {
                    // Error
                    if let apiError = try? JSONDecoder().decode(ApiErrorMessage.self, from: responseData),
                       let errorMsg = apiError.Message {
                        alertMessage = errorMsg
                    } else {
                        alertMessage = "Server error: \(httpResponse.statusCode)"
                    }
                    showErrorAlert = true
                }
            }
        } catch {
            alertMessage = "Failed: \(error.localizedDescription)"
            showErrorAlert = true
        }
        
        isLoading = false
    }
}

// MARK: - Image Picker
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let editedImage = info[.editedImage] as? UIImage {
                parent.selectedImage = editedImage
            } else if let originalImage = info[.originalImage] as? UIImage {
                parent.selectedImage = originalImage
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

// MARK: - Preview
struct SignUp_Previews: PreviewProvider {
    static var previews: some View {
        SignUp()
    }
}
