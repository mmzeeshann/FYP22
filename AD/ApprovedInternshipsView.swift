//
//  ApprovedInternshipsView.swift
//  FYPILOMS
//
//  Created by Malik Zeeshan on 26/11/2025.
//

import SwiftUI

struct ApprovedInternshipsView: View {

    @State private var originalList: [ADInternshipModel] = []
    @State private var filteredList: [ADInternshipModel] = []

    @State private var searchText = ""
    @State private var selectedCompany: String = "All"

    @State private var companies: [String] = ["All"]

    @State private var isLoading = true
    let apiBase = "http://10.211.55.6/ILOMSAppWebApi"

    var body: some View {
        VStack {

            TextField("Search approved...", text: $searchText)
                .padding(10)
                .background(Color(.systemGray6))
                .cornerRadius(8)
                .padding(.horizontal)

            Menu {
                ForEach(companies, id: \.self) { c in
                    Button(c) { selectedCompany = c }
                }
            } label: {
                Text("Company: \(selectedCompany)")
                    .padding(6)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
            }
            .padding(.horizontal)

            if isLoading {
                ProgressView()
            } else {
                List(filteredList) { item in
                    NavigationLink(destination: InternshipDetailView(internship: item)) {

                        HStack {
                            AsyncImage(url: URL(string: "\(apiBase)\(item.CompanyLogo ?? "")")) { img in img.resizable() } placeholder: { Color.gray.opacity(0.3) }
                                .frame(width: 45, height: 45)
                                .clipShape(RoundedRectangle(cornerRadius: 8))

                            VStack(alignment: .leading) {
                                Text(item.jobintern_title)
                                    .font(.headline)

                                Text(item.CompanyName ?? "")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Approved Internships")
        .onAppear { fetchApproved() }
        .onChange(of: searchText) { _ in applyFilters() }
        .onChange(of: selectedCompany) { _ in applyFilters() }
    }

    func fetchApproved() {
        guard let url = URL(string: "\(apiBase)/api/AD/approved-internships") else { return }

        URLSession.shared.dataTask(with: url) { data, _, _ in
            if let data = data {
                struct Response: Decodable {
                    let Data: [ADInternshipModel]
                }

                if let decoded = try? JSONDecoder().decode(Response.self, from: data) {
                    DispatchQueue.main.async {
                        originalList = decoded.Data
                        filteredList = decoded.Data
                        companies = ["All"] + Array(Set(decoded.Data.compactMap { $0.CompanyName })).sorted()
                        isLoading = false
                    }
                }
            }
        }.resume()
    }

    func applyFilters() {
        filteredList = originalList.filter { i in

            if !searchText.isEmpty &&
                !i.jobintern_title.localizedCaseInsensitiveContains(searchText) &&
                !(i.CompanyName ?? "").localizedCaseInsensitiveContains(searchText) {
                return false
            }

            if selectedCompany != "All" &&
                selectedCompany != i.CompanyName {
                return false
            }

            return true
        }
    }
}
