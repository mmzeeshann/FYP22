import SwiftUI
import PhotosUI

// MARK: - Update Response Model

struct CompanyUpdateResponse: Codable {
    let message: String
    let c_logo: String?
}

// MARK: - Company Profile Settings View

struct CompanyProfileSettingsView: View {
    let companyId: Int
    let initialCompanyName: String?
    let initialEmail: String?
    let initialAddress: String?
    let initialFocalPerson: String?
    let initialLogo: String?
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var companyName: String = ""
    @State private var email: String = ""
    @State private var address: String = ""
    @State private var focalPerson: String = ""
    
    // Logo state
    @State private var selectedLogo: UIImage?
    @State private var showImagePicker = false
    @State private var currentLogoUrl: String?
    
    // UI state
    @State private var isLoading = false
    @State private var isSubmitting = false
    @State private var showSuccessAlert = false
    @State private var showErrorAlert = false
    @State private var alertMessage = ""
    
    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Company Logo")) {
                    HStack {
                        Spacer()
                        if let logo = selectedLogo {
                            Image(uiImage: logo)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 120, height: 120)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                        } else if let logoUrl = currentLogoUrl, !logoUrl.isEmpty,
                                  let url = URL(string: apiBase + logoUrl) {
                            AsyncImage(url: url) { phase in
                                switch phase {
                                case .empty:
                                    ProgressView()
                                        .frame(width: 120, height: 120)
                                case .success(let image):
                                    image
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 120, height: 120)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                case .failure:
                                    defaultLogoView
                                @unknown default:
                                    defaultLogoView
                                }
                            }
                        } else {
                            defaultLogoView
                        }
                        Spacer()
                    }
                    .padding(.vertical, 8)
                    
                    Button {
                        showImagePicker = true
                    } label: {
                        HStack {
                            Spacer()
                            Text(selectedLogo != nil || currentLogoUrl != nil ? "Change Logo" : "Upload Logo")
                            Spacer()
                        }
                    }
                }
                
                Section(header: Text("Company Information")) {
                    TextField("Company Name", text: $companyName)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    TextField("Address", text: $address)
                    TextField("Focal Person", text: $focalPerson)
                }
                
                Section {
                    Button {
                        Task {
                            await updateCompany()
                        }
                    } label: {
                        HStack {
                            Spacer()
                            if isSubmitting {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Update Profile")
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
            .navigationTitle("Profile Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showImagePicker) {
                CompanyImagePicker(selectedImage: $selectedLogo)
            }
            .alert("Success", isPresented: $showSuccessAlert) {
                Button("OK", role: .cancel) {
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
            .onAppear {
                loadInitialData()
            }
        }
    }
    
    private var defaultLogoView: some View {
        VStack {
            Image(systemName: "building.2")
                .font(.system(size: 40))
                .foregroundColor(.gray)
            Text("No Logo")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(width: 120, height: 120)
        .background(Color.gray.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var isFormValid: Bool {
        !companyName.isEmpty &&
        !email.isEmpty &&
        email.contains("@") &&
        !address.isEmpty &&
        !focalPerson.isEmpty
    }
    
    private func loadInitialData() {
        companyName = initialCompanyName ?? ""
        email = initialEmail ?? ""
        address = initialAddress ?? ""
        focalPerson = initialFocalPerson ?? ""
        currentLogoUrl = initialLogo
        
        // Debug logging to verify data is loaded
        print("🔵 Profile Settings - Loaded initial data:")
        print("   Company Name: \(companyName)")
        print("   Email: \(email)")
        print("   Address: \(address)")
        print("   Focal Person: \(focalPerson)")
        print("   Logo URL: \(currentLogoUrl ?? "nil")")
    }
    
    // MARK: - API Call
    
    @MainActor
    private func updateCompany() async {
        isSubmitting = true
        alertMessage = ""
        
        defer { isSubmitting = false }
        
        let urlString = "\(apiBase)/api/company/update/\(companyId)"
        print("🔵 Updating company profile at: \(urlString)")
        
        guard let url = URL(string: urlString) else {
            alertMessage = "Invalid URL"
            showErrorAlert = true
            return
        }
        
        // Create boundary for multipart form data
        let boundary = "Boundary-\(UUID().uuidString)"
        
        var request = URLRequest(url: url)
        // Try PUT method (some APIs use PUT for updates even with form data)
        request.httpMethod = "PUT"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        // Create multipart form data
        var body = Data()
        
        // Add text fields
        let fields: [String: String] = [
            "c_name": companyName,
            "c_email": email,
            "c_address": address,
            "c_focal_person": focalPerson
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
            print("🔵 Sending POST request to: \(urlString)")
            print("🔵 Fields: \(fields)")
            print("🔵 Has logo: \(selectedLogo != nil)")
            
            let (responseData, response) = try await URLSession.shared.upload(for: request, from: body)
            
            if let httpResponse = response as? HTTPURLResponse {
                print("🔵 Response status code: \(httpResponse.statusCode)")
                
                if let responseString = String(data: responseData, encoding: .utf8) {
                    print("🔵 Response body: \(responseString)")
                }
                
                if (200...299).contains(httpResponse.statusCode) {
                    // Success
                    if let decoded = try? JSONDecoder().decode(CompanyUpdateResponse.self, from: responseData) {
                        alertMessage = decoded.message
                        if let newLogoUrl = decoded.c_logo {
                            currentLogoUrl = newLogoUrl
                            selectedLogo = nil // Clear selected logo after successful upload
                        }
                    } else {
                        alertMessage = "Company profile updated successfully"
                    }
                    showSuccessAlert = true
                } else {
                    // Error
                    if let errorString = String(data: responseData, encoding: .utf8) {
                        alertMessage = errorString
                    } else {
                        alertMessage = "Server error: \(httpResponse.statusCode)"
                    }
                    showErrorAlert = true
                }
            }
        } catch {
            alertMessage = "Failed to update profile: \(error.localizedDescription)"
            showErrorAlert = true
        }
    }
}

// MARK: - Image Picker (reusing from SignUp if needed, or define here)

struct CompanyImagePicker: UIViewControllerRepresentable {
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
        let parent: CompanyImagePicker
        
        init(_ parent: CompanyImagePicker) {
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

