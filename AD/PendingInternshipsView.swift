//import SwiftUI
//
//struct PendingInternshipsView: View {
//
//    @State private var originalList: [ADInternshipModel] = []
//    @State private var filteredList: [ADInternshipModel] = []
//
//    @State private var searchText = ""
//    @State private var selectedCompany: String = "All"
//    @State private var selectedSemester: String = "All"
//    @State private var selectedCGPA: String = "All"
//
//    @State private var companies: [String] = ["All"]
//    @State private var semesters = ["All", "5", "6", "7", "8", "9", "10"]
//    @State private var cgpaOptions = ["All", "2.0", "2.5", "3.0", "3.5"]
//
//    @State private var isLoading = true
//    let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
//
//    var body: some View {
//        VStack {
//
//            // 🔍 SEARCH BAR
//            TextField("Search by title or company...", text: $searchText)
//                .padding(10)
//                .background(Color(.systemGray6))
//                .cornerRadius(8)
//                .padding(.horizontal)
//
//            // 🎛 FILTERS
//            HStack {
//                filterPicker("Company", selection: $selectedCompany, options: companies)
//                filterPicker("Semester", selection: $selectedSemester, options: semesters)
//                filterPicker("CGPA", selection: $selectedCGPA, options: cgpaOptions)
//            }
//            .padding(.horizontal)
//
//            if isLoading {
//                ProgressView("Loading Pending Internships...")
//            } else {
//                List(filteredList) { item in
//                    VStack(alignment: .leading) {
//                        // Card Content (Only information displayed, no click functionality for entire card)
//                        HStack {
//                            AsyncImage(url: URL(string: "\(apiBase)\(item.CompanyLogo ?? "")")) { img in
//                                img.resizable().scaledToFill()
//                            } placeholder: {
//                                Color.gray.opacity(0.3)
//                            }
//                            .frame(width: 50, height: 50)
//                            .clipShape(RoundedRectangle(cornerRadius: 8))
//
//                            VStack(alignment: .leading, spacing: 8) {
//                                Text(item.jobintern_title)
//                                    .font(.headline)
//                                    .padding(.top, 8)
//
//                                Text("Company: \(item.CompanyName ?? "")")
//                                    .font(.subheadline)
//                                    .foregroundColor(.gray)
//
//                                Text("Required Skills: \(item.Skills?.map { $0.skill_name }.joined(separator: ", ") ?? "N/A")")
//                                    .font(.subheadline)
//                                    .foregroundColor(.gray)
//
//                                Text("Course Requirements: \(item.CourseRequirements?.map { $0.Course_No ?? "N/A" }.joined(separator: ", ") ?? "N/A")")
//                                    .font(.subheadline)
//                                    .foregroundColor(.gray)
//                            }
//
//                            Spacer()
//                        }
//                        .padding()
//                        .background(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.gray.opacity(0.1)))
//                        .padding(.vertical, 5)
//
//                        // Action Buttons (Approve and Reject buttons are clickable)
//                        HStack {
//                            Button(action: {
//                                approveInternship(id: item.jobintern_id)
//                            }) {
//                                HStack {
//                                    Image(systemName: "checkmark.circle.fill")
//                                    Text("Approve")
//                                }
//                                .foregroundColor(.white)
//                                .padding()
//                                .background(Color.green)
//                                .cornerRadius(8)
//                            }
//
//                            Button(action: {
//                                rejectInternship(id: item.jobintern_id)
//                            }) {
//                                HStack {
//                                    Image(systemName: "xmark.circle.fill")
//                                    Text("Reject")
//                                }
//                                .foregroundColor(.white)
//                                .padding()
//                                .background(Color.red)
//                                .cornerRadius(8)
//                            }
//                        }
//                        .padding(.top, 8)
//                    }
//                    .background(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.1)))
//                }
//            }
//        }
//        .navigationTitle("Pending Approvals")
//        .onAppear { fetchPending() }
//        .onChange(of: searchText) { _ in applyFilters() }
//        .onChange(of: selectedCompany) { _ in applyFilters() }
//        .onChange(of: selectedSemester) { _ in applyFilters() }
//        .onChange(of: selectedCGPA) { _ in applyFilters() }
//    }
//
//    // MARK: - Filter Picker Builder
//    func filterPicker(_ title: String, selection: Binding<String>, options: [String]) -> some View {
//        Menu {
//            ForEach(options, id: \.self) { opt in
//                Button(opt) { selection.wrappedValue = opt }
//            }
//        } label: {
//            Text(title)
//                .padding(6)
//                .frame(maxWidth: .infinity)
//                .background(Color.blue.opacity(0.15))
//                .cornerRadius(8)
//        }
//    }
//
//    // MARK: - Fetch Data
//    func fetchPending() {
//        guard let url = URL(string: "\(apiBase)/api/AD/pending-internships") else { return }
//
//        URLSession.shared.dataTask(with: url) { data, _, _ in
//            if let data = data,
//               let decoded = try? JSONDecoder().decode([ADInternshipModel].self, from: data) {
//
//                DispatchQueue.main.async {
//                    originalList = decoded
//                    filteredList = decoded
//
//                    companies = ["All"] + Array(Set(decoded.compactMap { $0.CompanyName })).sorted()
//                    isLoading = false
//                }
//            }
//        }.resume()
//    }
//
//    // MARK: - Filter Logic
//    func applyFilters() {
//        filteredList = originalList.filter { internship in
//
//            // search
//            if !searchText.isEmpty &&
//                !internship.jobintern_title.localizedCaseInsensitiveContains(searchText) &&
//                !(internship.CompanyName ?? "").localizedCaseInsensitiveContains(searchText) {
//                return false
//            }
//
//            // company filter
//            if selectedCompany != "All" && internship.CompanyName != selectedCompany {
//                return false
//            }
//
//            // semester filter
//            if selectedSemester != "All",
//               String(internship.Required_Semester ?? 0) != selectedSemester {
//                return false
//            }
//
//            // CGPA filter
//            if selectedCGPA != "All",
//               (internship.min_cgpa ?? 0) < Double(selectedCGPA)! {
//                return false
//            }
//
//            return true
//        }
//    }
//
//    // MARK: - Approve Internship
//    func approveInternship(id: Int) {
//        guard let url = URL(string: "\(apiBase)/api/AD/approve/\(id)") else { return }
//
//        let request = ApproveRequest(ad_id: 10)  // Example AD ID for now, should be dynamic
//
//        var urlRequest = URLRequest(url: url)
//        urlRequest.httpMethod = "POST"
//        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
//        urlRequest.httpBody = try? JSONEncoder().encode(request)
//
//        URLSession.shared.dataTask(with: urlRequest) { data, response, error in
//            if let error = error {
//                print("Error approving internship: \(error.localizedDescription)")
//                return
//            }
//
//            // Handle response, for example:
//            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
//                DispatchQueue.main.async {
//                    fetchPending()  // Refresh the list
//                }
//            }
//        }.resume()
//    }
//
//    // MARK: - Reject Internship
//    func rejectInternship(id: Int) {
//        guard let url = URL(string: "\(apiBase)/api/AD/reject/\(id)") else { return }
//
//        var urlRequest = URLRequest(url: url)
//        urlRequest.httpMethod = "POST"
//        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
//
//        let body: [String: String] = ["rejection_reason": "Not suitable for our criteria"]
//        urlRequest.httpBody = try? JSONSerialization.data(withJSONObject: body, options: [])
//
//        URLSession.shared.dataTask(with: urlRequest) { data, response, error in
//            if let error = error {
//                print("Error rejecting internship: \(error.localizedDescription)")
//                return
//            }
//
//            // Handle response, for example:
//            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
//                DispatchQueue.main.async {
//                    fetchPending()  // Refresh the list
//                }
//            }
//        }.resume()
//    }
//}
//
//struct PendingInternshipsView_Previews: PreviewProvider {
//    static var previews: some View {
//        PendingInternshipsView()
//    }
//}
//
//import SwiftUI
//
//struct PendingInternshipsView: View {
//
//    @State private var originalList: [ADInternshipModel] = []
//    @State private var filteredList: [ADInternshipModel] = []
//
//    @State private var searchText = ""
//    @State private var selectedCompany: String = "All"
//    @State private var selectedSemester: String = "All"
//    @State private var selectedCGPA: String = "All"
//
//    @State private var companies: [String] = ["All"]
//    @State private var semesters = ["All", "5", "6", "7", "8", "9", "10"]
//    @State private var cgpaOptions = ["All", "2.0", "2.5", "3.0", "3.5"]
//
//    @State private var isLoading = true
//    @State private var showingActionSheet = false
//    @State private var selectedInternshipId: Int?
//
//    // Use a dictionary to track approval status for each internship
//    @State private var approvalStatus: [Int: String] = [:]
//
//    let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
//    @Environment(\.dismiss) private var dismiss
//
//    var body: some View {
//        VStack(spacing: 0) {
//            // Header
//            HStack {
//                Button {
//                    dismiss()
//                } label: {
//                    Image(systemName: "chevron.left")
//                        .font(.system(size: 18, weight: .medium))
//                        .foregroundColor(.black)
//                }
//
//                Spacer()
//
//                Text("Pending Approvals")
//                    .font(.system(size: 18, weight: .semibold))
//                    .foregroundColor(.black)
//
//                Spacer()
//
//                // Invisible spacer for balance
//                Image(systemName: "chevron.left")
//                    .font(.system(size: 18))
//                    .foregroundColor(.clear)
//            }
//            .padding(.horizontal, 16)
//            .padding(.vertical, 12)
//            .background(Color.white)
//            .shadow(color: Color.black.opacity(0.05), radius: 2, y: 1)
//
//            // Search Bar
//            HStack {
//                Image(systemName: "magnifyingglass")
//                    .foregroundColor(.gray)
//                    .padding(.leading, 12)
//
//                TextField("Search by title or company...", text: $searchText)
//                    .font(.system(size: 16))
//                    .padding(.vertical, 12)
//
//                if !searchText.isEmpty {
//                    Button {
//                        searchText = ""
//                    } label: {
//                        Image(systemName: "xmark.circle.fill")
//                            .foregroundColor(.gray)
//                            .padding(.trailing, 8)
//                    }
//                }
//            }
//            .background(Color(.systemGray6))
//            .cornerRadius(10)
//            .padding(.horizontal, 16)
//            .padding(.vertical, 12)
//
//            if isLoading {
//                Spacer()
//                ProgressView("Loading Pending Internships...")
//                    .font(.system(size: 14))
//                    .foregroundColor(.gray)
//                Spacer()
//            } else if filteredList.isEmpty {
//                Spacer()
//                VStack(spacing: 12) {
//                    Image(systemName: "doc.text.magnifyingglass")
//                        .font(.system(size: 50))
//                        .foregroundColor(.gray)
//                    Text("No pending internships found")
//                        .font(.system(size: 16, weight: .medium))
//                        .foregroundColor(.gray)
//                }
//                Spacer()
//            } else {
//                ScrollView {
//                    LazyVStack(spacing: 16) {
//                        ForEach(filteredList) { item in
//                            internshipCard(item)
//                        }
//                    }
//                    .padding(.horizontal, 16)
//                    .padding(.vertical, 8)
//                }
//            }
//        }
//        .background(Color(white: 0.97).ignoresSafeArea())
//        .onAppear { fetchPending() }
//        .onChange(of: searchText) { _ in applyFilters() }
//        .onChange(of: selectedCompany) { _ in applyFilters() }
//        .onChange(of: selectedSemester) { _ in applyFilters() }
//        .onChange(of: selectedCGPA) { _ in applyFilters() }
//        .actionSheet(isPresented: $showingActionSheet) {
//            ActionSheet(
//                title: Text("Reject Internship"),
//                message: Text("Are you sure you want to reject this internship?"),
//                buttons: [
//                    .destructive(Text("Reject")) {
//                        if let id = selectedInternshipId {
//                            rejectInternship(id: id)
//                        }
//                    },
//                    .cancel(Text("Cancel"))
//                ]
//            )
//        }
//    }
//
//    // MARK: - Internship Card
//    private func internshipCard(_ item: ADInternshipModel) -> some View {
//        VStack(alignment: .leading, spacing: 0) {
//            // Main Content
//            VStack(alignment: .leading, spacing: 12) {
//                // Title
//                Text(item.jobintern_title)
//                    .font(.system(size: 18, weight: .semibold))
//                    .foregroundColor(.black)
//                    .lineLimit(2)
//
//                // Company Info
//                HStack(alignment: .top, spacing: 12) {
//                    // Company Logo
//                    if let logoPath = item.CompanyLogo, !logoPath.isEmpty {
//                        AsyncImage(url: URL(string: "\(apiBase)\(logoPath)")) { phase in
//                            switch phase {
//                            case .empty:
//                                Rectangle()
//                                    .fill(Color.gray.opacity(0.3))
//                                    .frame(width: 50, height: 50)
//                                    .cornerRadius(8)
//                            case .success(let image):
//                                image
//                                    .resizable()
//                                    .scaledToFill()
//                                    .frame(width: 50, height: 50)
//                                    .cornerRadius(8)
//                            case .failure:
//                                Rectangle()
//                                    .fill(Color.gray.opacity(0.3))
//                                    .frame(width: 50, height: 50)
//                                    .overlay(
//                                        Image(systemName: "building.2")
//                                            .foregroundColor(.gray)
//                                    )
//                                    .cornerRadius(8)
//                            @unknown default:
//                                EmptyView()
//                            }
//                        }
//                    } else {
//                        Rectangle()
//                            .fill(Color.gray.opacity(0.3))
//                            .frame(width: 50, height: 50)
//                            .overlay(
//                                Image(systemName: "building.2")
//                                    .foregroundColor(.gray)
//                            )
//                            .cornerRadius(8)
//                    }
//
//                    VStack(alignment: .leading, spacing: 8) {
//                        // Company Name
//                        HStack {
//                            Text("Company:")
//                                .font(.system(size: 14, weight: .medium))
//                                .foregroundColor(.black)
//                            Text(item.CompanyName ?? "N/A")
//                                .font(.system(size: 14))
//                                .foregroundColor(.gray)
//                            Spacer()
//                        }
//
//                        // Required Skills
//                        if let skills = item.Skills, !skills.isEmpty {
//                            HStack(alignment: .top) {
//                                Text("Required Skills:")
//                                    .font(.system(size: 14, weight: .medium))
//                                    .foregroundColor(.black)
//                                Text(skills.map { $0.skill_name }.joined(separator: ", "))
//                                    .font(.system(size: 14))
//                                    .foregroundColor(.gray)
//                                    .lineLimit(2)
//                                Spacer()
//                            }
//                        }
//
//                        // Course Requirements
//                        if let courses = item.CourseRequirements, !courses.isEmpty {
//                            HStack(alignment: .top) {
//                                Text("Course Requirements:")
//                                    .font(.system(size: 14, weight: .medium))
//                                    .foregroundColor(.black)
//                                Text(courses.compactMap { $0.Course_No }.joined(separator: ", "))
//                                    .font(.system(size: 14))
//                                    .foregroundColor(.gray)
//                                    .lineLimit(2)
//                                Spacer()
//                            }
//                        }
//                    }
//                }
//            }
//            .padding(16)
//
//            // Divider
//            Rectangle()
//                .fill(Color.gray.opacity(0.2))
//                .frame(height: 1)
//
//            // Action Buttons
//            HStack(spacing: 12) {
//                Spacer()
//
//                // Check if this item is approved (either from API or local state)
//                let isApproved = item.approval_status?.lowercased() == "approved" || approvalStatus[item.jobintern_id] == "approved"
//
//                if isApproved {
//                    // Show only Approved button if already approved
//                    HStack(spacing: 6) {
//                        Image(systemName: "checkmark.circle.fill")
//                            .font(.system(size: 16))
//                        Text("Approved")
//                            .font(.system(size: 14, weight: .semibold))
//                    }
//                    .foregroundColor(.white)
//                    .padding(.horizontal, 20)
//                    .padding(.vertical, 10)
//                    .background(Color.green)
//                    .cornerRadius(8)
//                } else {
//                    // Show both Approve and Reject buttons if pending
//                    // Approve Button
//                    Button(action: {
//                        approveInternship(id: item.jobintern_id)
//                    }) {
//                        HStack(spacing: 6) {
//                            Image(systemName: "checkmark.circle.fill")
//                                .font(.system(size: 16))
//                            Text("Approve")
//                                .font(.system(size: 14, weight: .semibold))
//                        }
//                        .foregroundColor(.white)
//                        .padding(.horizontal, 20)
//                        .padding(.vertical, 10)
//                        .background(Color.green)
//                        .cornerRadius(8)
//                    }
//
//                    // Reject Button
//                    Button(action: {
//                        selectedInternshipId = item.jobintern_id
//                        showingActionSheet = true
//                    }) {
//                        HStack(spacing: 6) {
//                            Image(systemName: "xmark.circle.fill")
//                                .font(.system(size: 16))
//                            Text("Reject")
//                                .font(.system(size: 14, weight: .semibold))
//                        }
//                        .foregroundColor(.white)
//                        .padding(.horizontal, 20)
//                        .padding(.vertical, 10)
//                        .background(Color.red)
//                        .cornerRadius(8)
//                    }
//                }
//
//                Spacer()
//            }
//            .padding(16)
//        }
//        .background(Color.white)
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.1), radius: 3, x: 0, y: 1)
//    }
//
//    // MARK: - Filter Logic
//    func applyFilters() {
//        filteredList = originalList.filter { internship in
//
//            // Search filter
//            if !searchText.isEmpty {
//                let searchLower = searchText.lowercased()
//                let titleMatch = internship.jobintern_title.lowercased().contains(searchLower)
//                let companyMatch = (internship.CompanyName ?? "").lowercased().contains(searchLower)
//
//                if !titleMatch && !companyMatch {
//                    return false
//                }
//            }
//
//            // Company filter
//            if selectedCompany != "All" && internship.CompanyName != selectedCompany {
//                return false
//            }
//
//            // Semester filter
//            if selectedSemester != "All",
//               let requiredSemester = internship.Required_Semester,
//               String(requiredSemester) != selectedSemester {
//                return false
//            }
//
//            // CGPA filter
//            if selectedCGPA != "All",
//               let minCGPA = internship.min_cgpa,
//               let filterCGPA = Double(selectedCGPA),
//               minCGPA < filterCGPA {
//                return false
//            }
//
//            return true
//        }
//    }
//
//    // MARK: - Fetch Data
//    func fetchPending() {
//        guard let url = URL(string: "\(apiBase)/api/AD/pending-internships") else { return }
//
//        URLSession.shared.dataTask(with: url) { data, response, error in
//            DispatchQueue.main.async {
//                self.isLoading = false
//
//                if let error = error {
//                    print("Error fetching pending internships: \(error.localizedDescription)")
//                    return
//                }
//
//                guard let data = data else {
//                    print("No data received")
//                    return
//                }
//
//                do {
//                    let decoded = try JSONDecoder().decode([ADInternshipModel].self, from: data)
//                    self.originalList = decoded
//                    self.filteredList = decoded
//
//                    // Extract unique company names
//                    let uniqueCompanies = Set(decoded.compactMap { $0.CompanyName })
//                    self.companies = ["All"] + Array(uniqueCompanies).sorted()
//
//                    // Initialize approval status from API data
//                    for item in decoded {
//                        if let status = item.approval_status?.lowercased(), status == "approved" {
//                            self.approvalStatus[item.jobintern_id] = "approved"
//                        }
//                    }
//
//                    print("Fetched \(decoded.count) internships. Approved IDs: \(self.approvalStatus.keys)")
//
//                } catch {
//                    print("Error decoding JSON: \(error)")
//                    // Print the raw response for debugging
//                    if let responseString = String(data: data, encoding: .utf8) {
//                        print("Raw response: \(responseString)")
//                    }
//                }
//            }
//        }.resume()
//    }
//
//    // MARK: - Approve Internship
//    func approveInternship(id: Int) {
//        print("=== APPROVING INTERNSHIP ID: \(id) ===")
//
//        struct ApproveRequest: Codable {
//            let ad_id: Int
//        }
//
//        guard let url = URL(string: "\(apiBase)/api/AD/approve/\(id)") else {
//            print("❌ Invalid URL")
//            return
//        }
//
//        let body = ApproveRequest(ad_id: 10)
//
//        var request = URLRequest(url: url)
//        request.httpMethod = "POST"
//        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
//
//        do {
//            let jsonData = try JSONEncoder().encode(body)
//            request.httpBody = jsonData
//        } catch {
//            print("❌ JSON ENCODE ERROR:", error)
//            return
//        }
//
//        URLSession.shared.dataTask(with: request) { data, response, error in
//            DispatchQueue.main.async {
//
//                if let error = error {
//                    print("❌ Network error:", error.localizedDescription)
//                    return
//                }
//
//                guard let http = response as? HTTPURLResponse else {
//                    print("❌ No HTTP response")
//                    return
//                }
//
//                print("STATUS:", http.statusCode)
//
//                if http.statusCode == 200 {
//                    print("✅ Approved Successfully!")
//
//                    // update UI
//                    self.approvalStatus[id] = "approved"
//
//                    // reload API from server
//                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
//                        self.fetchPending()
//                    }
//
//                } else {
//                    print("❌ Server rejected approval.")
//                    if let data = data, let str = String(data: data, encoding: .utf8) {
//                        print("Response Body:", str)
//                    }
//                }
//            }
//        }.resume()
//    }
//
//
//
//    // MARK: - Reject Internship
//    func rejectInternship(id: Int) {
//        print("Rejecting internship with ID: \(id)")
//
//        guard let url = URL(string: "\(apiBase)/api/AD/reject/\(id)") else {
//            print("Invalid URL for rejection")
//            return
//        }
//
//        var urlRequest = URLRequest(url: url)
//        urlRequest.httpMethod = "POST"
//        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
//
//        let body: [String: String] = ["rejection_reason": "Not suitable for our criteria"]
//
//        do {
//            urlRequest.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])
//        } catch {
//            print("Error encoding rejection request: \(error)")
//            return
//        }
//
//        URLSession.shared.dataTask(with: urlRequest) { data, response, error in
//            DispatchQueue.main.async {
//                if let error = error {
//                    print("Error rejecting internship: \(error.localizedDescription)")
//                    return
//                }
//
//                if let httpResponse = response as? HTTPURLResponse {
//                    if httpResponse.statusCode == 200 {
//                        // Remove the rejected item from the list
//                        self.originalList.removeAll { $0.jobintern_id == id }
//                        self.filteredList.removeAll { $0.jobintern_id == id }
//                        // Also remove from approval status
//                        self.approvalStatus.removeValue(forKey: id)
//                        print("Successfully rejected internship \(id)")
//                    } else {
//                        print("Rejection failed with status code: \(httpResponse.statusCode)")
//                    }
//                }
//            }
//        }.resume()
//    }
//}
//
//
////// MARK: - Supporting Model for Approve Request
////struct ApproveRequest: Codable {
////    let ad_id: Int
////}
//
//struct PendingInternshipsView_Previews: PreviewProvider {
//    static var previews: some View {
//        PendingInternshipsView()
//    }
//}
import SwiftUI

struct PendingInternshipsView: View {
    
    @State private var originalList: [ADInternshipModel] = []
    @State private var filteredList: [ADInternshipModel] = []
    
    @State private var searchText = ""
    @State private var selectedCompany: String = "All"
    @State private var selectedSemester: String = "All"
    @State private var selectedCGPA: String = "All"
    
    @State private var companies: [String] = ["All"]
    @State private var semesters = ["All", "5", "6", "7", "8", "9", "10"]
    @State private var cgpaOptions = ["All", "2.0", "2.5", "3.0", "3.5"]
    
    @State private var isLoading = true
    @State private var showingActionSheet = false
    @State private var selectedInternshipId: Int?
    
    // Dictionary to track approval status for each internship
    @State private var approvalStatus: [Int: String] = [:]
    
    let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
    @Environment(\.dismiss) private var dismiss
    
    // Add ad_id property - you should pass this from the parent view
    // or fetch it from UserDefaults/Keychain
    var adId: Int // Make this a parameter
    
    // Initialize with ad_id
    init(adId: Int) {
        self.adId = adId
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerView
            
            // Search Bar
            searchBar
            
            if isLoading {
                Spacer()
                ProgressView("Loading Pending Internships...")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                Spacer()
            } else if filteredList.isEmpty {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                    Text("No pending internships found")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.gray)
                }
                Spacer()
            } else {
                internshipListView
            }
        }
        .background(Color(white: 0.97).ignoresSafeArea())
        .onAppear { fetchPending() }
        .onChange(of: searchText) { _ in applyFilters() }
        .onChange(of: selectedCompany) { _ in applyFilters() }
        .onChange(of: selectedSemester) { _ in applyFilters() }
        .onChange(of: selectedCGPA) { _ in applyFilters() }
        .actionSheet(isPresented: $showingActionSheet) {
            ActionSheet(
                title: Text("Reject Internship"),
                message: Text("Are you sure you want to reject this internship?"),
                buttons: [
                    .destructive(Text("Reject")) {
                        if let id = selectedInternshipId {
                            rejectInternship(id: id)
                        }
                    },
                    .cancel(Text("Cancel"))
                ]
            )
        }
    }
    
    // MARK: - Header View
    var headerView: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.black)
            }
            
            Spacer()
            
            Text("Pending Approvals")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.black)
            
            Spacer()
            
            // Invisible spacer for balance
            Image(systemName: "chevron.left")
                .font(.system(size: 18))
                .foregroundColor(.clear)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white)
        .shadow(color: Color.black.opacity(0.05), radius: 2, y: 1)
    }
    
    // MARK: - Search Bar
    var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
                .padding(.leading, 12)
            
            TextField("Search by title or company...", text: $searchText)
                .font(.system(size: 16))
                .padding(.vertical, 12)
            
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                        .padding(.trailing, 8)
                }
            }
        }
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
    
    // MARK: - Internship List View
    var internshipListView: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(filteredList) { item in
                    internshipCard(item)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }
    
    // MARK: - Internship Card
    private func internshipCard(_ item: ADInternshipModel) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 12) {
                Text(item.jobintern_title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.black)
                    .lineLimit(2)
                
                HStack(alignment: .top, spacing: 12) {
                    companyLogoView(item)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        companyNameView(item)
                        requiredSkillsView(item)
                        courseRequirementsView(item)
                    }
                }
            }
            .padding(16)
            
            Divider()
            
            actionButtonsView(item)
        }
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 3, x: 0, y: 1)
    }
    
    private func companyLogoView(_ item: ADInternshipModel) -> some View {
        Group {
            if let logoPath = item.CompanyLogo, !logoPath.isEmpty {
                AsyncImage(url: URL(string: "\(apiBase)\(logoPath)")) { phase in
                    switch phase {
                    case .empty:
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 50, height: 50)
                            .cornerRadius(8)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 50, height: 50)
                            .cornerRadius(8)
                    case .failure:
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 50, height: 50)
                            .overlay(
                                Image(systemName: "building.2")
                                    .foregroundColor(.gray)
                            )
                            .cornerRadius(8)
                    @unknown default:
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 50, height: 50)
                            .cornerRadius(8)
                    }
                }
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: "building.2")
                            .foregroundColor(.gray)
                    )
                    .cornerRadius(8)
            }
        }
    }
    
    private func companyNameView(_ item: ADInternshipModel) -> some View {
        HStack {
            Text("Company:")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.black)
            Text(item.CompanyName ?? "N/A")
                .font(.system(size: 14))
                .foregroundColor(.gray)
            Spacer()
        }
    }
    
    private func requiredSkillsView(_ item: ADInternshipModel) -> some View {
        Group {
            if let skills = item.Skills, !skills.isEmpty {
                HStack {
                    Text("Required Skills:")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.black)
                    Text(skills.map { $0.skill_name }.joined(separator: ", "))
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .lineLimit(2)
                    Spacer()
                }
            } else {
                EmptyView()
            }
        }
    }
    
    private func courseRequirementsView(_ item: ADInternshipModel) -> some View {
        Group {
            if let courses = item.CourseRequirements, !courses.isEmpty {
                HStack {
                    Text("Course Requirements:")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.black)
                    Text(courses.compactMap { $0.Course_No }.joined(separator: ", "))
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .lineLimit(2)
                    Spacer()
                }
            } else {
                EmptyView()
            }
        }
    }
    
    private func actionButtonsView(_ item: ADInternshipModel) -> some View {
        HStack(spacing: 12) {
            Spacer()
            
            let isApproved = item.approval_status?.lowercased() == "approved" || approvalStatus[item.jobintern_id] == "approved"
            let isProcessing = approvalStatus[item.jobintern_id] == "processing"
            
            if isApproved {
                approvedButton
            } else if isProcessing {
                processingButton
            } else {
                HStack(spacing: 12) {
                    approveButton(item)
                    rejectButton(item)
                }
            }
            
            Spacer()
        }
        .padding(16)
    }
    
    private var approvedButton: some View {
        HStack(spacing: 6) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 16))
            Text("Approved")
                .font(.system(size: 14, weight: .semibold))
        }
        .foregroundColor(.white)
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(Color.green)
        .cornerRadius(8)
    }
    
    private var processingButton: some View {
        HStack(spacing: 6) {
            ProgressView()
                .scaleEffect(0.8)
                .tint(.white)
            Text("Processing...")
                .font(.system(size: 14, weight: .semibold))
        }
        .foregroundColor(.white)
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(Color.orange)
        .cornerRadius(8)
        .disabled(true)
    }
    
    private func approveButton(_ item: ADInternshipModel) -> some View {
        Button(action: {
            approveInternship(id: item.jobintern_id)
        }) {
            HStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 16))
                Text("Approve")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(Color.green)
            .cornerRadius(8)
        }
    }
    
    private func rejectButton(_ item: ADInternshipModel) -> some View {
        Button(action: {
            selectedInternshipId = item.jobintern_id
            showingActionSheet = true
        }) {
            HStack(spacing: 6) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 16))
                Text("Reject")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(Color.red)
            .cornerRadius(8)
        }
    }
    
    // MARK: - Filter Logic
    func applyFilters() {
        filteredList = originalList.filter { internship in
            
            if !searchText.isEmpty {
                let searchLower = searchText.lowercased()
                let titleMatch = internship.jobintern_title.lowercased().contains(searchLower)
                let companyMatch = (internship.CompanyName ?? "").lowercased().contains(searchLower)
                
                if !titleMatch && !companyMatch {
                    return false
                }
            }
            
            if selectedCompany != "All" && internship.CompanyName != selectedCompany {
                return false
            }
            
            if selectedSemester != "All",
               let requiredSemester = internship.Required_Semester,
               String(requiredSemester) != selectedSemester {
                return false
            }
            
            if selectedCGPA != "All",
               let minCGPA = internship.min_cgpa,
               let filterCGPA = Double(selectedCGPA),
               minCGPA < filterCGPA {
                return false
            }
            
            return true
        }
    }
    
    // MARK: - Fetch Data
    func fetchPending() {
        guard let url = URL(string: "\(apiBase)/api/AD/pending-internships") else { return }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                self.isLoading = false
                
                if let error = error {
                    print("Error fetching pending internships: \(error.localizedDescription)")
                    return
                }
                
                guard let data = data else {
                    print("No data received")
                    return
                }
                
                do {
                    let decoded = try JSONDecoder().decode([ADInternshipModel].self, from: data)
                    self.originalList = decoded
                    self.filteredList = decoded
                    
                    // Extract unique company names
                    let uniqueCompanies = Set(decoded.compactMap { $0.CompanyName })
                    self.companies = ["All"] + Array(uniqueCompanies).sorted()
                    
                    // Initialize approval status from API data
                    for item in decoded {
                        if let status = item.approval_status?.lowercased(), status == "approved" {
                            self.approvalStatus[item.jobintern_id] = "approved"
                        }
                    }
                    
                } catch {
                    print("Error decoding JSON: \(error)")
                }
            }
        }.resume()
    }
    
    // MARK: - Approve Internship
    func approveInternship(id: Int) {
        struct ApproveRequest: Codable {
            let ad_id: Int
        }

        // Use the adId from the property
        let body = ApproveRequest(ad_id: adId)

        guard let url = URL(string: "\(apiBase)/api/AD/approve/\(id)") else {
            print("❌ Invalid URL")
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        do {
            let jsonData = try JSONEncoder().encode(body)
            request.httpBody = jsonData
            print("📤 Sending approval request for internship ID: \(id) with AD ID: \(adId)")
            print("📤 Request body: \(String(data: jsonData, encoding: .utf8) ?? "Unable to decode")")
        } catch {
            print("❌ JSON ENCODE ERROR:", error)
            return
        }

        // Show loading state for this specific item
        DispatchQueue.main.async {
            self.approvalStatus[id] = "processing"
        }

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("❌ Network error:", error.localizedDescription)
                    self.approvalStatus.removeValue(forKey: id)
                    return
                }

                guard let http = response as? HTTPURLResponse else {
                    print("❌ No HTTP response")
                    self.approvalStatus.removeValue(forKey: id)
                    return
                }

                print("📥 STATUS:", http.statusCode)
                
                // Print response headers
                if let headers = http.allHeaderFields as? [String: Any] {
                    print("📥 Response Headers:", headers)
                }

                if let data = data {
                    let responseString = String(data: data, encoding: .utf8) ?? "Unable to decode"
                    print("📥 Response Body:", responseString)
                }

                if http.statusCode == 200 {
                    print("✅ Approved Successfully!")
                    // Remove from lists immediately
                    self.originalList.removeAll { $0.jobintern_id == id }
                    self.filteredList.removeAll { $0.jobintern_id == id }
                    self.approvalStatus.removeValue(forKey: id)
                } else {
                    print("❌ Server rejected approval. Status: \(http.statusCode)")
                    self.approvalStatus.removeValue(forKey: id)
                    // Refresh to get current state
                    self.fetchPending()
                }
            }
        }.resume()
    }
    
    // MARK: - Reject Internship
    func rejectInternship(id: Int) {
        guard let url = URL(string: "\(apiBase)/api/AD/reject/\(id)") else {
            print("Invalid URL for rejection")
            return
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: String] = ["rejection_reason": "Not suitable for our criteria"]
        
        do {
            urlRequest.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])
        } catch {
            print("Error encoding rejection request: \(error)")
            return
        }
        
        // Show loading state for this specific item
        DispatchQueue.main.async {
            self.approvalStatus[id] = "processing"
        }
        
        URLSession.shared.dataTask(with: urlRequest) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Error rejecting internship: \(error.localizedDescription)")
                    self.approvalStatus.removeValue(forKey: id)
                    return
                }
                
                if let httpResponse = response as? HTTPURLResponse {
                    if httpResponse.statusCode == 200 {
                        self.originalList.removeAll { $0.jobintern_id == id }
                        self.filteredList.removeAll { $0.jobintern_id == id }
                        self.approvalStatus.removeValue(forKey: id)
                        print("Successfully rejected internship \(id)")
                    } else {
                        print("Rejection failed with status code: \(httpResponse.statusCode)")
                        self.approvalStatus.removeValue(forKey: id)
                        // Refresh to get current state
                        self.fetchPending()
                    }
                }
            }
        }.resume()
    }
}
