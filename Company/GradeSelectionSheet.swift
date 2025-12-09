//import SwiftUI
//
//struct GradeSelectionSheet: View {
//
//    let course: CourseItem
//    var onSelect: (String) -> Void
//
//    let grades = ["A", "B", "C", "D", "F"]
//
//    var body: some View {
//        NavigationView {
//            VStack {
//                Text("Select Grade for")
//                    .font(.headline)
//                Text(course.Course_Desc)
//                    .font(.title3)
//                    .padding(.bottom)
//
//                ForEach(grades, id: \.self) { grade in
//                    Button {
//                        onSelect(grade)
//                    } label: {
//                        Text("Grade \(grade)")
//                            .frame(maxWidth: .infinity)
//                            .padding()
//                            .background(Color.blue.opacity(0.1))
//                            .cornerRadius(10)
//                            .padding(.horizontal)
//                    }
//                }
//
//                Spacer()
//            }
//            .padding()
//            .navigationTitle("Choose Grade")
//        }
//    }
//}







//
//import SwiftUI
//
//struct GradeSelectionSheet: View {
//
//    let course: CourseItem
//    var onSelect: (String) -> Void
//
//    // Your grading scale
//    let grades = ["A", "B", "C", "D", "F"]
//
//    @Environment(\.dismiss) private var dismiss
//
//    var body: some View {
//        NavigationView {
//            VStack(spacing: 16) {
//
//                Text("Select Grade for")
//                    .font(.headline)
//
//                Text(course.Course_Desc)
//                    .font(.title3)
//                    .multilineTextAlignment(.center)
//                    .padding(.bottom, 4)
//
//                if let code = course.Course_No, !code.isEmpty {
//                    Text(code)
//                        .font(.subheadline)
//                        .foregroundColor(.gray)
//                }
//
//                Divider()
//                    .padding(.vertical, 8)
//
//                ForEach(grades, id: \.self) { grade in
//                    Button {
//                        onSelect(grade)   // add to selectedCourses in parent
//                        dismiss()         // close sheet
//                    } label: {
//                        Text("Grade \(grade)")
//                            .frame(maxWidth: .infinity)
//                            .padding()
//                            .background(Color.blue.opacity(0.1))
//                            .cornerRadius(10)
//                    }
//                    .padding(.horizontal)
//                }
//
//                Spacer()
//            }
//            .padding()
//            .navigationTitle("Choose Grade")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Cancel") {
//                        dismiss()
//                    }
//                }
//            }
//        }
//    }
//}
