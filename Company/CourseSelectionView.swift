//import SwiftUI
//
//struct CourseSelectionView: View {
//
//    @Binding var selectedCourses: [CourseModel]
//
//    @State private var courses: [CourseItem] = []
//    @State private var filtered: [CourseItem] = []
//    @State private var searchText = ""
//
//    @State private var showGradeSheet = false
//    @State private var selectedCourseForGrade: CourseItem?
//
//    var body: some View {
//        VStack(spacing: 0) {
//
//            // MARK: - SEARCH BAR
//            TextField("Search Course...", text: $searchText)
//                .padding()
//                .background(Color(.systemGray6))
//                .cornerRadius(10)
//                .padding()
//
//                .onChange(of: searchText) { newValue in
//                    filterCourses()
//                }
//
//            // MARK: - LIST
//            List(filtered) { course in
//                Button {
//                    selectedCourseForGrade = course
//                    showGradeSheet = true
//                } label: {
//                    HStack {
//                        Text(course.Course_Desc)
//                        Spacer()
//                        Image(systemName: "plus.circle.fill")
//                            .foregroundColor(.blue)
//                    }
//                }
//            }
//        }
//        .navigationTitle("Select Course")
//        .task {
//            await fetchCourses()
//        }
//
//        // MARK: - SELECT GRADE SHEET
//        .sheet(isPresented: $showGradeSheet) {
//            if let course = selectedCourseForGrade {
//                GradeSelectionSheet(course: course) { grade in
//                    addCourse(course: course, grade: grade)
//                }
//            }
//        }
//    }
//
//    // MARK: - ADD COURSE
//    func addCourse(course: CourseItem, grade: String) {
//        selectedCourses.append(.init(name: course.Course_Desc, grade: grade))
//    }
//
//    // MARK: - SEARCH FILTER
//    func filterCourses() {
//        if searchText.isEmpty {
//            filtered = courses
//        } else {
//            filtered = courses.filter { $0.Course_Desc.lowercased().contains(searchText.lowercased()) }
//        }
//    }
//
//    // MARK: - API FETCH
//    func fetchCourses() async {
//        guard let url = URL(string: "http://10.211.55.6/ILOMSAppWebApi/api/company/get-courses") else { return }
//
//        do {
//            let (data, _) = try await URLSession.shared.data(from: url)
//            let decoded = try JSONDecoder().decode([CourseItem].self, from: data)
//
//            await MainActor.run {
//                self.courses = decoded
//                self.filtered = decoded
//            }
//
//        } catch {
//            print("❌ Error fetching courses:", error.localizedDescription)
//        }
//    }
//}
//
//// MARK: - COURSE API MODEL
//struct CourseItem: Identifiable, Decodable {
//    var id: String { Course_No ?? UUID().uuidString }
//
//    let Course_No: String?
//    let Course_Desc: String
//}
//
//  CourseSelectionView.swift
//  FYPILOMS
//
//  Created by Malik Zeeshan on 25/11/2025.
//
//
//  CourseSelectionView.swift
//  FYPILOMS
//
//  Created by Malik Zeeshan on 25/11/2025.
//

import SwiftUI

struct CourseSelectionView: View {

    @Binding var selectedCourses: [CourseModel]
    @State private var courses: [CourseItem] = []
    @State private var filteredCourses: [CourseItem] = []
    @State private var searchText = ""

    @State private var selectedCourseForGrade: CourseItem?
    private let grades = ["A", "B", "C", "D", "F"]

    var body: some View {
        VStack(spacing: 0) {

            // MARK: - SEARCH BAR
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                TextField("Search Course...", text: $searchText)
                    .onChange(of: searchText) { _ in
                        filterCourses()
                    }
            }
            .padding(10)
            .background(Color(.systemGray6))
            .cornerRadius(10)
            .padding()

            // MARK: - COURSE LIST
            List(filteredCourses) { course in
                Button {
                    // Set this course as active for grade selection
                    selectedCourseForGrade = course
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(course.Course_Desc)
                                .font(.body)
                            if let code = course.Course_No, !code.isEmpty {
                                Text(code)
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }

                        Spacer()

                        // Indicate currently selected course
                        if selectedCourseForGrade?.id == course.id {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                        } else {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.blue)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }

            // MARK: - GRADE SELECTION CENTERED
            if let course = selectedCourseForGrade {
                VStack(spacing: 16) {
                    Divider()

                    Text("Select grade for:")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .padding(.top)

                    Text(course.Course_Desc)
                        .font(.headline)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                        .foregroundColor(.primary)

                    if let code = course.Course_No, !code.isEmpty {
                        Text(code)
                            .font(.caption)
                            .foregroundColor(.gray)
                            .padding(.bottom)
                    }

                    // Grade buttons
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(grades, id: \.self) { grade in
                                Button {
                                    addCourse(course: course, grade: grade)
                                    selectedCourseForGrade = nil
                                } label: {
                                    Text(grade)
                                        .fontWeight(.semibold)
                                        .frame(width: 50, height: 50)
                                        .background(Color.blue.opacity(0.2))
                                        .foregroundColor(.blue)
                                        .cornerRadius(15)
                                        .shadow(radius: 3)
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 8)
                    }

                }
                .frame(maxWidth: 400) // Controls the maximum width for the grade selection container
                .padding()
                .background(Color.white)
                .cornerRadius(20)
                .shadow(radius: 10) // Soft shadow for the popup effect
                .padding(.bottom, 16)
                .frame(maxHeight: .infinity, alignment: .center) // Center the content in the view
            }
        }
        .navigationTitle("Select Course")
        .task {
            await fetchCourses()
        }
        .padding(.top)
    }

    // MARK: - ADD COURSE TO BINDING
    private func addCourse(course: CourseItem, grade: String) {
        if !selectedCourses.contains(where: {
            $0.name == course.Course_Desc && $0.grade == grade
        }) {
            selectedCourses.append(
                CourseModel(
                    name: course.Course_Desc,
                    grade: grade
                )
            )
        }
    }

    // MARK: - SEARCH FILTER
    private func filterCourses() {
        guard !searchText.isEmpty else {
            filteredCourses = courses
            return
        }

        let query = searchText.lowercased()

        filteredCourses = courses.filter { item in
            let nameMatch = item.Course_Desc.lowercased().contains(query)
            let codeMatch = (item.Course_No ?? "").lowercased().contains(query)
            return nameMatch || codeMatch
        }
    }

    // MARK: - API FETCH
    private func fetchCourses() async {
        guard let url = URL(string: "http://10.211.55.6/ILOMSAppWebApi/api/company/get-courses")
        else { return }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode([CourseItem].self, from: data)

            await MainActor.run {
                self.courses = decoded
                self.filteredCourses = decoded
            }

        } catch {
            print("❌ Error fetching courses:", error.localizedDescription)
        }
    }
}

// MARK: - API MODEL (matches /get-courses)

struct CourseItem: Identifiable, Decodable {
    let Course_No: String?
    let Course_Desc: String

    var id: String {
        Course_No ?? UUID().uuidString
    }
}
