import SwiftUI

// MARK: - MODEL TYPES
struct StudentCompany: Codable, Hashable, Identifiable {
    let id: Int
    let c_name: String
    let c_email: String
    let c_address: String
    let c_focalperson: String
    let c_logo: String?
    
    enum CodingKeys: String, CodingKey {
        case id = "c_id"
        case c_name
        case c_email
        case c_address
        case c_focalperson
        case c_logo
    }
    
    // Convenience initializer
    init(id: Int, c_name: String, c_email: String, c_address: String, c_focalperson: String, c_logo: String? = nil) {
        self.id = id
        self.c_name = c_name
        self.c_email = c_email
        self.c_address = c_address
        self.c_focalperson = c_focalperson
        self.c_logo = c_logo
    }
}

// MARK: - Side Menu View
struct SideMenuView: View {
    @Binding var showMenu: Bool
    let email: String?
    let regNo: String
    let onChangePassword: () -> Void
    let onLogout: () -> Void
    
    var body: some View {
        Color.black.opacity(0.3)
            .ignoresSafeArea()
            .onTapGesture {
                withAnimation {
                    showMenu = false
                }
            }
            .overlay(
                VStack {
                    Spacer()
                    
                    VStack(spacing: 0) {
                        // User Info
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(email ?? "Student Email")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.black)
                                
                                Text("Reg: \(regNo)")
                                    .font(.system(size: 12))
                                    .foregroundColor(.gray)
                            }
                            
                            Spacer()
                            
                            Button {
                                withAnimation {
                                    showMenu = false
                                }
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 15)
                        
                        Divider()
                        
                        // Menu Buttons
                        Button {
                            withAnimation {
                                showMenu = false
                            }
                            onChangePassword()
                        } label: {
                            HStack {
                                Image(systemName: "lock.fill")
                                    .foregroundColor(.blue)
                                    .frame(width: 20)
                                
                                Text("Change Password")
                                    .foregroundColor(.black)
                                    .font(.system(size: 15, weight: .medium))
                                
                                Spacer()
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 15)
                        }
                        
                        Divider()
                        
                        Button {
                            onLogout()
                        } label: {
                            HStack {
                                Image(systemName: "arrow.right.square.fill")
                                    .foregroundColor(.red)
                                    .frame(width: 20)
                                
                                Text("Logout")
                                    .foregroundColor(.red)
                                    .font(.system(size: 15, weight: .medium))
                                
                                Spacer()
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 15)
                        }
                    }
                    .background(Color.white)
                    .cornerRadius(12)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 80)
                    .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: -5)
                }
                .transition(.move(edge: .bottom))
            )
    }
}

// MARK: - Company Detail View
struct CompanyDetailView: View {
    let company: StudentCompany
    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            detailContent
                .navigationTitle("Company Details")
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
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    private var detailContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Company Logo and Name
                HStack(alignment: .top, spacing: 20) {
                    if let logoPath = company.c_logo, !logoPath.isEmpty,
                       let url = URL(string: apiBase + logoPath) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .empty:
                                ProgressView()
                                    .frame(width: 80, height: 80)
                            case .success(let image):
                                image
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 80, height: 80)
                                    .cornerRadius(12)
                            case .failure:
                                defaultLogo(company.c_name, size: 80)
                            @unknown default:
                                defaultLogo(company.c_name, size: 80)
                            }
                        }
                    } else {
                        defaultLogo(company.c_name, size: 80)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text(company.c_name)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        if !company.c_focalperson.isEmpty {
                            Text("Contact: \(company.c_focalperson)")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                    }
                }
                
                Divider()
                
                // Company Details
                VStack(alignment: .leading, spacing: 16) {
                    DetailRow(icon: "mappin.and.ellipse", title: "Address", value: company.c_address)
                    DetailRow(icon: "envelope.fill", title: "Email", value: company.c_email)
                }
                
                Spacer()
            }
            .padding()
        }
    }
    
    private func defaultLogo(_ companyName: String, size: CGFloat) -> some View {
        Circle()
            .fill(logoColor(for: companyName))
            .frame(width: size, height: size)
            .overlay(
                Text(companyName.prefix(1).uppercased())
                    .font(.system(size: size * 0.5, weight: .bold))
                    .foregroundColor(.white)
            )
    }
    
    private func logoColor(for companyName: String) -> Color {
        let colors: [Color] = [.blue, .green, .orange, .purple, .red, .indigo, .mint, .pink]
        let hash = companyName.hash
        let index = abs(hash) % colors.count
        return colors[index]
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
    
    // For Company Details navigation
    @State private var selectedCompany: StudentCompany?
    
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
            
            // Side Menu
            if showMenu {
                SideMenuView(
                    showMenu: $showMenu,
                    email: email,
                    regNo: regNo,
                    onChangePassword: {
                        alertMessage = "Change Password - Coming Soon"
                        showAlert = true
                    },
                    onLogout: {
                        alertMessage = "Please logout from the Home tab"
                        showAlert = true
                    }
                )
            }
        }
        .task {
            await fetchCompanies()
        }
        .alert("Message", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage ?? "")
        }
        .sheet(item: $selectedCompany) { company in
            CompanyDetailView(company: company)
        }
    }
    
    private var header: some View {
        HStack {
            Button {
                withAnimation {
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
            
            Circle()
                .fill(Color.blue)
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
                // Company Logo
                if let logoPath = company.c_logo, !logoPath.isEmpty,
                   let url = URL(string: apiBase + logoPath) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            ProgressView()
                                .frame(width: 50, height: 50)
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFit()
                                .frame(width: 50, height: 50)
                                .cornerRadius(8)
                        case .failure:
                            defaultLogo(company.c_name)
                        @unknown default:
                            defaultLogo(company.c_name)
                        }
                    }
                } else {
                    defaultLogo(company.c_name)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(company.c_name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    if !company.c_address.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "mappin.and.ellipse")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                            Text(company.c_address)
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                                .lineLimit(2)
                        }
                    }
                    
                    if !company.c_focalperson.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "person.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                            Text("Contact: \(company.c_focalperson)")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding(.leading, 4)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            
            Divider()
                .padding(.vertical, 4)
            
            // Contact Info Section
            if !company.c_email.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: "envelope.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.blue)
                        .frame(width: 20)
                    
                    Text(company.c_email)
                        .font(.system(size: 12))
                        .foregroundColor(.blue)
                        .lineLimit(1)
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    private func defaultLogo(_ companyName: String) -> some View {
        Circle()
            .fill(logoColor(for: companyName))
            .frame(width: 50, height: 50)
            .overlay(
                Text(companyName.prefix(1).uppercased())
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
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
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        guard let url = URL(string: "\(apiBase)/api/student/getAllCompanies") else {
            errorMessage = "Invalid URL for companies"
            return
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            if let httpResponse = response as? HTTPURLResponse {
                switch httpResponse.statusCode {
                case 200:
                    // Try to decode as an array directly
                    do {
                        let decodedArray = try JSONDecoder().decode([StudentCompany].self, from: data)
                        self.companies = decodedArray
                    } catch {
                        // If that fails, try to decode as a wrapper object
                        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                            // Check if it's an array or an object with a companies key
                            if let companiesArray = json["companies"] as? [[String: Any]] {
                                // Manual parsing
                                var parsedCompanies: [StudentCompany] = []
                                for companyDict in companiesArray {
                                    if let id = companyDict["c_id"] as? Int,
                                       let name = companyDict["c_name"] as? String {
                                        let email = companyDict["c_email"] as? String ?? ""
                                        let address = companyDict["c_address"] as? String ?? ""
                                        let focalPerson = companyDict["c_focalperson"] as? String ?? ""
                                        let logo = companyDict["c_logo"] as? String
                                        
                                        parsedCompanies.append(StudentCompany(
                                            id: id,
                                            c_name: name,
                                            c_email: email,
                                            c_address: address,
                                            c_focalperson: focalPerson,
                                            c_logo: logo
                                        ))
                                    }
                                }
                                self.companies = parsedCompanies
                            } else if let companiesArray = json as? [[String: Any]] {
                                // The response is directly an array
                                var parsedCompanies: [StudentCompany] = []
                                for companyDict in companiesArray {
                                    if let id = companyDict["c_id"] as? Int,
                                       let name = companyDict["c_name"] as? String {
                                        let email = companyDict["c_email"] as? String ?? ""
                                        let address = companyDict["c_address"] as? String ?? ""
                                        let focalPerson = companyDict["c_focalperson"] as? String ?? ""
                                        let logo = companyDict["c_logo"] as? String
                                        
                                        parsedCompanies.append(StudentCompany(
                                            id: id,
                                            c_name: name,
                                            c_email: email,
                                            c_address: address,
                                            c_focalperson: focalPerson,
                                            c_logo: logo
                                        ))
                                    }
                                }
                                self.companies = parsedCompanies
                            } else {
                                errorMessage = "Unexpected API response format"
                            }
                        } else {
                            errorMessage = "Failed to parse JSON response"
                        }
                    }
                    
                case 404:
                    errorMessage = "No companies found"
                    self.companies = []
                    
                default:
                    errorMessage = "Server error: \(httpResponse.statusCode)"
                }
            }
        } catch {
            errorMessage = "Failed to load companies: \(error.localizedDescription)"
        }
    }
}
