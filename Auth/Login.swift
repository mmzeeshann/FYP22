//import SwiftUI
//
//// MARK: - Network models
//
//struct LoginRequest: Codable {
//    let LoginId: String
//    let LoginPassword: String
//    let OTP: String
//}
//
//struct LoginResponse: Codable {
//    let message: String
//    let role: Int?
//    let user_id: Int?
//
//    // student
//    let Reg_No: String?
//    let Name: String?
//    let Email: String?
//    let ProfilePic: String?
//
//    // company
//    let c_id: Int?
//    let c_name: String?
//    let c_email: String?
//    let c_logo: String?
//
//    // AD / Admin
//    let ad_id: Int?
//    let admin_id: Int?
//}
//
//struct ApiErrorMessage: Codable {
//    let Message: String?
//}
//
//// MARK: - LOGIN VIEW
//
//struct LoginView: View {
//
//    @State private var path: [AppRoute] = []
//
//    @State private var loginId = ""
//    @State private var password = ""
//    @State private var isPasswordVisible = false
//
//    @State private var isLoading = false
//    @State private var infoMessage: String?
//    @State private var showInfoAlert = false
//    @State private var errorMessage: String?
//    @State private var showErrorAlert = false
//
//    var body: some View {
//        NavigationStack(path: $path) {
//            VStack(spacing: 32) {
//
//                // Title
//                VStack(spacing: 8) {
//                    Text("Sign in")
//                        .font(.system(size: 32, weight: .bold))
//                    Text("Unlock great opportunities")
//                        .font(.system(size: 16))
//                        .foregroundColor(.gray)
//                }
//                .padding(.top, 40)
//
//                // Fields
//                VStack(spacing: 16) {
//
//                    HStack {
//                        Image(systemName: "envelope")
//                            .foregroundColor(.gray)
//                        TextField("Enter your ID", text: $loginId)
//                            .autocapitalization(.none)
//                            .disableAutocorrection(true)
//                    }
//                    .padding()
//                    .frame(height: 54)
//                    .background(Color(white: 0.96))
//                    .cornerRadius(8)
//
//                    HStack {
//                        Image(systemName: "lock")
//                            .foregroundColor(.gray)
//
//                        if isPasswordVisible {
//                            TextField("Enter your Password", text: $password)
//                        } else {
//                            SecureField("Enter your Password", text: $password)
//                        }
//
//                        Button {
//                            isPasswordVisible.toggle()
//                        } label: {
//                            Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
//                                .foregroundColor(.gray)
//                        }
//                    }
//                    .padding()
//                    .frame(height: 54)
//                    .background(Color(white: 0.96))
//                    .cornerRadius(8)
//                }
//                .padding(.horizontal, 24)
//
//                // Sign in button
//                Button {
//                    Task { await login() }
//                } label: {
//                    if isLoading {
//                        ProgressView()
//                            .frame(maxWidth: .infinity)
//                            .padding()
//                    } else {
//                        Text("Sign in")
//                            .foregroundColor(.white)
//                            .font(.system(size: 18, weight: .semibold))
//                            .frame(maxWidth: .infinity)
//                            .padding()
//                    }
//                }
//                .background(Color.mint)
//                .cornerRadius(8)
//                .padding(.horizontal, 24)
//                .disabled(loginId.isEmpty || password.isEmpty || isLoading)
//                .opacity((loginId.isEmpty || password.isEmpty) ? 0.5 : 1)
//
//                // Sign up row
//                HStack(spacing: 4) {
//                    Text("New user?")
//                        .foregroundColor(.gray)
//                    Button("Sign up") {}
//                        .foregroundColor(.mint)
//                }
//
//                Spacer()
//            }
//            .alert("Info", isPresented: $showInfoAlert) {
//                Button("OK", role: .cancel) {}
//            } message: {
//                Text(infoMessage ?? "")
//            }
//            .alert("Error", isPresented: $showErrorAlert) {
//                Button("OK", role: .cancel) {}
//            } message: {
//                Text(errorMessage ?? "Something went wrong.")
//            }
//            .navigationDestination(for: AppRoute.self) { route in
//                switch route {
//                case let .student(userId, regNo, email):
//                    StudentHome(userId: userId, regNo: regNo, email: email)
//
//                case let .company(userId, companyId, email):
//                    CompanyHome(userId: userId, companyId: companyId, email: email)
//
//                case let .ad(userId, adId, email):
//                    ADHome(userId: userId, adId: adId, email: email)
//
//                case .admin:
//                    AdminHome()
//                }
//            }
//        }
//    }
//
//    // MARK: - API CALL
//
//    @MainActor
//    private func login() async {
//        guard let url = URL(string: "http://10.211.55.6/ILOMSAppWebApi/api/auth/login") else {
//            errorMessage = "Invalid URL"
//            showErrorAlert = true
//            return
//        }
//
//        isLoading = true
//        defer { isLoading = false }
//
//        let body = LoginRequest(
//            LoginId: loginId,
//            LoginPassword: password,
//            OTP: ""
//        )
//
//        do {
//            let jsonData = try JSONEncoder().encode(body)
//
//            var request = URLRequest(url: url)
//            request.httpMethod = "POST"
//            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
//            request.httpBody = jsonData
//
//            let (data, response) = try await URLSession.shared.data(for: request)
//
//            if let http = response as? HTTPURLResponse,
//               !(200...299).contains(http.statusCode) {
//
//                if let apiErr = try? JSONDecoder().decode(ApiErrorMessage.self, from: data),
//                   let msg = apiErr.Message {
//                    errorMessage = msg
//                } else {
//                    errorMessage = "Server error: \(http.statusCode)"
//                }
//                showErrorAlert = true
//                return
//            }
//
//            let decoded = try JSONDecoder().decode(LoginResponse.self, from: data)
//
//            // OTP step
//            if decoded.message == "OTP sent to your email" {
//                infoMessage = decoded.message + "\n" + (decoded.Email ?? decoded.c_email ?? "")
//                showInfoAlert = true
//                return
//            }
//
//            // DIRECT LOGIN SUCCESS
//            guard decoded.message == "Login successful",
//                  let role = decoded.role,
//                  let uid = decoded.user_id else {
//                infoMessage = decoded.message
//                showInfoAlert = true
//                return
//            }
//
//            // ROUTING WITH DATA
//            switch role {
//            case 0:
//                let regNo = decoded.Reg_No ?? ""
//                let email = decoded.Email
//                path.append(.student(userId: uid, regNo: regNo, email: email))
//
//            case 1:
//                let companyId = decoded.c_id ?? 0
//                let email = decoded.c_email
//                path.append(.company(userId: uid, companyId: companyId, email: email))
//
//            case 2:
//                let adId = decoded.ad_id ?? 0
//                let email = decoded.Email ?? decoded.c_email
//                path.append(.ad(userId: uid, adId: adId, email: email))
//
//            case 3:
//                path.append(.admin)
//
//
//            default:
//                errorMessage = "Unknown role."
//                showErrorAlert = true
//            }
//
//        } catch {
//            errorMessage = "Failed: \(error.localizedDescription)"
//            showErrorAlert = true
//        }
//    }
//}
//import SwiftUI
//
//// MARK: - Network models
//
//struct LoginRequest: Codable {
//    let LoginId: String
//    let LoginPassword: String
//    let OTP: String
//}
//
//struct LoginResponse: Codable {
//    let message: String
//    let role: Int?
//    let user_id: Int?
//
//    // student
//    let Reg_No: String?
//    let Name: String?
//    let Email: String?
//    let ProfilePic: String?
//
//    // company
//    let c_id: Int?
//    let c_name: String?
//    let c_email: String?
//    let c_logo: String?
//
//    // AD / Admin
//    let ad_id: Int?
//    let admin_id: Int?
//}
//
//struct ApiErrorMessage: Codable {
//    let Message: String?
//}
//
//// MARK: - LOGIN VIEW
//
//struct LoginView: View {
//
//    @State private var path: [AppRoute] = []
//
//    @State private var loginId = ""
//    @State private var password = ""
//    @State private var isPasswordVisible = false
//
//    @State private var isLoading = false
//    @State private var infoMessage: String?
//    @State private var showInfoAlert = false
//    @State private var errorMessage: String?
//    @State private var showErrorAlert = false
//
//    // OTP sheet state
//    @State private var showOTPSheet = false
//    @State private var otpEmail: String?
//    // snapshot of credentials for OTP step
//    @State private var pendingLoginId = ""
//    @State private var pendingPassword = ""
//
//    var body: some View {
//        NavigationStack(path: $path) {
//            VStack(spacing: 32) {
//
//                // Title
//                VStack(spacing: 8) {
//                    Text("Sign in")
//                        .font(.system(size: 32, weight: .bold))
//                    Text("Unlock great opportunities")
//                        .font(.system(size: 16))
//                        .foregroundColor(.gray)
//                }
//                .padding(.top, 40)
//
//                // Fields
//                VStack(spacing: 16) {
//
//                    HStack {
//                        Image(systemName: "envelope")
//                            .foregroundColor(.gray)
//                        TextField("Enter your ID", text: $loginId)
//                            .autocapitalization(.none)
//                            .disableAutocorrection(true)
//                    }
//                    .padding()
//                    .frame(height: 54)
//                    .background(Color(white: 0.96))
//                    .cornerRadius(8)
//
//                    HStack {
//                        Image(systemName: "lock")
//                            .foregroundColor(.gray)
//
//                        if isPasswordVisible {
//                            TextField("Enter your Password", text: $password)
//                        } else {
//                            SecureField("Enter your Password", text: $password)
//                        }
//
//                        Button {
//                            isPasswordVisible.toggle()
//                        } label: {
//                            Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
//                                .foregroundColor(.gray)
//                        }
//                    }
//                    .padding()
//                    .frame(height: 54)
//                    .background(Color(white: 0.96))
//                    .cornerRadius(8)
//                }
//                .padding(.horizontal, 24)
//
//                // Sign in button
//                Button {
//                    Task { await login() }
//                } label: {
//                    if isLoading {
//                        ProgressView()
//                            .frame(maxWidth: .infinity)
//                            .padding()
//                    } else {
//                        Text("Sign in")
//                            .foregroundColor(.white)
//                            .font(.system(size: 18, weight: .semibold))
//                            .frame(maxWidth: .infinity)
//                            .padding()
//                    }
//                }
//                .background(Color.mint)
//                .cornerRadius(8)
//                .padding(.horizontal, 24)
//                .disabled(loginId.isEmpty || password.isEmpty || isLoading)
//                .opacity((loginId.isEmpty || password.isEmpty) ? 0.5 : 1)
//
//                // Sign up row
//                HStack(spacing: 4) {
//                    Text("New user?")
//                        .foregroundColor(.gray)
//                    Button("Sign up") {}
//                        .foregroundColor(.mint)
//                }
//
//                Spacer()
//            }
//            .alert("Info", isPresented: $showInfoAlert) {
//                Button("OK", role: .cancel) {}
//            } message: {
//                Text(infoMessage ?? "")
//            }
//            .alert("Error", isPresented: $showErrorAlert) {
//                Button("OK", role: .cancel) {}
//            } message: {
//                Text(errorMessage ?? "Something went wrong.")
//            }
//            .navigationDestination(for: AppRoute.self) { route in
//                switch route {
//                case let .student(userId, regNo, email):
//                    StudentHome(userId: userId, regNo: regNo, email: email)
//
//                case let .company(userId, companyId, email):
//                    CompanyHome(userId: userId, companyId: companyId, email: email)
//
//                case let .ad(userId, adId, email):
//                    ADHome(userId: userId, adId: adId, email: email)
//
//                case .admin:
//                    AdminHome()
//                }
//            }
//            .sheet(isPresented: $showOTPSheet) {
//                OTPView(
//                    email: otpEmail,
//                    loginId: pendingLoginId,
//                    password: pendingPassword
//                ) { response in
//                    // when OTP verified, route by role
//                    routeAfterLogin(decoded: response)
//                }
//            }
//        }
//    }
//
//    // MARK: - API CALL
//
//    @MainActor
//    private func login() async {
//        guard let url = URL(string: "http://10.211.55.6/ILOMSAppWebApi/api/auth/login") else {
//            errorMessage = "Invalid URL"
//            showErrorAlert = true
//            return
//        }
//
//        isLoading = true
//        defer { isLoading = false }
//
//        let body = LoginRequest(
//            LoginId: loginId,
//            LoginPassword: password,
//            OTP: ""
//        )
//
//        do {
//            let jsonData = try JSONEncoder().encode(body)
//
//            var request = URLRequest(url: url)
//            request.httpMethod = "POST"
//            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
//            request.httpBody = jsonData
//
//            let (data, response) = try await URLSession.shared.data(for: request)
//
//            if let http = response as? HTTPURLResponse,
//               !(200...299).contains(http.statusCode) {
//
//                if let apiErr = try? JSONDecoder().decode(ApiErrorMessage.self, from: data),
//                   let msg = apiErr.Message {
//                    errorMessage = msg
//                } else {
//                    errorMessage = "Server error: \(http.statusCode)"
//                }
//                showErrorAlert = true
//                return
//            }
//
//            let decoded = try JSONDecoder().decode(LoginResponse.self, from: data)
//
//            // OTP step
//            if decoded.message == "OTP sent to your email" {
//                // snapshot creds for second step
//                pendingLoginId = loginId
//                pendingPassword = password
//                otpEmail = decoded.Email ?? decoded.c_email
//                showOTPSheet = true
//                return
//            }
//
//            // DIRECT LOGIN SUCCESS
//            guard decoded.message == "Login successful",
//                  let _ = decoded.role,
//                  let _ = decoded.user_id else {
//                infoMessage = decoded.message
//                showInfoAlert = true
//                return
//            }
//
//            routeAfterLogin(decoded: decoded)
//
//        } catch {
//            errorMessage = "Failed: \(error.localizedDescription)"
//            showErrorAlert = true
//        }
//    }
//
//    @MainActor
//    private func routeAfterLogin(decoded: LoginResponse) {
//        guard let role = decoded.role,
//              let uid = decoded.user_id else {
//            errorMessage = "Invalid login data."
//            showErrorAlert = true
//            return
//        }
//
//        switch role {
//        case 0:
//            let regNo = decoded.Reg_No ?? ""
//            let email = decoded.Email
//            path.append(.student(userId: uid, regNo: regNo, email: email))
//
//        case 1:
//            let companyId = decoded.c_id ?? 0
//            let email = decoded.c_email
//            path.append(.company(userId: uid, companyId: companyId, email: email))
//
//        case 2:
//            let adId = decoded.ad_id ?? 0
//            let email = decoded.Email ?? decoded.c_email
//            path.append(.ad(userId: uid, adId: adId, email: email))
//
//        case 3:
//            path.append(.admin)
//
//        default:
//            errorMessage = "Unknown role."
//            showErrorAlert = true
//        }
//    }
//}
//
//// MARK: - OTP VIEW (in same file so Xcode SHUTS UP)
//
//struct OTPView: View {
//
//    let email: String?
//    let loginId: String
//    let password: String
//    let onVerified: (LoginResponse) -> Void
//
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var digits: [String] = Array(repeating: "", count: 6)
//    @FocusState private var focusedIndex: Int?
//
//    @State private var isLoading = false
//    @State private var errorMessage: String?
//    @State private var showError = false
//
//    private let apiURL = URL(string: "http://10.211.55.6/ILOMSAppWebApi/api/auth/login")!
//
//    var body: some View {
//        VStack(spacing: 32) {
//
//            Spacer(minLength: 40)
//
//            // Message
//            VStack(spacing: 4) {
//                HStack(spacing: 8) {
//                    Image(systemName: "envelope")
//                        .foregroundColor(.mint)
//                    Text("An OTP has been sent to \(email ?? "-").")
//                        .font(.system(size: 15))
//                        .multilineTextAlignment(.center)
//                }
//
//                (
//                    Text("It will expire in ")
//                        .font(.system(size: 15))
//                    +
//                    Text("5 minutes.")
//                        .font(.system(size: 15, weight: .semibold))
//                        .foregroundColor(.mint)
//                )
//            }
//            .multilineTextAlignment(.center)
//            .padding(.horizontal, 32)
//
//            // OTP boxes
//            HStack(spacing: 12) {
//                ForEach(0..<6, id: \.self) { index in
//                    TextField("", text: $digits[index])
//                        .keyboardType(.numberPad)
//                        .multilineTextAlignment(.center)
//                        .font(.system(size: 20, weight: .semibold))
//                        .frame(width: 44, height: 44)
//                        .background(Color.white)
//                        .overlay(
//                            RoundedRectangle(cornerRadius: 8)
//                                .stroke(Color.mint, lineWidth: 1)
//                        )
//                        .focused($focusedIndex, equals: index)
//                        .onChange(of: digits[index]) { newValue in
//                            handleInput(newValue, at: index)
//                        }
//                }
//            }
//
//            .padding(.horizontal, 24)
//            .onAppear { focusedIndex = 0 }
//
//            // Verify button
//            Button {
//                Task { await verifyOTP() }
//            } label: {
//                if isLoading {
//                    ProgressView()
//                        .frame(maxWidth: .infinity)
//                        .padding()
//                } else {
//                    Text("Verify OTP")
//                        .foregroundColor(.white)
//                        .font(.system(size: 18, weight: .semibold))
//                        .frame(maxWidth: .infinity)
//                        .padding()
//                }
//            }
//            .background(Color.mint)
//            .cornerRadius(8)
//            .padding(.horizontal, 24)
//            .disabled(otpCode.count != 6 || isLoading)
//            .opacity(otpCode.count == 6 ? 1 : 0.5)
//
//            Spacer()
//        }
//        .background(Color(white: 0.97).ignoresSafeArea())
//        .alert("Error", isPresented: $showError) {
//            Button("OK", role: .cancel) {}
//        } message: {
//            Text(errorMessage ?? "Something went wrong.")
//        }
//    }
//
//    // MARK: - Helpers
//
//    private var otpCode: String {
//        digits.joined()
//    }
//
//    private func handleInput(_ value: String, at index: Int) {
//        let filtered = value.filter { $0.isNumber }
//        if filtered.isEmpty {
//            digits[index] = ""
//            focusedIndex = max(0, index - 1)
//        } else {
//            digits[index] = String(filtered.prefix(1))
//            if index < 5 {
//                focusedIndex = index + 1
//            } else {
//                focusedIndex = nil
//            }
//        }
//    }
//
//    // MARK: - API call
//
//    @MainActor
//    private func verifyOTP() async {
//        guard otpCode.count == 6 else { return }
//
//        isLoading = true
//        defer { isLoading = false }
//
//        let body = LoginRequest(
//            LoginId: loginId,
//            LoginPassword: password,
//            OTP: otpCode
//        )
//
//        do {
//            let jsonData = try JSONEncoder().encode(body)
//
//            var request = URLRequest(url: apiURL)
//            request.httpMethod = "POST"
//            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
//            request.httpBody = jsonData
//
//            let (data, response) = try await URLSession.shared.data(for: request)
//
//            if let http = response as? HTTPURLResponse,
//               !(200...299).contains(http.statusCode) {
//
//                if let apiErr = try? JSONDecoder().decode(ApiErrorMessage.self, from: data),
//                   let msg = apiErr.Message {
//                    errorMessage = msg
//                } else {
//                    errorMessage = "Server error: \(http.statusCode)"
//                }
//                showError = true
//                return
//            }
//
//            let decoded = try JSONDecoder().decode(LoginResponse.self, from: data)
//
//            guard decoded.message == "Login successful" else {
//                errorMessage = decoded.message
//                showError = true
//                return
//            }
//
//            onVerified(decoded)
//            dismiss()
//
//        } catch {
//            errorMessage = "Failed: \(error.localizedDescription)"
//            showError = true
//        }
//    }
//}








//
//import SwiftUI
//
//// MARK: - Network models
//
//struct LoginRequest: Codable {
//    let LoginId: String
//    let LoginPassword: String
//    let OTP: String
//}
//
//struct LoginResponse: Codable {
//    let message: String
//    let role: Int?
//    let user_id: Int?
//
//    // student
//    let Reg_No: String?
//    let Name: String?
//    let Email: String?
//    let ProfilePic: String?
//
//    // company
//    let c_id: Int?
//    let c_name: String?
//    let c_email: String?
//    let c_logo: String?
//
//    // AD / Admin
//    let ad_id: Int?
//    let admin_id: Int?
//}
//
//struct ApiErrorMessage: Codable {
//    let Message: String?
//}
//
//// MARK: - LOGIN VIEW
//
//struct LoginView: View {
//
//    @State private var path: [AppRoute] = [] // Path for navigation
//    @State private var loginId = ""
//    @State private var password = ""
//    @State private var isPasswordVisible = false
//    @State private var isLoading = false
//    @State private var infoMessage: String?
//    @State private var showInfoAlert = false
//    @State private var errorMessage: String?
//    @State private var showErrorAlert = false
//
//    // OTP sheet state
//    @State private var showOTPSheet = false
//    @State private var otpEmail: String?
//    // snapshot of credentials for OTP step
//    @State private var pendingLoginId = ""
//    @State private var pendingPassword = ""
//
//    var body: some View {
//        NavigationStack(path: $path) {
//            VStack(spacing: 32) {
//
//                // Title
//                VStack(spacing: 8) {
//                    Text("Sign in")
//                        .font(.system(size: 32, weight: .bold))
//                    Text("Unlock great opportunities")
//                        .font(.system(size: 16))
//                        .foregroundColor(.gray)
//                }
//                .padding(.top, 40)
//
//                // Fields
//                VStack(spacing: 16) {
//                    HStack {
//                        Image(systemName: "envelope")
//                            .foregroundColor(.gray)
//                        TextField("Enter your ID", text: $loginId)
//                            .autocapitalization(.none)
//                            .disableAutocorrection(true)
//                    }
//                    .padding()
//                    .frame(height: 54)
//                    .background(Color(white: 0.96))
//                    .cornerRadius(8)
//
//                    HStack {
//                        Image(systemName: "lock")
//                            .foregroundColor(.gray)
//
//                        if isPasswordVisible {
//                            TextField("Enter your Password", text: $password)
//                        } else {
//                            SecureField("Enter your Password", text: $password)
//                        }
//
//                        Button {
//                            isPasswordVisible.toggle()
//                        } label: {
//                            Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
//                                .foregroundColor(.gray)
//                        }
//                    }
//                    .padding()
//                    .frame(height: 54)
//                    .background(Color(white: 0.96))
//                    .cornerRadius(8)
//                }
//                .padding(.horizontal, 24)
//
//                // Sign in button
//                Button {
//                    Task { await login() }
//                } label: {
//                    if isLoading {
//                        ProgressView()
//                            .frame(maxWidth: .infinity)
//                            .padding()
//                    } else {
//                        Text("Sign in")
//                            .foregroundColor(.white)
//                            .font(.system(size: 18, weight: .semibold))
//                            .frame(maxWidth: .infinity)
//                            .padding()
//                    }
//                }
//                .background(Color.mint)
//                .cornerRadius(8)
//                .padding(.horizontal, 24)
//                .disabled(loginId.isEmpty || password.isEmpty || isLoading)
//                .opacity((loginId.isEmpty || password.isEmpty) ? 0.5 : 1)
//
//                // Sign up row
//                HStack(spacing: 4) {
//                    Text("New user?")
//                        .foregroundColor(.gray)
//                    Button("Sign up") {}
//                        .foregroundColor(.mint)
//                }
//
//                Spacer()
//            }
//            .alert("Info", isPresented: $showInfoAlert) {
//                Button("OK", role: .cancel) {}
//            } message: {
//                Text(infoMessage ?? "")
//            }
//            .alert("Error", isPresented: $showErrorAlert) {
//                Button("OK", role: .cancel) {}
//            } message: {
//                Text(errorMessage ?? "Something went wrong.")
//            }
////            .navigationDestination(for: AppRoute.self) { route in
////                switch route {
////                case let .student(userId, regNo, email):
////                    StudentHome(userId: userId, regNo: regNo, email: email ?? "No email")
////                case let .company(userId, companyId, email):
////                    CompanyHome(userId: userId, companyId: companyId, email: email ?? "No email")
////                case let .ad(userId, adId, email):
////                    ADHome(userId: userId, adId: adId, email: email ?? "No email")
////                case .admin:
////                    AdminHome()
////                }
////            }
//
//            .navigationDestination(for: AppRoute.self) { route in
//                switch route {
//                case let .student(userId, regNo, email):
//                    StudentHome(userId: userId, regNo: regNo, email: email ?? "No email")
//                case let .company(userId, companyId, email):
//                    CompanyHome(userId: userId, companyId: companyId, email: email ?? "No email")
//                case let .ad(userId, adId, email):
//                    ADHome(userId: userId, adId: adId, email: email ?? "No email")
//                case .admin:
//                    AdminHome()
//                }
//            }
//
//
//            .sheet(isPresented: $showOTPSheet) {
//                OTPView(
//                    email: otpEmail,
//                    loginId: pendingLoginId,
//                    password: pendingPassword
//                ) { response in
//                    // when OTP verified, route by role
//                    routeAfterLogin(decoded: response)
//                }
//            }
//        }
//    }
//
//    // MARK: - API CALL
//
//    @MainActor
//    private func login() async {
//        guard let url = URL(string: "http://10.211.55.6/ILOMSAppWebApi/api/auth/login") else {
//            errorMessage = "Invalid URL"
//            showErrorAlert = true
//            return
//        }
//
//        isLoading = true
//        defer { isLoading = false }
//
//        let body = LoginRequest(
//            LoginId: loginId,
//            LoginPassword: password,
//            OTP: ""
//        )
//
//        do {
//            let jsonData = try JSONEncoder().encode(body)
//
//            var request = URLRequest(url: url)
//            request.httpMethod = "POST"
//            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
//            request.httpBody = jsonData
//
//            let (data, response) = try await URLSession.shared.data(for: request)
//
//            if let http = response as? HTTPURLResponse,
//               !(200...299).contains(http.statusCode) {
//
//                if let apiErr = try? JSONDecoder().decode(ApiErrorMessage.self, from: data),
//                   let msg = apiErr.Message {
//                    errorMessage = msg
//                } else {
//                    errorMessage = "Server error: \(http.statusCode)"
//                }
//                showErrorAlert = true
//                return
//            }
//
//            let decoded = try JSONDecoder().decode(LoginResponse.self, from: data)
//
//            // OTP step
//            if decoded.message == "OTP sent to your email" {
//                // snapshot creds for second step
//                pendingLoginId = loginId
//                pendingPassword = password
//                otpEmail = decoded.Email ?? decoded.c_email
//                showOTPSheet = true
//                return
//            }
//
//            // DIRECT LOGIN SUCCESS
//            guard decoded.message == "Login successful",
//                  let _ = decoded.role,
//                  let _ = decoded.user_id else {
//                infoMessage = decoded.message
//                showInfoAlert = true
//                return
//            }
//
//            routeAfterLogin(decoded: decoded)
//
//        } catch {
//            errorMessage = "Failed: \(error.localizedDescription)"
//            showErrorAlert = true
//        }
//    }
//
//    @MainActor
//    private func routeAfterLogin(decoded: LoginResponse) {
//        guard let role = decoded.role,
//              let uid = decoded.user_id else {
//            errorMessage = "Invalid login data."
//            showErrorAlert = true
//            return
//        }
//
//        // Safely unwrap Email or c_email
//        let email = decoded.Email ?? decoded.c_email ?? ""
//
//        switch role {
//        case 0:
//            let regNo = decoded.Reg_No ?? ""
//            path.append(.student(userId: uid, regNo: regNo, email: email))
//
//        case 1:
//            let companyId = decoded.c_id ?? 0
//            path.append(.company(userId: uid, companyId: companyId, email: email))
//
//        case 2:
//            let adId = decoded.ad_id ?? 0
//            path.append(.ad(userId: uid, adId: adId, email: email))
//
//        case 3:
//            path.append(.admin)
//
//        default:
//            errorMessage = "Unknown role."
//            showErrorAlert = true
//        }
//    }
//
//}
//
//// MARK: - OTP VIEW (in same file so Xcode SHUTS UP)
//
//struct OTPView: View {
//
//    let email: String?
//    let loginId: String
//    let password: String
//    let onVerified: (LoginResponse) -> Void
//
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var digits: [String] = Array(repeating: "", count: 6)
//    @FocusState private var focusedIndex: Int?
//
//    @State private var isLoading = false
//    @State private var errorMessage: String?
//    @State private var showError = false
//
//    private let apiURL = URL(string: "http://10.211.55.6/ILOMSAppWebApi/api/auth/login")!
//
//    var body: some View {
//        VStack(spacing: 32) {
//
//            Spacer(minLength: 40)
//
//            VStack(spacing: 4) {
//                HStack(spacing: 8) {
//                    Image(systemName: "envelope")
//                        .foregroundColor(.mint)
//                    Text("An OTP has been sent to \(email ?? "-").")
//                        .font(.system(size: 15))
//                        .multilineTextAlignment(.center)
//                }
//
//                (
//                    Text("It will expire in ")
//                        .font(.system(size: 15))
//                    +
//                    Text("5 minutes.")
//                        .font(.system(size: 15, weight: .semibold))
//                        .foregroundColor(.mint)
//                )
//            }
//            .multilineTextAlignment(.center)
//            .padding(.horizontal, 32)
//
//            HStack(spacing: 12) {
//                ForEach(0..<6, id: \.self) { index in
//                    TextField("", text: $digits[index])
//                        .keyboardType(.numberPad)
//                        .multilineTextAlignment(.center)
//                        .font(.system(size: 20, weight: .semibold))
//                        .frame(width: 44, height: 44)
//                        .background(Color.white)
//                        .overlay(
//                            RoundedRectangle(cornerRadius: 8)
//                                .stroke(Color.mint, lineWidth: 1)
//                        )
//                        .focused($focusedIndex, equals: index)
//                        .onChange(of: digits[index]) { newValue in
//                            handleInput(newValue, at: index)
//                        }
//                }
//            }
//
//            .padding(.horizontal, 24)
//            .onAppear { focusedIndex = 0 }
//
//            Button {
//                Task { await verifyOTP() }
//            } label: {
//                if isLoading {
//                    ProgressView()
//                        .frame(maxWidth: .infinity)
//                        .padding()
//                } else {
//                    Text("Verify OTP")
//                        .foregroundColor(.white)
//                        .font(.system(size: 18, weight: .semibold))
//                        .frame(maxWidth: .infinity)
//                        .padding()
//                }
//            }
//            .background(Color.mint)
//            .cornerRadius(8)
//            .padding(.horizontal, 24)
//            .disabled(otpCode.count != 6 || isLoading)
//            .opacity(otpCode.count == 6 ? 1 : 0.5)
//
//            Spacer()
//        }
//        .background(Color(white: 0.97).ignoresSafeArea())
//        .alert("Error", isPresented: $showError) {
//            Button("OK", role: .cancel) {}
//        } message: {
//            Text(errorMessage ?? "Something went wrong.")
//        }
//    }
//
//    // MARK: - Helpers
//
//    private var otpCode: String {
//        digits.joined()
//    }
//
//    private func handleInput(_ value: String, at index: Int) {
//        let filtered = value.filter { $0.isNumber }
//        if filtered.isEmpty {
//            digits[index] = ""
//            focusedIndex = max(0, index - 1)
//        } else {
//            digits[index] = String(filtered.prefix(1))
//            if index < 5 {
//                focusedIndex = index + 1
//            } else {
//                focusedIndex = nil
//            }
//        }
//    }
//
//    // MARK: - API call
//
//    @MainActor
//    private func verifyOTP() async {
//        guard otpCode.count == 6 else { return }
//
//        isLoading = true
//        defer { isLoading = false }
//
//        let body = LoginRequest(
//            LoginId: loginId,
//            LoginPassword: password,
//            OTP: otpCode
//        )
//
//        do {
//            let jsonData = try JSONEncoder().encode(body)
//
//            var request = URLRequest(url: apiURL)
//            request.httpMethod = "POST"
//            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
//            request.httpBody = jsonData
//
//            let (data, response) = try await URLSession.shared.data(for: request)
//
//            if let http = response as? HTTPURLResponse,
//               !(200...299).contains(http.statusCode) {
//
//                if let apiErr = try? JSONDecoder().decode(ApiErrorMessage.self, from: data),
//                   let msg = apiErr.Message {
//                    errorMessage = msg
//                } else {
//                    errorMessage = "Server error: \(http.statusCode)"
//                }
//                showError = true
//                return
//            }
//
//            let decoded = try JSONDecoder().decode(LoginResponse.self, from: data)
//
//            guard decoded.message == "Login successful" else {
//                errorMessage = decoded.message
//                showError = true
//                return
//            }
//
//            onVerified(decoded)
//            dismiss()
//
//        } catch {
//            errorMessage = "Failed: \(error.localizedDescription)"
//            showError = true
//        }
//    }
//}




import SwiftUI

// MARK: - Network models

struct LoginRequest: Codable {
    let LoginId: String
    let LoginPassword: String
    let OTP: String
}

struct LoginResponse: Codable {
    let message: String
    let role: Int?
    let user_id: Int?

    // student
    let Reg_No: String?
    let Name: String?
    let Email: String?
    let ProfilePic: String?

    // company
    let c_id: Int?
    let c_name: String?
    let c_email: String?
    let c_logo: String?

    // AD / Admin
    let ad_id: Int?
    let admin_id: Int?
}

struct ApiErrorMessage: Codable {
    let Message: String?
}

// MARK: - LOGIN VIEW

struct LoginView: View {

    @State private var path: [AppRoute] = [] // Path for navigation
    @State private var loginId = ""
    @State private var password = ""
    @State private var isPasswordVisible = false
    @State private var isLoading = false
    @State private var infoMessage: String?
    @State private var showInfoAlert = false
    @State private var errorMessage: String?
    @State private var showErrorAlert = false

    // OTP sheet state
    @State private var showOTPSheet = false
    @State private var otpEmail: String?
    // snapshot of credentials for OTP step
    @State private var pendingLoginId = ""
    @State private var pendingPassword = ""
    
    // Sign up sheet state
    @State private var showSignUpSheet = false
    @State private var signedUpEmail: String?

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 32) {

                // Title
                VStack(spacing: 8) {
                    Text("Sign in")
                        .font(.system(size: 32, weight: .bold))
                    Text("Unlock great opportunities")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                }
                .padding(.top, 40)

                // Fields
                VStack(spacing: 16) {
                    HStack {
                        Image(systemName: "envelope")
                            .foregroundColor(.gray)
                        TextField("Enter your ID", text: $loginId)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                    }
                    .padding()
                    .frame(height: 54)
                    .background(Color(white: 0.96))
                    .cornerRadius(8)

                    HStack {
                        Image(systemName: "lock")
                            .foregroundColor(.gray)

                        if isPasswordVisible {
                            TextField("Enter your Password", text: $password)
                        } else {
                            SecureField("Enter your Password", text: $password)
                        }

                        Button {
                            isPasswordVisible.toggle()
                        } label: {
                            Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                                .foregroundColor(.gray)
                        }
                    }
                    .padding()
                    .frame(height: 54)
                    .background(Color(white: 0.96))
                    .cornerRadius(8)
                }
                .padding(.horizontal, 24)

                // Sign in button
                Button {
                    Task { await login() }
                } label: {
                    if isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding()
                    } else {
                        Text("Sign in")
                            .foregroundColor(.white)
                            .font(.system(size: 18, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                }
                .background(Color.mint)
                .cornerRadius(8)
                .padding(.horizontal, 24)
                .disabled(loginId.isEmpty || password.isEmpty || isLoading)
                .opacity((loginId.isEmpty || password.isEmpty) ? 0.5 : 1)

                // Sign up row
                HStack(spacing: 4) {
                    Text("New user?")
                        .foregroundColor(.gray)
                    Button("Sign up") {
                        showSignUpSheet = true
                    }
                    .foregroundColor(.mint)
                }

                Spacer()
            }
            .alert("Info", isPresented: $showInfoAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(infoMessage ?? "")
            }
            .alert("Error", isPresented: $showErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "Something went wrong.")
            }
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case let .student(userId, regNo, email):
                    StudentHome(userId: userId, regNo: regNo, email: email ?? "No email")
                case let .company(userId, companyId, email):
                    CompanyHome(userId: userId, companyId: companyId, email: email ?? "No email")
                case let .ad(userId, adId, email):
                    ADHome(userId: userId, adId: adId, email: email ?? "No email")
                case .admin:
                    AdminHome()
                }
            }
            .sheet(isPresented: $showOTPSheet) {
                OTPView(
                    email: otpEmail,
                    loginId: pendingLoginId,
                    password: pendingPassword
                ) { response in
                    // when OTP verified, route by role
                    routeAfterLogin(decoded: response)
                }
            }
            .fullScreenCover(isPresented: $showSignUpSheet, onDismiss: {
                // When signup sheet dismisses, check if we have an email to pre-fill
                if let email = signedUpEmail {
                    loginId = email
                    infoMessage = "Account created successfully! Please log in."
                    showInfoAlert = true
                    signedUpEmail = nil
                }
            }) {
                NavigationView {
                    SignUp { signedUpEmail in
                        // This closure is called when signup is successful
                        self.signedUpEmail = signedUpEmail
                        showSignUpSheet = false
                    }
                    .navigationBarItems(trailing: Button("Cancel") {
                        showSignUpSheet = false
                    })
                }
            }
        }
    }

    // MARK: - API CALL

    @MainActor
    private func login() async {
        guard let url = URL(string: "http://10.211.55.6/ILOMSAppWebApi/api/auth/login") else {
            errorMessage = "Invalid URL"
            showErrorAlert = true
            return
        }

        isLoading = true
        defer { isLoading = false }

        let body = LoginRequest(
            LoginId: loginId,
            LoginPassword: password,
            OTP: ""
        )

        do {
            let jsonData = try JSONEncoder().encode(body)

            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = jsonData

            let (data, response) = try await URLSession.shared.data(for: request)

            if let http = response as? HTTPURLResponse,
               !(200...299).contains(http.statusCode) {

                if let apiErr = try? JSONDecoder().decode(ApiErrorMessage.self, from: data),
                   let msg = apiErr.Message {
                    errorMessage = msg
                } else {
                    errorMessage = "Server error: \(http.statusCode)"
                }
                showErrorAlert = true
                return
            }

            let decoded = try JSONDecoder().decode(LoginResponse.self, from: data)

            // OTP step
            if decoded.message == "OTP sent to your email" {
                // snapshot creds for second step
                pendingLoginId = loginId
                pendingPassword = password
                otpEmail = decoded.Email ?? decoded.c_email
                showOTPSheet = true
                return
            }

            // DIRECT LOGIN SUCCESS
            guard decoded.message == "Login successful",
                  let _ = decoded.role,
                  let _ = decoded.user_id else {
                infoMessage = decoded.message
                showInfoAlert = true
                return
            }

            routeAfterLogin(decoded: decoded)

        } catch {
            errorMessage = "Failed: \(error.localizedDescription)"
            showErrorAlert = true
        }
    }

    @MainActor
    private func routeAfterLogin(decoded: LoginResponse) {
        guard let role = decoded.role,
              let uid = decoded.user_id else {
            errorMessage = "Invalid login data."
            showErrorAlert = true
            return
        }

        // Safely unwrap Email or c_email
        let email = decoded.Email ?? decoded.c_email ?? ""

        switch role {
        case 0:
            let regNo = decoded.Reg_No ?? ""
            path.append(.student(userId: uid, regNo: regNo, email: email))

        case 1:
            let companyId = decoded.c_id ?? 0
            path.append(.company(userId: uid, companyId: companyId, email: email))

        case 2:
            let adId = decoded.ad_id ?? 0
            path.append(.ad(userId: uid, adId: adId, email: email))

        case 3:
            path.append(.admin)

        default:
            errorMessage = "Unknown role."
            showErrorAlert = true
        }
    }

}

// MARK: - OTP VIEW

struct OTPView: View {

    let email: String?
    let loginId: String
    let password: String
    let onVerified: (LoginResponse) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var digits: [String] = Array(repeating: "", count: 6)
    @FocusState private var focusedIndex: Int?

    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showError = false

    private let apiURL = URL(string: "http://10.211.55.6/ILOMSAppWebApi/api/auth/login")!

    var body: some View {
        VStack(spacing: 32) {

            Spacer(minLength: 40)

            VStack(spacing: 4) {
                HStack(spacing: 8) {
                    Image(systemName: "envelope")
                        .foregroundColor(.mint)
                    Text("An OTP has been sent to \(email ?? "-").")
                        .font(.system(size: 15))
                        .multilineTextAlignment(.center)
                }

                (
                    Text("It will expire in ")
                        .font(.system(size: 15))
                    +
                    Text("5 minutes.")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.mint)
                )
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 32)

            HStack(spacing: 12) {
                ForEach(0..<6, id: \.self) { index in
                    TextField("", text: $digits[index])
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.center)
                        .font(.system(size: 20, weight: .semibold))
                        .frame(width: 44, height: 44)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.mint, lineWidth: 1)
                        )
                        .focused($focusedIndex, equals: index)
                        .onChange(of: digits[index]) { newValue in
                            handleInput(newValue, at: index)
                        }
                }
            }

            .padding(.horizontal, 24)
            .onAppear { focusedIndex = 0 }

            Button {
                Task { await verifyOTP() }
            } label: {
                if isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding()
                } else {
                    Text("Verify OTP")
                        .foregroundColor(.white)
                        .font(.system(size: 18, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding()
                }
            }
            .background(Color.mint)
            .cornerRadius(8)
            .padding(.horizontal, 24)
            .disabled(otpCode.count != 6 || isLoading)
            .opacity(otpCode.count == 6 ? 1 : 0.5)

            Spacer()
        }
        .background(Color(white: 0.97).ignoresSafeArea())
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "Something went wrong.")
        }
    }

    // MARK: - Helpers

    private var otpCode: String {
        digits.joined()
    }

    private func handleInput(_ value: String, at index: Int) {
        let filtered = value.filter { $0.isNumber }
        if filtered.isEmpty {
            digits[index] = ""
            focusedIndex = max(0, index - 1)
        } else {
            digits[index] = String(filtered.prefix(1))
            if index < 5 {
                focusedIndex = index + 1
            } else {
                focusedIndex = nil
            }
        }
    }

    // MARK: - API call

    @MainActor
    private func verifyOTP() async {
        guard otpCode.count == 6 else { return }

        isLoading = true
        defer { isLoading = false }

        let body = LoginRequest(
            LoginId: loginId,
            LoginPassword: password,
            OTP: otpCode
        )

        do {
            let jsonData = try JSONEncoder().encode(body)

            var request = URLRequest(url: apiURL)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = jsonData

            let (data, response) = try await URLSession.shared.data(for: request)

            if let http = response as? HTTPURLResponse,
               !(200...299).contains(http.statusCode) {

                if let apiErr = try? JSONDecoder().decode(ApiErrorMessage.self, from: data),
                   let msg = apiErr.Message {
                    errorMessage = msg
                } else {
                    errorMessage = "Server error: \(http.statusCode)"
                }
                showError = true
                return
            }

            let decoded = try JSONDecoder().decode(LoginResponse.self, from: data)

            guard decoded.message == "Login successful" else {
                errorMessage = decoded.message
                showError = true
                return
            }

            onVerified(decoded)
            dismiss()

        } catch {
            errorMessage = "Failed: \(error.localizedDescription)"
            showError = true
        }
    }
}
