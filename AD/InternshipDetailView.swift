//
//  InternshipDetailView.swift
//  FYPILOMS
//
//  Created by Malik Zeeshan on 26/11/2025.
//

import SwiftUI

struct InternshipDetailView: View {

    let internship: ADInternshipModel

    @State private var approving = false
    @State private var rejecting = false
    @State private var message: String?

    let apiBase = "http://10.211.55.6/ILOMSAppWebApi"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {

                // Title
                Text(internship.jobintern_title)
                    .font(.largeTitle)
                    .bold()

                Text("Company: \(internship.CompanyName ?? "")")
                    .font(.headline)

                Group {
                    Text("Location: \(internship.job_location ?? "")")
                    Text("Work Mode: \(internship.work_mode ?? "")")
                    Text("Min CGPA: \(internship.min_cgpa ?? 0, specifier: "%.2f")")
                    Text("Semester: \(internship.Required_Semester ?? 0)")
                }

                Divider()

                Text("Required Skills:")
                    .font(.headline)

                ForEach(internship.Skills ?? [], id: \.skill_name) { skill in
                    Text("• \(skill.skill_name) (\(skill.required_count))")
                }

                Divider().padding(.vertical)

                // APPROVE BUTTON
                Button(action: approve) {
                    Text(approving ? "Approving..." : "Approve")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }.disabled(approving)

                // REJECT BUTTON
                Button(action: reject) {
                    Text(rejecting ? "Rejecting..." : "Reject")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }.disabled(rejecting)

                if let msg = message {
                    Text(msg)
                        .foregroundColor(.blue)
                        .padding(.top)
                }
            }
            .padding()
        }
        .navigationTitle("Internship Detail")
    }

    // MARK: Approve
    func approve() {
        approving = true

        let body = ["ad_id": 10] // replace with real AD ID
        sendPost(url: "\(apiBase)/api/AD/approve/\(internship.jobintern_id)", body: body)
    }

    // MARK: Reject
    func reject() {
        rejecting = true

        let body = ["rejection_reason": "Not suitable"]
        sendPost(url: "\(apiBase)/api/AD/reject/\(internship.jobintern_id)", body: body)
    }

    // MARK: POST Utility
    func sendPost(url: String, body: [String: Any]) {
        let jsonData = try! JSONSerialization.data(withJSONObject: body)

        var req = URLRequest(url: URL(string: url)!)
        req.httpMethod = "POST"
        req.addValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = jsonData

        URLSession.shared.dataTask(with: req) { data, _, _ in
            DispatchQueue.main.async {
                approving = false
                rejecting = false
                if let data = data {
                    message = String(data: data, encoding: .utf8)
                }
            }
        }.resume()
    }
}
