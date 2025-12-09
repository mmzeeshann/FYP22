////
////  PendingInternshipsViewModel.swift
////  FYPILOMS
////
////  Created by Malik Zeeshan on 29/11/2025.
////
//
//import Foundation
//import SwiftUI
//import Combine
//
//class PendingInternshipsViewModel: ObservableObject {
//    @Published var approvalStatus: [Int: String] = [:]
//    @Published var filteredList: [ADInternshipModel] = []
//    @Published var isLoading = true
//    
//    // Method to approve internship
//    func approveInternship(id: Int) {
//        print("=== APPROVING INTERNSHIP ID: \(id) ===")
//        
//        // Immediately update the UI by setting local approval status
//        approvalStatus[id] = "approved"
//        print("UI Updated - approvalStatus: \(approvalStatus)")
//
//        // Create request to approve internship
//        guard let url = URL(string: "\(apiBase)/api/AD/approve/\(id)") else {
//            print("❌ Invalid URL for approval")
//            approvalStatus.removeValue(forKey: id)
//            return
//        }
//        
//        // Define request body
//        let request: [String: Any] = ["ad_id": 10] // Replace with actual AD ID
//        
//        var urlRequest = URLRequest(url: url)
//        urlRequest.httpMethod = "POST"
//        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
//        
//        do {
//            let jsonData = try JSONSerialization.data(withJSONObject: request, options: [])
//            urlRequest.httpBody = jsonData
//            print("Request body: \(String(data: jsonData, encoding: .utf8) ?? "Invalid JSON")")
//        } catch {
//            print("❌ Error encoding approval request: \(error)")
//            approvalStatus.removeValue(forKey: id)
//            return
//        }
//        
//        // Send the request
//        URLSession.shared.dataTask(with: urlRequest) { data, response, error in
//            DispatchQueue.main.async {
//                if let error = error {
//                    print("❌ Network error approving internship: \(error.localizedDescription)")
//                    self.approvalStatus.removeValue(forKey: id)
//                    return
//                }
//                
//                if let httpResponse = response as? HTTPURLResponse {
//                    print("Response status code: \(httpResponse.statusCode)")
//                    
//                    if let data = data, let responseString = String(data: data, encoding: .utf8) {
//                        print("Response body: \(responseString)")
//                    }
//                    
//                    if httpResponse.statusCode == 200 {
//                        print("✅ SUCCESS: Internship \(id) approved in database!")
//                        self.fetchPending()  // Refresh the list after approval
//                    } else {
//                        print("❌ Approval failed with status code: \(httpResponse.statusCode)")
//                        if let data = data, let responseString = String(data: data, encoding: .utf8) {
//                            print("Server response: \(responseString)")
//                        }
//                        self.approvalStatus.removeValue(forKey: id)
//                    }
//                }
//            }
//        }.resume()
//    }
//    
//    // Example function to fetch pending internships
//    func fetchPending() {
//        // Implement fetch logic here and update filteredList and isLoading
//        // Example code to fetch and update filteredList
//    }
//}
