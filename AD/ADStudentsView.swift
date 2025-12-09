//import SwiftUI
//
//// MARK: - Models
//struct EligibleStudent: Identifiable, Codable {
//    let id = UUID()
//    let regNo: String
//    let fullName: String
//    let semesterNumber: Int
//    let cgpa: Double?
//    let program: String?
//    let department: String?
//
//    enum CodingKeys: String, CodingKey {
//        case regNo = "RegNo"
//        case fullName = "FullName"
//        case semesterNumber = "SemesterNumber"
//        case cgpa = "CGPA"
//        case program = "Program"
//        case department = "Department"
//    }
//}
//
//struct StudentsAPIResponse: Codable {
//    let message: String
//    let status: String
//    let data: [EligibleStudent]
//}
//
//struct ErrorMessage: Codable {
//    let message: String
//    let status: String
//    let error: String?
//}
//
//// MARK: - Main View
//struct ADStudentsView: View {
//    let apiBase: String
//
//    @State private var eligibleStudents: [EligibleStudent] = []
//    @State private var filteredStudents: [EligibleStudent] = []
//    @State private var isLoading = false
//    @State private var showingStudentsSheet = false
//    @State private var error: String?
//
//    // Search and Filter states
//    @State private var searchText = ""
//    @State private var selectedSemester = "All"
//    @State private var selectedCGPA = "All"
//    @State private var semesters = ["All", "5", "6", "7", "8", "9", "10"]
//    @State private var cgpaOptions = ["All", "2.0", "2.5", "3.0", "3.5", "4.0"]
//
//    var body: some View {
//        VStack(spacing: 0) {
//            // Search and Filter Bar
//            VStack(spacing: 12) {
//                // Search Bar
//                HStack {
//                    Image(systemName: "magnifyingglass")
//                        .foregroundColor(.gray)
//                        .padding(.leading, 12)
//
//                    TextField("Search by name or reg no...", text: $searchText)
//                        .font(.system(size: 16))
//                        .padding(.vertical, 12)
//                        .autocapitalization(.none)
//                        .disableAutocorrection(true)
//
//                    if !searchText.isEmpty {
//                        Button {
//                            searchText = ""
//                        } label: {
//                            Image(systemName: "xmark.circle.fill")
//                                .foregroundColor(.gray)
//                                .padding(.trailing, 8)
//                        }
//                    }
//                }
//                .background(Color(.systemGray6))
//                .cornerRadius(10)
//
//                // Filter Options
//                HStack(spacing: 12) {
//                    // Semester Filter
//                    VStack(alignment: .leading, spacing: 4) {
//                        Text("Semester")
//                            .font(.system(size: 12, weight: .medium))
//                            .foregroundColor(.gray)
//
//                        Picker("Semester", selection: $selectedSemester) {
//                            ForEach(semesters, id: \.self) { semester in
//                                Text("Sem \(semester)")
//                                    .tag(semester)
//                            }
//                        }
//                        .pickerStyle(.menu)
//                        .frame(maxWidth: .infinity)
//                        .padding(.horizontal, 12)
//                        .padding(.vertical, 8)
//                        .background(Color(.systemGray6))
//                        .cornerRadius(8)
//                    }
//
//                    // CGPA Filter
//                    VStack(alignment: .leading, spacing: 4) {
//                        Text("Min CGPA")
//                            .font(.system(size: 12, weight: .medium))
//                            .foregroundColor(.gray)
//
//                        Picker("CGPA", selection: $selectedCGPA) {
//                            ForEach(cgpaOptions, id: \.self) { cgpa in
//                                Text(cgpa == "All" ? "All" : "≥ \(cgpa)")
//                                    .tag(cgpa)
//                            }
//                        }
//                        .pickerStyle(.menu)
//                        .frame(maxWidth: .infinity)
//                        .padding(.horizontal, 12)
//                        .padding(.vertical, 8)
//                        .background(Color(.systemGray6))
//                        .cornerRadius(8)
//                    }
//                }
//            }
//            .padding(.horizontal, 16)
//            .padding(.top, 16)
//            .padding(.bottom, 12)
//
//            // View All Button
//            Button(action: {
//                showingStudentsSheet = true
//            }) {
//                HStack(spacing: 8) {
//                    Image(systemName: "list.bullet")
//                        .font(.system(size: 16))
//                    Text("View All Students")
//                        .font(.system(size: 15, weight: .medium))
//                    Spacer()
//                    Text("\(filteredStudents.count)")
//                        .font(.system(size: 14, weight: .semibold))
//                        .foregroundColor(.white)
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 4)
//                        .background(Color.blue)
//                        .cornerRadius(12)
//                }
//                .foregroundColor(.white)
//                .padding(.horizontal, 16)
//                .padding(.vertical, 12)
//                .background(Color.green)
//                .cornerRadius(8)
//            }
//            .padding(.horizontal, 16)
//            .padding(.bottom, 16)
//            .disabled(eligibleStudents.isEmpty)
//            .opacity(eligibleStudents.isEmpty ? 0.6 : 1)
//
//            if isLoading {
//                Spacer()
//                VStack(spacing: 16) {
//                    ProgressView()
//                        .scaleEffect(1.5)
//
//                    VStack(spacing: 8) {
//                        Text("Loading Students...")
//                            .font(.system(size: 16, weight: .medium))
//                            .foregroundColor(.gray)
//
//                        Text("Fetching data from database\nThis may take a moment")
//                            .font(.system(size: 14))
//                            .foregroundColor(.gray.opacity(0.7))
//                            .multilineTextAlignment(.center)
//                            .lineLimit(2)
//                    }
//                }
//                Spacer()
//            } else if let error = error {
//                Spacer()
//                errorView(error)
//                Spacer()
//            } else if eligibleStudents.isEmpty {
//                Spacer()
//                emptyView
//                Spacer()
//            } else if filteredStudents.isEmpty {
//                Spacer()
//                noResultsView
//                Spacer()
//            } else {
//                studentsList
//            }
//        }
//        .sheet(isPresented: $showingStudentsSheet) {
//            FilteredStudentsListView(
//                students: filteredStudents,
//                searchText: searchText,
//                selectedSemester: selectedSemester,
//                selectedCGPA: selectedCGPA
//            )
//        }
//        .onAppear {
//            if eligibleStudents.isEmpty && error == nil {
//                fetchEligibleStudents()
//            }
//        }
//        .onChange(of: searchText) { _ in
//            applyFilters()
//        }
//        .onChange(of: selectedSemester) { _ in
//            applyFilters()
//        }
//        .onChange(of: selectedCGPA) { _ in
//            applyFilters()
//        }
//    }
//
//    private var studentsList: some View {
//        ScrollView {
//            VStack(spacing: 12) {
//                // Summary Card
//                VStack(spacing: 12) {
//                    Text("Eligible Students")
//                        .font(.system(size: 16, weight: .semibold))
//                        .foregroundColor(.blue)
//
//                    HStack {
//                        VStack {
//                            Text("\(eligibleStudents.count)")
//                                .font(.system(size: 28, weight: .bold))
//                                .foregroundColor(.green)
//                            Text("Total")
//                                .font(.system(size: 12))
//                                .foregroundColor(.gray)
//                        }
//                        .frame(maxWidth: .infinity)
//
//                        Divider()
//                            .frame(height: 40)
//
//                        VStack {
//                            Text("\(filteredStudents.count)")
//                                .font(.system(size: 28, weight: .bold))
//                                .foregroundColor(.orange)
//                            Text("Filtered")
//                                .font(.system(size: 12))
//                                .foregroundColor(.gray)
//                        }
//                        .frame(maxWidth: .infinity)
//
//                        Divider()
//                            .frame(height: 40)
//
//                        VStack {
//                            let sem5to7 = eligibleStudents.filter { $0.semesterNumber >= 5 && $0.semesterNumber <= 7 }.count
//                            Text("\(sem5to7)")
//                                .font(.system(size: 28, weight: .bold))
//                                .foregroundColor(.blue)
//                            Text("Sem 5-7")
//                                .font(.system(size: 12))
//                                .foregroundColor(.gray)
//                        }
//                        .frame(maxWidth: .infinity)
//                    }
//                }
//                .padding(16)
//                .background(Color.white)
//                .cornerRadius(12)
//                .shadow(color: Color.black.opacity(0.05), radius: 3, y: 1)
//                .padding(.horizontal, 16)
//                .padding(.top, 8)
//
//                // Filter Status
//                if hasActiveFilters {
//                    HStack {
//                        Image(systemName: "line.3.horizontal.decrease.circle.fill")
//                            .foregroundColor(.blue)
//
//                        Text(filterStatusText)
//                            .font(.system(size: 14))
//                            .foregroundColor(.blue)
//
//                        Spacer()
//
//                        Button("Clear Filters") {
//                            clearFilters()
//                        }
//                        .font(.system(size: 14, weight: .medium))
//                        .foregroundColor(.red)
//                    }
//                    .padding(12)
//                    .background(Color.blue.opacity(0.05))
//                    .cornerRadius(8)
//                    .padding(.horizontal, 16)
//                }
//
//                // Students List
//                LazyVStack(spacing: 12) {
//                    ForEach(filteredStudents.prefix(5)) { student in
//                        StudentCard(student: student)
//                    }
//
//                    if filteredStudents.count > 5 {
//                        Text("And \(filteredStudents.count - 5) more students...")
//                            .font(.system(size: 14))
//                            .foregroundColor(.gray)
//                            .padding(.top, 8)
//                    }
//                }
//                .padding(.horizontal, 16)
//                .padding(.bottom, 20)
//            }
//        }
//    }
//
//    private func errorView(_ error: String) -> some View {
//        VStack(spacing: 12) {
//            Image(systemName: "exclamationmark.triangle.fill")
//                .font(.system(size: 50))
//                .foregroundColor(.orange)
//
//            Text("Error Loading Students")
//                .font(.system(size: 16, weight: .medium))
//                .foregroundColor(.gray)
//
//            Text(error)
//                .font(.system(size: 14))
//                .foregroundColor(.gray.opacity(0.7))
//                .multilineTextAlignment(.center)
//                .padding(.horizontal, 32)
//
//            Button("Try Again") {
//                fetchEligibleStudents()
//            }
//            .foregroundColor(.white)
//            .padding(.horizontal, 20)
//            .padding(.vertical, 10)
//            .background(Color.blue)
//            .cornerRadius(8)
//            .padding(.top, 8)
//        }
//    }
//
//    private var emptyView: some View {
//        VStack(spacing: 12) {
//            Image(systemName: "graduationcap.fill")
//                .font(.system(size: 50))
//                .foregroundColor(.gray)
//
//            Text("No Eligible Students")
//                .font(.system(size: 16, weight: .medium))
//                .foregroundColor(.gray)
//
//            Text("No students are currently eligible for internship")
//                .font(.system(size: 14))
//                .foregroundColor(.gray.opacity(0.7))
//                .multilineTextAlignment(.center)
//                .padding(.horizontal, 32)
//        }
//    }
//
//    private var noResultsView: some View {
//        VStack(spacing: 12) {
//            Image(systemName: "magnifyingglass")
//                .font(.system(size: 50))
//                .foregroundColor(.gray)
//
//            Text("No Students Found")
//                .font(.system(size: 16, weight: .medium))
//                .foregroundColor(.gray)
//
//            Text("Try adjusting your search or filters")
//                .font(.system(size: 14))
//                .foregroundColor(.gray.opacity(0.7))
//                .multilineTextAlignment(.center)
//                .padding(.horizontal, 32)
//
//            Button("Clear Filters") {
//                clearFilters()
//            }
//            .foregroundColor(.white)
//            .padding(.horizontal, 20)
//            .padding(.vertical, 10)
//            .background(Color.blue)
//            .cornerRadius(8)
//            .padding(.top, 8)
//        }
//    }
//
//    private var hasActiveFilters: Bool {
//        return !searchText.isEmpty || selectedSemester != "All" || selectedCGPA != "All"
//    }
//
//    private var filterStatusText: String {
//        var filters: [String] = []
//
//        if !searchText.isEmpty {
//            filters.append("Search: \"\(searchText)\"")
//        }
//
//        if selectedSemester != "All" {
//            filters.append("Semester: \(selectedSemester)")
//        }
//
//        if selectedCGPA != "All" {
//            filters.append("CGPA ≥ \(selectedCGPA)")
//        }
//
//        return filters.joined(separator: " • ")
//    }
//
//    private func clearFilters() {
//        searchText = ""
//        selectedSemester = "All"
//        selectedCGPA = "All"
//    }
//
//    private func applyFilters() {
//        filteredStudents = eligibleStudents.filter { student in
//            // Search filter
//            if !searchText.isEmpty {
//                let searchLower = searchText.lowercased()
//                let nameMatch = student.fullName.lowercased().contains(searchLower)
//                let regNoMatch = student.regNo.lowercased().contains(searchLower)
//
//                if !nameMatch && !regNoMatch {
//                    return false
//                }
//            }
//
//            // Semester filter
//            if selectedSemester != "All",
//               let filterSemester = Int(selectedSemester),
//               student.semesterNumber != filterSemester {
//                return false
//            }
//
//            // CGPA filter
//            if selectedCGPA != "All",
//               let filterCGPA = Double(selectedCGPA),
//               let studentCGPA = student.cgpa,
//               studentCGPA < filterCGPA {
//                return false
//            }
//
//            return true
//        }
//    }
//
//    private func fetchEligibleStudents() {
//        isLoading = true
//        error = nil
//
//        guard let url = URL(string: "\(apiBase)/api/AD/GetEligibleStudents") else {
//            isLoading = false
//            error = "Invalid URL"
//            return
//        }
//
//        print("🔍 Fetching eligible students from: \(url)")
//
//        URLSession.shared.dataTask(with: url) { data, response, error in
//            DispatchQueue.main.async {
//                isLoading = false
//
//                if let error = error {
//                    self.error = "Network error: \(error.localizedDescription)"
//                    print("❌ Error fetching students: \(error.localizedDescription)")
//                    return
//                }
//
//                guard let data = data else {
//                    self.error = "No data received from server"
//                    print("❌ No data received")
//                    return
//                }
//
//                // Print raw response for debugging
//                if let responseString = String(data: data, encoding: .utf8) {
//                    print("📥 Raw response (first 500 chars): \(String(responseString.prefix(500)))...")
//                }
//
//                do {
//                    let apiResponse = try JSONDecoder().decode(StudentsAPIResponse.self, from: data)
//
//                    if apiResponse.status.lowercased() == "success" {
//                        self.eligibleStudents = apiResponse.data
//                        self.filteredStudents = apiResponse.data
//                        print("✅ Successfully loaded \(apiResponse.data.count) eligible students")
//                    } else {
//                        self.error = apiResponse.message
//                        self.eligibleStudents = []
//                        self.filteredStudents = []
//                        print("❌ API Error: \(apiResponse.message)")
//                    }
//
//                } catch {
//                    self.error = "Error parsing response: \(error.localizedDescription)"
//                    print("❌ JSON Decoding Error: \(error)")
//
//                    // Try to decode as error message
//                    if let errorResponse = try? JSONDecoder().decode(ErrorMessage.self, from: data) {
//                        self.error = errorResponse.message
//                        print("❌ Error Response: \(errorResponse.message)")
//                    }
//                }
//            }
//        }.resume()
//    }
//}
//
//// MARK: - Student Card View
//struct StudentCard: View {
//    let student: EligibleStudent
//
//    var body: some View {
//        HStack(spacing: 16) {
//            // Student Avatar
//            ZStack {
//                Circle()
//                    .fill(getSemesterColor().opacity(0.1))
//                    .frame(width: 50, height: 50)
//
//                Image(systemName: "person.circle.fill")
//                    .font(.system(size: 24))
//                    .foregroundColor(getSemesterColor())
//            }
//
//            // Student Info
//            VStack(alignment: .leading, spacing: 4) {
//                Text(student.fullName)
//                    .font(.system(size: 16, weight: .semibold))
//                    .foregroundColor(.black)
//                    .lineLimit(1)
//
//                Text(student.regNo)
//                    .font(.system(size: 13))
//                    .foregroundColor(.gray)
//
//                HStack(spacing: 12) {
//                    Label("Sem \(student.semesterNumber)", systemImage: "calendar")
//                        .font(.system(size: 12))
//                        .foregroundColor(getSemesterColor())
//
//                    if let cgpa = student.cgpa {
//                        Label(String(format: "CGPA: %.2f", cgpa), systemImage: "star.fill")
//                            .font(.system(size: 12))
//                            .foregroundColor(.orange)
//                    }
//                }
//            }
//
//            Spacer()
//
//            Image(systemName: "chevron.right")
//                .font(.system(size: 14))
//                .foregroundColor(.gray)
//        }
//        .padding(16)
//        .background(Color.white)
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.05), radius: 3, y: 1)
//    }
//
//    private func getSemesterColor() -> Color {
//        switch student.semesterNumber {
//        case 5...7:
//            return .orange
//        case 8...10:
//            return .blue
//        default:
//            return .gray
//        }
//    }
//}
//
//// MARK: - Filtered Students List View (Sheet with enhanced filters)
//struct FilteredStudentsListView: View {
//    let students: [EligibleStudent]
//    let searchText: String
//    let selectedSemester: String
//    let selectedCGPA: String
//
//    @Environment(\.dismiss) private var dismiss
//    @State private var sortOption = "Name"
//    @State private var sortOptions = ["Name", "Semester", "CGPA"]
//
//    var body: some View {
//        NavigationView {
//            VStack(spacing: 0) {
//                // Header
//                HStack {
//                    Button {
//                        dismiss()
//                    } label: {
//                        Image(systemName: "chevron.left")
//                            .font(.system(size: 18, weight: .medium))
//                            .foregroundColor(.black)
//                    }
//
//                    Spacer()
//
//                    Text("Eligible Students")
//                        .font(.system(size: 18, weight: .semibold))
//                        .foregroundColor(.black)
//
//                    Spacer()
//
//                    // Sort Button
//                    Menu {
//                        ForEach(sortOptions, id: \.self) { option in
//                            Button(option) {
//                                sortOption = option
//                            }
//                        }
//                    } label: {
//                        Image(systemName: "arrow.up.arrow.down.circle")
//                            .font(.system(size: 18, weight: .medium))
//                            .foregroundColor(.blue)
//                    }
//                }
//                .padding(.horizontal, 16)
//                .padding(.vertical, 12)
//                .background(Color.white)
//                .shadow(color: Color.black.opacity(0.05), radius: 2, y: 1)
//
//                // Filter Summary
//                if hasActiveFilters {
//                    HStack {
//                        Image(systemName: "line.3.horizontal.decrease.circle.fill")
//                            .foregroundColor(.blue)
//
//                        Text(filterSummary)
//                            .font(.system(size: 13))
//                            .foregroundColor(.blue)
//                            .lineLimit(2)
//
//                        Spacer()
//                    }
//                    .padding(.horizontal, 16)
//                    .padding(.vertical, 8)
//                    .background(Color.blue.opacity(0.05))
//                }
//
//                // Summary Stats
//                HStack {
//                    VStack {
//                        Text("\(students.count)")
//                            .font(.system(size: 24, weight: .bold))
//                            .foregroundColor(.green)
//                        Text("Students")
//                            .font(.system(size: 11))
//                            .foregroundColor(.gray)
//                    }
//                    .frame(maxWidth: .infinity)
//
//                    Divider()
//                        .frame(height: 30)
//
//                    VStack {
//                        let sem5to7 = students.filter { $0.semesterNumber >= 5 && $0.semesterNumber <= 7 }.count
//                        Text("\(sem5to7)")
//                            .font(.system(size: 24, weight: .bold))
//                            .foregroundColor(.orange)
//                        Text("Sem 5-7")
//                            .font(.system(size: 11))
//                            .foregroundColor(.gray)
//                    }
//                    .frame(maxWidth: .infinity)
//
//                    Divider()
//                        .frame(height: 30)
//
//                    VStack {
//                        let sem8to10 = students.filter { $0.semesterNumber >= 8 && $0.semesterNumber <= 10 }.count
//                        Text("\(sem8to10)")
//                            .font(.system(size: 24, weight: .bold))
//                            .foregroundColor(.blue)
//                        Text("Sem 8-10")
//                            .font(.system(size: 11))
//                            .foregroundColor(.gray)
//                    }
//                    .frame(maxWidth: .infinity)
//                }
//                .padding(12)
//                .background(Color.blue.opacity(0.05))
//                .cornerRadius(8)
//                .padding(.horizontal, 16)
//                .padding(.top, 12)
//
//                // List
//                if students.isEmpty {
//                    Spacer()
//                    VStack(spacing: 12) {
//                        Image(systemName: "graduationcap.fill")
//                            .font(.system(size: 50))
//                            .foregroundColor(.gray)
//                        Text("No Students Found")
//                            .font(.system(size: 16, weight: .medium))
//                            .foregroundColor(.gray)
//                        Text("Try adjusting your filters")
//                            .font(.system(size: 14))
//                            .foregroundColor(.gray.opacity(0.7))
//                    }
//                    Spacer()
//                } else {
//                    List {
//                        ForEach(sortedStudents) { student in
//                            VStack(alignment: .leading, spacing: 8) {
//                                HStack {
//                                    Image(systemName: "person.circle.fill")
//                                        .font(.system(size: 24))
//                                        .foregroundColor(student.semesterNumber >= 5 && student.semesterNumber <= 7 ? .orange : .blue)
//
//                                    VStack(alignment: .leading, spacing: 2) {
//                                        Text(student.fullName)
//                                            .font(.system(size: 16, weight: .semibold))
//                                            .foregroundColor(.black)
//
//                                        Text(student.regNo)
//                                            .font(.system(size: 13))
//                                            .foregroundColor(.gray)
//                                    }
//                                }
//
//                                HStack(spacing: 16) {
//                                    Label("Sem \(student.semesterNumber)", systemImage: "calendar")
//                                        .font(.system(size: 13))
//                                        .foregroundColor(.blue)
//
//                                    if let cgpa = student.cgpa {
//                                        Label(String(format: "CGPA: %.2f", cgpa), systemImage: "star.fill")
//                                            .font(.system(size: 13))
//                                            .foregroundColor(.orange)
//                                    }
//
//                                    if let program = student.program {
//                                        Label(program, systemImage: "book.fill")
//                                            .font(.system(size: 13))
//                                            .foregroundColor(.green)
//                                    }
//                                }
//                            }
//                            .padding(.vertical, 8)
//                        }
//                    }
//                    .listStyle(PlainListStyle())
//                }
//            }
//            .background(Color(white: 0.97).ignoresSafeArea())
//        }
//    }
//
//    private var hasActiveFilters: Bool {
//        return !searchText.isEmpty || selectedSemester != "All" || selectedCGPA != "All"
//    }
//
//    private var filterSummary: String {
//        var filters: [String] = []
//
//        if !searchText.isEmpty {
//            filters.append("Search: \"\(searchText)\"")
//        }
//
//        if selectedSemester != "All" {
//            filters.append("Semester: \(selectedSemester)")
//        }
//
//        if selectedCGPA != "All" {
//            filters.append("CGPA ≥ \(selectedCGPA)")
//        }
//
//        return filters.joined(separator: " • ")
//    }
//
//    private var sortedStudents: [EligibleStudent] {
//        switch sortOption {
//        case "Name":
//            return students.sorted { $0.fullName < $1.fullName }
//        case "Semester":
//            return students.sorted { $0.semesterNumber > $1.semesterNumber }
//        case "CGPA":
//            return students.sorted {
//                let cgpa1 = $0.cgpa ?? 0
//                let cgpa2 = $1.cgpa ?? 0
//                return cgpa1 > cgpa2
//            }
//        default:
//            return students
//        }
//    }
//}
//
//struct ADStudentsView_Previews: PreviewProvider {
//    static var previews: some View {
//        ADStudentsView(apiBase: "http://10.211.55.6/ILOMSAppWebApi")
//    }
//}


import SwiftUI

// MARK: - Models
struct EligibleStudent: Identifiable, Codable {
    let id = UUID()
    let regNo: String
    let fullName: String
    let semesterNumber: Int
    let cgpa: Double?
    let program: String?
    let department: String?
    let internshipStatus: String
    let startSemester: String?
    let currentSemester: String?
    
    enum CodingKeys: String, CodingKey {
        case regNo = "Reg_No"
        case fullName = "FullName"
        case semesterNumber = "SemesterNumber"
        case cgpa = "CGPA"
        case program = "Program"
        case department = "Department"
        case internshipStatus = "InternshipStatus"
        case startSemester = "StartSemester"
        case currentSemester = "CurrentSemester"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        regNo = try container.decode(String.self, forKey: .regNo)
        fullName = try container.decode(String.self, forKey: .fullName)
        semesterNumber = try container.decode(Int.self, forKey: .semesterNumber)
        internshipStatus = try container.decode(String.self, forKey: .internshipStatus)
        startSemester = try container.decodeIfPresent(String.self, forKey: .startSemester)
        currentSemester = try container.decodeIfPresent(String.self, forKey: .currentSemester)
        
        cgpa = try container.decodeIfPresent(Double.self, forKey: .cgpa)
        program = try container.decodeIfPresent(String.self, forKey: .program)
        department = try container.decodeIfPresent(String.self, forKey: .department)
    }
}

struct StudentsAPIResponse: Codable {
    let message: String
    let status: String
    let data: [EligibleStudent]
    
    enum CodingKeys: String, CodingKey {
        case message = "Message"
        case status = "Status"
        case data = "Data"
    }
}

struct ErrorMessage: Codable {
    let message: String
    let status: String
    let error: String?
    
    enum CodingKeys: String, CodingKey {
        case message = "Message"
        case status = "Status"
        case error = "Error"
    }
}

// MARK: - Search and Filter Bar View
struct SearchFilterBarView: View {
    @Binding var searchText: String
    @Binding var selectedSemester: String
    @Binding var selectedCGPA: String
    
    let semesters = ["All", "5", "6", "7", "8", "9", "10"]
    let cgpaOptions = ["All", "2.0", "2.5", "3.0", "3.5", "4.0"]
    
    var body: some View {
        VStack(spacing: 12) {
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                    .padding(.leading, 12)
                
                TextField("Search by name or reg no...", text: $searchText)
                    .font(.system(size: 16))
                    .padding(.vertical, 12)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                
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
            
            // Filter Options
            HStack(spacing: 12) {
                // Semester Filter
                VStack(alignment: .leading, spacing: 4) {
                    Text("Semester")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                    
                    Picker("Semester", selection: $selectedSemester) {
                        ForEach(semesters, id: \.self) { semester in
                            Text("Sem \(semester)")
                                .tag(semester)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
                
                // CGPA Filter
                VStack(alignment: .leading, spacing: 4) {
                    Text("Min CGPA")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                    
                    Picker("CGPA", selection: $selectedCGPA) {
                        ForEach(cgpaOptions, id: \.self) { cgpa in
                            Text(cgpa == "All" ? "All" : "≥ \(cgpa)")
                                .tag(cgpa)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                    .disabled(true)
                    .opacity(0.6)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 12)
    }
}

// MARK: - View All Button View
struct ViewAllButtonView: View {
    let count: Int
    let isEmpty: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: "list.bullet")
                    .font(.system(size: 16))
                Text("View All Students")
                    .font(.system(size: 15, weight: .medium))
                Spacer()
                Text("\(count)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.green)
            .cornerRadius(8)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .disabled(isEmpty)
        .opacity(isEmpty ? 0.6 : 1)
    }
}

// MARK: - Loading View
struct LoadingView: View {
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            
            VStack(spacing: 8) {
                Text("Loading Students...")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.gray)
                
                Text("Fetching data from database\nThis may take a moment")
                    .font(.system(size: 14))
                    .foregroundColor(.gray.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
        }
    }
}

// MARK: - Error View
struct ErrorView: View {
    let error: String
    let retryAction: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 50))
                .foregroundColor(.orange)
            
            Text("Error Loading Students")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.gray)
            
            Text("Error parsing response: \(error)")
                .font(.system(size: 14))
                .foregroundColor(.gray.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Button("Try Again", action: retryAction)
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color.blue)
                .cornerRadius(8)
                .padding(.top, 8)
        }
    }
}

// MARK: - Empty View
struct EmptyView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "graduationcap.fill")
                .font(.system(size: 50))
                .foregroundColor(.gray)
            
            Text("No Eligible Students")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.gray)
            
            Text("No students are currently eligible for internship")
                .font(.system(size: 14))
                .foregroundColor(.gray.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
    }
}

// MARK: - No Results View
struct NoResultsView: View {
    let clearFilters: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 50))
                .foregroundColor(.gray)
            
            Text("No Students Found")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.gray)
            
            Text("Try adjusting your search or filters")
                .font(.system(size: 14))
                .foregroundColor(.gray.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Button("Clear Filters", action: clearFilters)
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color.blue)
                .cornerRadius(8)
                .padding(.top, 8)
        }
    }
}

// MARK: - Summary Card View
struct SummaryCardView: View {
    let totalCount: Int
    let filteredCount: Int
    let sem5to7Count: Int
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Eligible Students")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.blue)
            
            HStack {
                VStack {
                    Text("\(totalCount)")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.green)
                    Text("Total")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity)
                
                Divider()
                    .frame(height: 40)
                
                VStack {
                    Text("\(filteredCount)")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.orange)
                    Text("Filtered")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity)
                
                Divider()
                    .frame(height: 40)
                
                VStack {
                    Text("\(sem5to7Count)")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.blue)
                    Text("Sem 5-7")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 3, y: 1)
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
}

// MARK: - Filter Status View
struct FilterStatusView: View {
    let statusText: String
    let clearFilters: () -> Void
    
    var body: some View {
        HStack {
            Image(systemName: "line.3.horizontal.decrease.circle.fill")
                .foregroundColor(.blue)
            
            Text(statusText)
                .font(.system(size: 14))
                .foregroundColor(.blue)
            
            Spacer()
            
            Button("Clear Filters", action: clearFilters)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.red)
        }
        .padding(12)
        .background(Color.blue.opacity(0.05))
        .cornerRadius(8)
        .padding(.horizontal, 16)
    }
}

// MARK: - Main View
struct ADStudentsView: View {
    let apiBase: String
    
    @State private var eligibleStudents: [EligibleStudent] = []
    @State private var filteredStudents: [EligibleStudent] = []
    @State private var isLoading = false
    @State private var showingStudentsSheet = false
    @State private var error: String?
    
    // Search and Filter states
    @State private var searchText = ""
    @State private var selectedSemester = "All"
    @State private var selectedCGPA = "All"
    
    var body: some View {
        VStack(spacing: 0) {
            // Search and Filter Bar
            SearchFilterBarView(
                searchText: $searchText,
                selectedSemester: $selectedSemester,
                selectedCGPA: $selectedCGPA
            )
            
            // View All Button
            ViewAllButtonView(
                count: filteredStudents.count,
                isEmpty: eligibleStudents.isEmpty,
                action: { showingStudentsSheet = true }
            )
            
            // Main Content
            mainContent
        }
        .sheet(isPresented: $showingStudentsSheet) {
            FilteredStudentsListView(
                students: filteredStudents,
                searchText: searchText,
                selectedSemester: selectedSemester,
                selectedCGPA: selectedCGPA
            )
        }
        .onAppear {
            if eligibleStudents.isEmpty && error == nil {
                fetchEligibleStudents()
            }
        }
        .onChange(of: searchText) { _ in
            applyFilters()
        }
        .onChange(of: selectedSemester) { _ in
            applyFilters()
        }
        .onChange(of: selectedCGPA) { _ in
            applyFilters()
        }
    }
    
    private var mainContent: some View {
        Group {
            if isLoading {
                Spacer()
                LoadingView()
                Spacer()
            } else if let error = error {
                Spacer()
                ErrorView(error: error, retryAction: fetchEligibleStudents)
                Spacer()
            } else if eligibleStudents.isEmpty {
                Spacer()
                EmptyView()
                Spacer()
            } else if filteredStudents.isEmpty {
                Spacer()
                NoResultsView(clearFilters: clearFilters)
                Spacer()
            } else {
                studentsList
            }
        }
    }
    
    private var studentsList: some View {
        ScrollView {
            VStack(spacing: 12) {
                // Summary Card
                SummaryCardView(
                    totalCount: eligibleStudents.count,
                    filteredCount: filteredStudents.count,
                    sem5to7Count: eligibleStudents.filter { $0.semesterNumber >= 5 && $0.semesterNumber <= 7 }.count
                )
                
                // Filter Status
                if hasActiveFilters {
                    FilterStatusView(statusText: filterStatusText, clearFilters: clearFilters)
                }
                
                // Students List
                LazyVStack(spacing: 12) {
                    ForEach(filteredStudents.prefix(5)) { student in
                        StudentCard(student: student)
                    }
                    
                    if filteredStudents.count > 5 {
                        Text("And \(filteredStudents.count - 5) more students...")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .padding(.top, 8)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
        }
    }
    
    private var hasActiveFilters: Bool {
        return !searchText.isEmpty || selectedSemester != "All" || selectedCGPA != "All"
    }
    
    private var filterStatusText: String {
        var filters: [String] = []
        
        if !searchText.isEmpty {
            filters.append("Search: \"\(searchText)\"")
        }
        
        if selectedSemester != "All" {
            filters.append("Semester: \(selectedSemester)")
        }
        
        if selectedCGPA != "All" {
            filters.append("CGPA ≥ \(selectedCGPA)")
        }
        
        return filters.joined(separator: " • ")
    }
    
    private func clearFilters() {
        searchText = ""
        selectedSemester = "All"
        selectedCGPA = "All"
    }
    
    private func applyFilters() {
        filteredStudents = eligibleStudents.filter { student in
            // Search filter
            if !searchText.isEmpty {
                let searchLower = searchText.lowercased()
                let nameMatch = student.fullName.lowercased().contains(searchLower)
                let regNoMatch = student.regNo.lowercased().contains(searchLower)
                
                if !nameMatch && !regNoMatch {
                    return false
                }
            }
            
            // Semester filter
            if selectedSemester != "All",
               let filterSemester = Int(selectedSemester),
               student.semesterNumber != filterSemester {
                return false
            }
            
            // CGPA filter (disabled for now)
            if selectedCGPA != "All",
               let filterCGPA = Double(selectedCGPA),
               let studentCGPA = student.cgpa,
               studentCGPA < filterCGPA {
                return false
            }
            
            return true
        }
    }
    
    private func fetchEligibleStudents() {
        isLoading = true
        error = nil
        
        guard let url = URL(string: "\(apiBase)/api/AD/GetEligibleStudents") else {
            isLoading = false
            error = "Invalid URL"
            return
        }
        
        print("🔍 Fetching eligible students from: \(url)")
        
        var request = URLRequest(url: url)
        request.timeoutInterval = 30
        request.cachePolicy = .reloadIgnoringLocalCacheData
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
                
                if let error = error {
                    self.error = "Network error: \(error.localizedDescription)"
                    print("❌ Error fetching students: \(error.localizedDescription)")
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    self.error = "Invalid server response"
                    return
                }
                
                print("📡 Status Code: \(httpResponse.statusCode)")
                
                guard let data = data, !data.isEmpty else {
                    self.error = "No data received from server"
                    print("❌ No data received or empty response")
                    return
                }
                
                // Print raw response for debugging
                if let responseString = String(data: data, encoding: .utf8) {
                    print("📥 Raw response (first 1000 chars): \(String(responseString.prefix(1000)))...")
                }
                
                do {
                    let decoder = JSONDecoder()
                    let apiResponse = try decoder.decode(StudentsAPIResponse.self, from: data)
                    
                    print("✅ Successfully decoded response. Status: \(apiResponse.status)")
                    
                    if apiResponse.status.lowercased() == "success" {
                        self.eligibleStudents = apiResponse.data
                        self.filteredStudents = apiResponse.data
                        print("✅ Successfully loaded \(apiResponse.data.count) eligible students")
                        
                        // Debug: Print first student if available
                        if let firstStudent = apiResponse.data.first {
                            print("📋 First student: \(firstStudent.fullName), Reg No: \(firstStudent.regNo), Semester: \(firstStudent.semesterNumber)")
                        }
                    } else {
                        self.error = apiResponse.message
                        self.eligibleStudents = []
                        self.filteredStudents = []
                        print("❌ API Error: \(apiResponse.message)")
                    }
                    
                } catch {
                    self.error = "Error parsing response: \(error.localizedDescription)"
                    print("❌ JSON Decoding Error: \(error)")
                    
                    // Print more details about the decoding error
                    if let decodingError = error as? DecodingError {
                        switch decodingError {
                        case .keyNotFound(let key, let context):
                            print("Missing key: \(key.stringValue), context: \(context)")
                            print("Coding path: \(context.codingPath)")
                        case .typeMismatch(let type, let context):
                            print("Type mismatch: \(type), context: \(context)")
                        case .valueNotFound(let type, let context):
                            print("Value not found: \(type), context: \(context)")
                        case .dataCorrupted(let context):
                            print("Data corrupted: \(context)")
                        @unknown default:
                            print("Unknown decoding error")
                        }
                    }
                    
                    // Try to decode as error message
                    do {
                        let decoder = JSONDecoder()
                        let errorResponse = try decoder.decode(ErrorMessage.self, from: data)
                        self.error = errorResponse.message
                        print("❌ Error Response: \(errorResponse.message)")
                    } catch {
                        print("❌ Could not decode as error response either")
                    }
                }
            }
        }.resume()
    }
}

// MARK: - Student Card View
struct StudentCard: View {
    let student: EligibleStudent
    
    var body: some View {
        HStack(spacing: 16) {
            // Student Avatar
            ZStack {
                Circle()
                    .fill(getSemesterColor().opacity(0.1))
                    .frame(width: 50, height: 50)
                
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(getSemesterColor())
            }
            
            // Student Info
            VStack(alignment: .leading, spacing: 4) {
                Text(student.fullName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                    .lineLimit(1)
                
                Text(student.regNo)
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
                
                HStack(spacing: 12) {
                    Label("Sem \(student.semesterNumber)", systemImage: "calendar")
                        .font(.system(size: 12))
                        .foregroundColor(getSemesterColor())
                    
                    if let startSem = student.startSemester, let currSem = student.currentSemester {
                        Label("\(startSem) → \(currSem)", systemImage: "arrow.right")
                            .font(.system(size: 11))
                            .foregroundColor(.gray)
                    }
                }
                
                // Status badge
                HStack {
                    Text(student.internshipStatus.uppercased())
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(getStatusColor())
                        .cornerRadius(4)
                    
                    Spacer()
                }
                .padding(.top, 4)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14))
                .foregroundColor(.gray)
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 3, y: 1)
    }
    
    private func getSemesterColor() -> Color {
        switch student.semesterNumber {
        case 5...7:
            return .orange
        case 8...10:
            return .blue
        default:
            return .gray
        }
    }
    
    private func getStatusColor() -> Color {
        switch student.internshipStatus.lowercased() {
        case "completed":
            return .green
        case "ongoing":
            return .blue
        case "not_started":
            return .gray
        default:
            return .gray
        }
    }
}

// MARK: - Filtered Students List View Components
struct FilteredListHeaderView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var sortOption: String
    let sortOptions = ["Name", "Semester", "Internship Status"]
    
    var body: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.black)
            }
            
            Spacer()
            
            Text("Eligible Students")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.black)
            
            Spacer()
            
            // Sort Button
            Menu {
                ForEach(sortOptions, id: \.self) { option in
                    Button(option) {
                        sortOption = option
                    }
                }
            } label: {
                Image(systemName: "arrow.up.arrow.down.circle")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.blue)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white)
        .shadow(color: Color.black.opacity(0.05), radius: 2, y: 1)
    }
}

struct FilteredListFilterSummaryView: View {
    let hasActiveFilters: Bool
    let filterSummary: String
    
    var body: some View {
        if hasActiveFilters {
            HStack {
                Image(systemName: "line.3.horizontal.decrease.circle.fill")
                    .foregroundColor(.blue)
                
                Text(filterSummary)
                    .font(.system(size: 13))
                    .foregroundColor(.blue)
                    .lineLimit(2)
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.blue.opacity(0.05))
        }
    }
}

struct FilteredListSummaryStatsView: View {
    let students: [EligibleStudent]
    
    var body: some View {
        HStack {
            VStack {
                Text("\(students.count)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.green)
                Text("Students")
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity)
            
            Divider()
                .frame(height: 30)
            
            VStack {
                let sem5to7 = students.filter { $0.semesterNumber >= 5 && $0.semesterNumber <= 7 }.count
                Text("\(sem5to7)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.orange)
                Text("Sem 5-7")
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity)
            
            Divider()
                .frame(height: 30)
            
            VStack {
                let sem8to10 = students.filter { $0.semesterNumber >= 8 && $0.semesterNumber <= 10 }.count
                Text("\(sem8to10)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.blue)
                Text("Sem 8-10")
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(12)
        .background(Color.blue.opacity(0.05))
        .cornerRadius(8)
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }
}

// MARK: - Filtered Students List View (Sheet with enhanced filters)
struct FilteredStudentsListView: View {
    let students: [EligibleStudent]
    let searchText: String
    let selectedSemester: String
    let selectedCGPA: String
    
    @Environment(\.dismiss) private var dismiss
    @State private var sortOption = "Name"
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                FilteredListHeaderView(sortOption: $sortOption)
                
                // Filter Summary
                FilteredListFilterSummaryView(
                    hasActiveFilters: hasActiveFilters,
                    filterSummary: filterSummary
                )
                
                // Summary Stats
                FilteredListSummaryStatsView(students: students)
                
                // List
                if students.isEmpty {
                    Spacer()
                    EmptyListView()
                    Spacer()
                } else {
                    List {
                        ForEach(sortedStudents) { student in
                            FilteredStudentRow(student: student)
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .background(Color(white: 0.97).ignoresSafeArea())
        }
    }
    
    private var hasActiveFilters: Bool {
        return !searchText.isEmpty || selectedSemester != "All" || selectedCGPA != "All"
    }
    
    private var filterSummary: String {
        var filters: [String] = []
        
        if !searchText.isEmpty {
            filters.append("Search: \"\(searchText)\"")
        }
        
        if selectedSemester != "All" {
            filters.append("Semester: \(selectedSemester)")
        }
        
        if selectedCGPA != "All" {
            filters.append("CGPA ≥ \(selectedCGPA)")
        }
        
        return filters.joined(separator: " • ")
    }
    
    private var sortedStudents: [EligibleStudent] {
        switch sortOption {
        case "Name":
            return students.sorted { $0.fullName < $1.fullName }
        case "Semester":
            return students.sorted { $0.semesterNumber > $1.semesterNumber }
        case "Internship Status":
            return students.sorted { $0.internshipStatus < $1.internshipStatus }
        default:
            return students
        }
    }
}

// MARK: - Empty List View
struct EmptyListView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "graduationcap.fill")
                .font(.system(size: 50))
                .foregroundColor(.gray)
            Text("No Students Found")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.gray)
            Text("Try adjusting your filters")
                .font(.system(size: 14))
                .foregroundColor(.gray.opacity(0.7))
        }
    }
}

// MARK: - Filtered Student Row View
struct FilteredStudentRow: View {
    let student: EligibleStudent
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(student.semesterNumber >= 5 && student.semesterNumber <= 7 ? .orange : .blue)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(student.fullName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                    
                    Text(student.regNo)
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                // Internship status badge in header
                Text(student.internshipStatus.uppercased())
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(getStatusColor())
                    .cornerRadius(4)
            }
            
            HStack(spacing: 16) {
                Label("Sem \(student.semesterNumber)", systemImage: "calendar")
                    .font(.system(size: 13))
                    .foregroundColor(.blue)
                
                if let cgpa = student.cgpa {
                    Label(String(format: "CGPA: %.2f", cgpa), systemImage: "star.fill")
                        .font(.system(size: 13))
                        .foregroundColor(.orange)
                }
                
                if let program = student.program, !program.isEmpty {
                    Label(program, systemImage: "book.fill")
                        .font(.system(size: 13))
                        .foregroundColor(.green)
                }
            }
            
            // Semester progression
            if let startSemester = student.startSemester,
               let currentSemester = student.currentSemester {
                HStack {
                    Text("Semester Progression:")
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    Text("\(startSemester) → \(currentSemester)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.blue)
                }
                .padding(.top, 4)
            }
        }
        .padding(.vertical, 8)
    }
    
    private func getStatusColor() -> Color {
        switch student.internshipStatus.lowercased() {
        case "completed":
            return .green
        case "ongoing":
            return .blue
        case "not_started":
            return .gray
        default:
            return .gray
        }
    }
}

struct ADStudentsView_Previews: PreviewProvider {
    static var previews: some View {
        ADStudentsView(apiBase: "http://10.211.55.6/ILOMSAppWebApi")
    }
}
