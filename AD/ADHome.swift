//
//import SwiftUI
//
//struct ADHome: View {
//    // Passed from Login screen
//    let userId: Int
//    let adId: Int
//    let email: String?
//
//    // Remove NavigationStack properties and use sheet navigation instead
//    @State private var selectedTab: Int = 0   // 0 = Home, 1 = Students, 2 = Companies
//    @State private var showingPending = false
//    @State private var showingApproved = false
//
//    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
//
//    var body: some View {
//        // Remove NavigationStack - use regular VStack
//        VStack(spacing: 0) {
//            header
//
//            ScrollView {
//                VStack(spacing: 24) {
//                    internshipManagementCard
//                }
//                .padding(.horizontal, 16)
//                .padding(.top, 24)
//            }
//
//            bottomTabBar
//        }
//        .background(Color(white: 0.97).ignoresSafeArea())
//        // Use sheets for navigation instead of NavigationStack
//        .sheet(isPresented: $showingPending) {
//            PendingInternshipsView()
//        }
//        .sheet(isPresented: $showingApproved) {
//            ApprovedInternshipsView()
//        }
//    }
//
//    // Header View
//    private var header: some View {
//        HStack {
//            Button {} label: {
//                Image(systemName: "line.3.horizontal")
//                    .font(.system(size: 22, weight: .medium))
//                    .foregroundColor(.black)
//            }
//
//            Spacer()
//
//            Text("Assistant Director Home")
//                .font(.system(size: 18, weight: .semibold))
//                .foregroundColor(.black)
//
//            Spacer()
//
//            ZStack {
//                Circle()
//                    .fill(Color.mint)
//                    .frame(width: 36, height: 36)
//
//                Text("AD")
//                    .font(.system(size: 14, weight: .bold))
//                    .foregroundColor(.white)
//            }
//        }
//        .padding(.horizontal, 16)
//        .padding(.vertical, 12)
//        .background(Color.white)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    // Internship Management Card
//    private var internshipManagementCard: some View {
//        VStack(alignment: .leading, spacing: 16) {
//            VStack(alignment: .leading, spacing: 4) {
//                Text("Internship Management")
//                    .font(.system(size: 16, weight: .semibold))
//                    .foregroundColor(Color.blue)
//                Divider()
//            }
//
//            VStack(spacing: 12) {
//                Image(systemName: "graduationcap.circle.fill")
//                    .resizable()
//                    .scaledToFit()
//                    .frame(width: 80, height: 80)
//                    .foregroundColor(Color.blue)
//
//                Text("Internship")
//                    .font(.system(size: 28, weight: .semibold))
//                    .foregroundColor(.black)
//            }
//            .frame(maxWidth: .infinity)
//
//            VStack(spacing: 12) {
//                Button {
//                    showingPending = true
//                } label: {
//                    HStack {
//                        Image(systemName: "doc.text.magnifyingglass")
//                        Text("Pending Approvals")
//                            .font(.system(size: 15, weight: .semibold))
//                    }
//                    .foregroundColor(.white)
//                    .frame(maxWidth: .infinity)
//                    .padding(.vertical, 10)
//                }
//                .background(Color.orange)
//                .cornerRadius(8)
//
//                Button {
//                    showingApproved = true
//                } label: {
//                    HStack {
//                        Image(systemName: "checkmark.circle")
//                        Text("Approved Internships")
//                            .font(.system(size: 15, weight: .semibold))
//                    }
//                    .foregroundColor(.white)
//                    .frame(maxWidth: .infinity)
//                    .padding(.vertical, 10)
//                }
//                .background(Color.mint)
//                .cornerRadius(8)
//            }
//        }
//        .padding(16)
//        .background(Color.white)
//        .cornerRadius(16)
//        .shadow(color: Color.black.opacity(0.06), radius: 5, y: 3)
//    }
//
//    // Bottom Tab Bar
//    private var bottomTabBar: some View {
//        HStack {
//            tabItem(index: 0, systemName: "house.fill", title: "Home")
//            Spacer()
//            tabItem(index: 1, systemName: "graduationcap.fill", title: "Students")
//            Spacer()
//            tabItem(index: 2, systemName: "building.2.fill", title: "Companies")
//        }
//        .padding(.horizontal, 32)
//        .padding(.top, 8)
//        .padding(.bottom, 10)
//        .background(Color.white.shadow(color: Color.black.opacity(0.05), radius: 4, y: -2))
//    }
//
//    private func tabItem(index: Int, systemName: String, title: String) -> some View {
//        Button {
//            selectedTab = index
//        } label: {
//            VStack(spacing: 4) {
//                Image(systemName: systemName)
//                    .font(.system(size: 20))
//                    .foregroundColor(selectedTab == index ? Color.mint : Color.gray)
//
//                Text(title)
//                    .font(.system(size: 11))
//                    .foregroundColor(selectedTab == index ? Color.mint : Color.gray)
//            }
//        }
//    }
//}
//
//// Placeholder views for Pending and Approved Internships
////struct PendingInternshipsView: View {
////    var body: some View {
////        NavigationView {
////            VStack {
////                Text("Pending Internships")
////                    .font(.title)
////                    .padding()
////                // Add your pending internships content here
////                Spacer()
////            }
////            .navigationBarTitleDisplayMode(.inline)
////            .toolbar {
////                ToolbarItem(placement: .navigationBarLeading) {
////                    Button("Back") {
////                        // This will automatically dismiss the sheet
////                    }
////                }
////            }
////        }
////    }
////}
////
////struct ApprovedInternshipsView: View {
////    var body: some View {
////        NavigationView {
////            VStack {
////                Text("Approved Internships")
////                    .font(.title)
////                    .padding()
////                // Add your approved internships content here
////                Spacer()
////            }
////            .navigationBarTitleDisplayMode(.inline)
////            .toolbar {
////                ToolbarItem(placement: .navigationBarLeading) {
////                    Button("Back") {
////                        // This will automatically dismiss the sheet
////                    }
////                }
////            }
////        }
////    }
////}
//
//struct ADHome_Previews: PreviewProvider {
//    static var previews: some View {
//        ADHome(userId: 1, adId: 10, email: "ad@example.com")
//    }
//}


//import SwiftUI
//
//struct ADHome: View {
//    // Passed from Login screen
//    let userId: Int
//    let adId: Int
//    let email: String?
//
//    @State private var selectedTab: Int = 0   // 0 = Home, 1 = Students, 2 = Companies
//    @State private var showingPending = false
//    @State private var showingApproved = false
//    @State private var showingMenu = false
//    @Environment(\.dismiss) private var dismiss
//
//    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"
//
//    var body: some View {
//        ZStack {
//            // Main Content
//            VStack(spacing: 0) {
//                header
//
//                ScrollView {
//                    VStack(spacing: 24) {
//                        internshipManagementCard
//                    }
//                    .padding(.horizontal, 16)
//                    .padding(.top, 24)
//                }
//
//                bottomTabBar
//            }
//            .background(Color(white: 0.97).ignoresSafeArea())
//            .offset(x: showingMenu ? 250 : 0)
//            .animation(.easeInOut(duration: 0.3), value: showingMenu)
//            .disabled(showingMenu)
//
//            // Side Menu
//            if showingMenu {
//                Color.black.opacity(0.3)
//                    .ignoresSafeArea()
//                    .onTapGesture {
//                        withAnimation {
//                            showingMenu = false
//                        }
//                    }
//
//                sideMenu
//                    .transition(.move(edge: .leading))
//            }
//        }
//        // Use sheets for navigation instead of NavigationStack
//        .sheet(isPresented: $showingPending) {
//            PendingInternshipsView(adId: 2)
//        }
//        .sheet(isPresented: $showingApproved) {
//            ApprovedInternshipsView()
//        }
//        .navigationBarBackButtonHidden(true)  // This removes the back button from the navigation bar
//    }
//
//    // Header View
//    private var header: some View {
//        HStack {
//            Button {
//                withAnimation {
//                    showingMenu.toggle()
//                }
//            } label: {
//                Image(systemName: "line.3.horizontal")
//                    .font(.system(size: 22, weight: .medium))
//                    .foregroundColor(.black)
//            }
//
//            Spacer()
//
//            Text("Assistant Director Home")
//                .font(.system(size: 18, weight: .semibold))
//                .foregroundColor(.black)
//
//            Spacer()
//        }
//        .padding(.horizontal, 16)
//        .padding(.vertical, 12)
//        .background(Color.white)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//    }
//
//    // Side Menu
//    private var sideMenu: some View {
//        VStack(alignment: .leading, spacing: 0) {
//            // Header with user info
//            VStack(alignment: .leading, spacing: 8) {
//                HStack {
//                    Image(systemName: "person.circle.fill")
//                        .font(.system(size: 50))
//                        .foregroundColor(.mint)
//
//                    VStack(alignment: .leading, spacing: 4) {
//                        Text("Assistant Director")
//                            .font(.title3.bold())
//                            .foregroundColor(.white)
//                        Text(email ?? "No email")
//                            .font(.caption)
//                            .foregroundColor(.white.opacity(0.8))
//                    }
//
//                    Spacer()
//                }
//                .padding(.horizontal, 20)
//                .padding(.top, 60)
//                .padding(.bottom, 20)
//            }
//            .background(Color.mint)
//
//            // Menu Items: Only "Logout"
//            ScrollView {
//                VStack(alignment: .leading, spacing: 0) {
//                    // Actions Section
//                    VStack(alignment: .leading, spacing: 0) {
//                        Text("ACTIONS")
//                            .font(.caption)
//                            .fontWeight(.semibold)
//                            .foregroundColor(.gray)
//                            .padding(.horizontal, 20)
//                            .padding(.top, 20)
//                            .padding(.bottom, 8)
//
//                        // Logout Action
//                        MenuRow(icon: "rectangle.portrait.and.arrow.right", title: "Logout", color: .red) {
//                            logout()
//                        }
//                    }
//                }
//                .background(Color.white)
//            }
//            .background(Color.white)
//        }
//        .frame(width: 300)
//        .frame(maxHeight: .infinity)
//        .background(Color.white)
//        .edgesIgnoringSafeArea(.vertical)
//        .frame(maxWidth: .infinity, alignment: .leading)
//    }
//
//
//    // Internship Management Card
//    private var internshipManagementCard: some View {
//        VStack(alignment: .leading, spacing: 16) {
//            VStack(alignment: .leading, spacing: 4) {
//                Text("Internship Management")
//                    .font(.system(size: 16, weight: .semibold))
//                    .foregroundColor(Color.blue)
//                Divider()
//            }
//
//            VStack(spacing: 12) {
//                Image(systemName: "graduationcap.circle.fill")
//                    .resizable()
//                    .scaledToFit()
//                    .frame(width: 80, height: 80)
//                    .foregroundColor(Color.blue)
//
//                Text("Internship")
//                    .font(.system(size: 28, weight: .semibold))
//                    .foregroundColor(.black)
//            }
//            .frame(maxWidth: .infinity)
//
//            VStack(spacing: 12) {
//                Button {
//                    showingPending = true
//                } label: {
//                    HStack {
//                        Image(systemName: "doc.text.magnifyingglass")
//                        Text("Pending Approvals")
//                            .font(.system(size: 15, weight: .semibold))
//                    }
//                    .foregroundColor(.white)
//                    .frame(maxWidth: .infinity)
//                    .padding(.vertical, 10)
//                }
//                .background(Color.orange)
//                .cornerRadius(8)
//
//                Button {
//                    showingApproved = true
//                } label: {
//                    HStack {
//                        Image(systemName: "checkmark.circle")
//                        Text("Approved Internships")
//                            .font(.system(size: 15, weight: .semibold))
//                    }
//                    .foregroundColor(.white)
//                    .frame(maxWidth: .infinity)
//                    .padding(.vertical, 10)
//                }
//                .background(Color.mint)
//                .cornerRadius(8)
//            }
//        }
//        .padding(16)
//        .background(Color.white)
//        .cornerRadius(16)
//        .shadow(color: Color.black.opacity(0.06), radius: 5, y: 3)
//    }
//
//    // Bottom Tab Bar
//    private var bottomTabBar: some View {
//        HStack {
//            tabItem(index: 0, systemName: "house.fill", title: "Home")
//            Spacer()
//            tabItem(index: 1, systemName: "graduationcap.fill", title: "Students")
//            Spacer()
//            tabItem(index: 2, systemName: "building.2.fill", title: "Companies")
//        }
//        .padding(.horizontal, 32)
//        .padding(.top, 8)
//        .padding(.bottom, 10)
//        .background(Color.white.shadow(color: Color.black.opacity(0.05), radius: 4, y: -2))
//    }
//
//    private func tabItem(index: Int, systemName: String, title: String) -> some View {
//        Button {
//            selectedTab = index
//        } label: {
//            VStack(spacing: 4) {
//                Image(systemName: systemName)
//                    .font(.system(size: 20))
//                    .foregroundColor(selectedTab == index ? Color.mint : Color.gray)
//
//                Text(title)
//                    .font(.system(size: 11))
//                    .foregroundColor(selectedTab == index ? Color.mint : Color.gray)
//            }
//        }
//    }
//
//    // MARK: - Logout Function
//    private func logout() {
//        // Perform any cleanup here if needed
//        // Clear user data, tokens, etc.
//
//        withAnimation {
//            showingMenu = false
//        }
//
//        // Small delay to allow menu animation to complete
//        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
//            dismiss()  // Dismiss the current view (probably the home view or AD view)
//        }
//    }
//
//
//}
//
//// Menu Row Component
//struct MenuRow: View {
//    let icon: String
//    let title: String
//    let color: Color
//    let action: () -> Void
//
//    var body: some View {
//        Button(action: action) {
//            HStack {
//                Image(systemName: icon)
//                    .font(.system(size: 18))
//                    .foregroundColor(color)
//                    .frame(width: 24)
//
//                Text(title)
//                    .font(.body)
//                    .foregroundColor(.primary)
//                    .fontWeight(.medium)
//
//                Spacer()
//
//                Image(systemName: "chevron.right")
//                    .font(.caption)
//                    .foregroundColor(.gray)
//            }
//            .padding(.horizontal, 20)
//            .padding(.vertical, 12)
//        }
//        .background(Color.white)
//    }
//}
//
//
//
//
//
//// Placeholder views for Pending and Approved Internships
////struct PendingInternshipsView: View {
////    @Environment(\.dismiss) private var dismiss
////
////    var body: some View {
////        NavigationView {
////            VStack {
////                Text("Pending Internships")
////                    .font(.title)
////                    .padding()
////                // Add your pending internships content here
////                Spacer()
////            }
////            .navigationBarTitleDisplayMode(.inline)
////            .toolbar {
////                ToolbarItem(placement: .navigationBarLeading) {
////                    Button("Back") {
////                        dismiss()
////                    }
////                }
////            }
////        }
////    }
////}
//
////struct ApprovedInternshipsView: View {
////    @Environment(\.dismiss) private var dismiss
////
////    var body: some View {
////        NavigationView {
////            VStack {
////                Text("Approved Internships")
////                    .font(.title)
////                    .padding()
////                // Add your approved internships content here
////                Spacer()
////            }
////            .navigationBarTitleDisplayMode(.inline)
////            .toolbar {
////                ToolbarItem(placement: .navigationBarLeading) {
////                    Button("Back") {
////                        dismiss()
////                    }
////                }
////            }
////        }
////    }
////}
//
//struct ADHome_Previews: PreviewProvider {
//    static var previews: some View {
//        ADHome(userId: 1, adId: 10, email: "ad@example.com")
//    }
//}
//
//
import SwiftUI

struct ADHome: View {
    // Passed from Login screen
    let userId: Int
    let adId: Int
    let email: String?

    @State private var selectedTab: Int = 0   // 0 = Home, 1 = Students, 2 = Companies
    @State private var showingPending = false
    @State private var showingApproved = false
    @State private var showingMenu = false
    @Environment(\.dismiss) private var dismiss
    
    // Companies state
    @State private var companies: [Company] = []
    @State private var isLoadingCompanies = false
    @State private var showingCompaniesSheet = false
    
    // Joined students state
    @State private var showingJoinedStudents = false
    @State private var selectedCompany: Company?
    @State private var joinedStudents: [JoinedStudent] = []
    @State private var isLoadingJoinedStudents = false
    @State private var joinedStudentsError: String?

    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"

    var body: some View {
        ZStack {
            // Main Content
            VStack(spacing: 0) {
                header

                // Tab Content
                if selectedTab == 0 {
                    homeTabContent
                } else if selectedTab == 1 {
                    ADStudentsView(apiBase: apiBase)
                } else if selectedTab == 2 {
                    companiesTabContent
                }

                bottomTabBar
            }
            .background(Color(white: 0.97).ignoresSafeArea())
            .offset(x: showingMenu ? 250 : 0)
            .animation(.easeInOut(duration: 0.3), value: showingMenu)
            .disabled(showingMenu)
            
            // Side Menu
            if showingMenu {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation {
                            showingMenu = false
                        }
                    }
                
                sideMenu
                    .transition(.move(edge: .leading))
            }
        }
        // Use sheets for navigation
        .sheet(isPresented: $showingPending) {
            PendingInternshipsView(adId: adId)
        }
        .sheet(isPresented: $showingApproved) {
            ApprovedInternshipsView()
        }
        .sheet(isPresented: $showingCompaniesSheet) {
            CompaniesListView(companies: companies)
        }
        .sheet(isPresented: $showingJoinedStudents) {
            if let company = selectedCompany {
                JoinedStudentsView(
                    company: company,
                    students: joinedStudents,
                    isLoading: isLoadingJoinedStudents,
                    error: joinedStudentsError
                )
            }
        }
        .navigationBarBackButtonHidden(true)
    }

    // MARK: - Header View
    var header: some View {
        HStack {
            Button {
                withAnimation {
                    showingMenu.toggle()
                }
            } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(.black)
            }

            Spacer()

            Text(tabTitle)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.black)

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white)
        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
    }
    
    var tabTitle: String {
        switch selectedTab {
        case 0: return "Assistant Director Home"
        case 1: return "Students"
        case 2: return "Companies"
        default: return "Assistant Director Home"
        }
    }

    // MARK: - Side Menu
    var sideMenu: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header with user info
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.mint)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Assistant Director")
                            .font(.title3.bold())
                            .foregroundColor(.white)
                        Text(email ?? "No email")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)
                .padding(.bottom, 20)
            }
            .background(Color.mint)
            
            // Menu Items
            sideMenuContent
        }
        .frame(width: 300)
        .frame(maxHeight: .infinity)
        .background(Color.white)
        .edgesIgnoringSafeArea(.vertical)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    var sideMenuContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Actions Section
                VStack(alignment: .leading, spacing: 0) {
                    Text("ACTIONS")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.gray)
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .padding(.bottom, 8)
                    
                    // Logout Action
                    MenuRow(icon: "rectangle.portrait.and.arrow.right", title: "Logout", color: .red) {
                        logout()
                    }
                }
            }
            .background(Color.white)
        }
        .background(Color.white)
    }

    // MARK: - Tab Contents
    
    var homeTabContent: some View {
        ScrollView {
            VStack(spacing: 24) {
                internshipManagementCard
            }
            .padding(.horizontal, 16)
            .padding(.top, 24)
        }
    }
    
    var companiesTabContent: some View {
        VStack(spacing: 0) {
            // Action buttons
            HStack(spacing: 16) {
                Button(action: fetchCompanies) {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 16))
                        Text("Refresh")
                            .font(.system(size: 15, weight: .medium))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.blue)
                    .cornerRadius(8)
                }
                
                Button(action: {
                    showingCompaniesSheet = true
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "list.bullet")
                            .font(.system(size: 16))
                        Text("View All")
                            .font(.system(size: 15, weight: .medium))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.green)
                    .cornerRadius(8)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 24)
            .padding(.bottom, 16)
            
            if isLoadingCompanies {
                Spacer()
                ProgressView("Loading Companies...")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                Spacer()
            } else if companies.isEmpty {
                Spacer()
                emptyCompaniesView
                Spacer()
            } else {
                companiesList
            }
        }
        .onAppear {
            if companies.isEmpty {
                fetchCompanies()
            }
        }
    }
    
    var emptyCompaniesView: some View {
        VStack(spacing: 12) {
            Image(systemName: "building.2")
                .font(.system(size: 50))
                .foregroundColor(.gray)
            Text("No Companies Found")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.gray)
            Text("Tap 'Refresh' to load companies")
                .font(.system(size: 14))
                .foregroundColor(.gray.opacity(0.7))
        }
    }
    
    var companiesList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(companies) { company in
                    CompanyCard(company: company, onViewStudents: {
                        fetchJoinedStudents(for: company)
                    }, apiBase: apiBase)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 20)
        }
    }

    // MARK: - Internship Management Card
    var internshipManagementCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Internship Management")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color.blue)
                Divider()
            }

            VStack(spacing: 12) {
                Image(systemName: "graduationcap.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundColor(Color.blue)

                Text("Internship")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(.black)
            }
            .frame(maxWidth: .infinity)

            VStack(spacing: 12) {
                Button {
                    showingPending = true
                } label: {
                    HStack {
                        Image(systemName: "doc.text.magnifyingglass")
                        Text("Pending Approvals")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                }
                .background(Color.orange)
                .cornerRadius(8)

                Button {
                    showingApproved = true
                } label: {
                    HStack {
                        Image(systemName: "checkmark.circle")
                        Text("Approved Internships")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                }
                .background(Color.mint)
                .cornerRadius(8)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.06), radius: 5, y: 3)
    }

    // MARK: - Bottom Tab Bar
    var bottomTabBar: some View {
        HStack {
            tabItem(index: 0, systemName: "house.fill", title: "Home")
            Spacer()
            tabItem(index: 1, systemName: "graduationcap.fill", title: "Students")
            Spacer()
            tabItem(index: 2, systemName: "building.2.fill", title: "Companies")
        }
        .padding(.horizontal, 32)
        .padding(.top, 8)
        .padding(.bottom, 10)
        .background(Color.white.shadow(color: Color.black.opacity(0.05), radius: 4, y: -2))
    }

    func tabItem(index: Int, systemName: String, title: String) -> some View {
        Button {
            selectedTab = index
        } label: {
            VStack(spacing: 4) {
                Image(systemName: systemName)
                    .font(.system(size: 20))
                    .foregroundColor(selectedTab == index ? Color.mint : Color.gray)

                Text(title)
                    .font(.system(size: 11))
                    .foregroundColor(selectedTab == index ? Color.mint : Color.gray)
            }
        }
    }

    // MARK: - Functions
    
    func fetchCompanies() {
        isLoadingCompanies = true
        
        guard let url = URL(string: "\(apiBase)/api/AD/companies/all") else {
            print("Invalid URL")
            isLoadingCompanies = false
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                isLoadingCompanies = false
                
                if let error = error {
                    print("Error fetching companies: \(error.localizedDescription)")
                    return
                }
                
                guard let data = data else {
                    print("No data received")
                    return
                }
                
                do {
                    let decoded = try JSONDecoder().decode([Company].self, from: data)
                    self.companies = decoded
                    print("Successfully loaded \(decoded.count) companies")
                } catch {
                    print("Error decoding JSON: \(error)")
                    if let responseString = String(data: data, encoding: .utf8) {
                        print("Raw response: \(responseString)")
                    }
                }
            }
        }.resume()
    }
    
    func fetchJoinedStudents(for company: Company) {
        selectedCompany = company
        isLoadingJoinedStudents = true
        joinedStudentsError = nil
        joinedStudents = []
        
        guard let url = URL(string: "\(apiBase)/api/AD/company/joinedstudents/\(company.id)") else {
            isLoadingJoinedStudents = false
            joinedStudentsError = "Invalid URL"
            showingJoinedStudents = true
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                isLoadingJoinedStudents = false
                
                if let error = error {
                    joinedStudentsError = "Network error: \(error.localizedDescription)"
                    print("Error fetching joined students: \(error.localizedDescription)")
                    showingJoinedStudents = true
                    return
                }
                
                guard let data = data else {
                    joinedStudentsError = "No data received from server"
                    print("No data received")
                    showingJoinedStudents = true
                    return
                }
                
                do {
                    let apiResponse = try JSONDecoder().decode(JoinedStudentsAPIResponse.self, from: data)
                    
                    if apiResponse.success {
                        self.joinedStudents = apiResponse.data
                        print("Successfully loaded \(apiResponse.data.count) joined students for \(company.name)")
                    } else {
                        joinedStudentsError = apiResponse.message
                    }
                    
                } catch {
                    joinedStudentsError = "Error parsing response: \(error.localizedDescription)"
                    print("Error decoding JSON: \(error)")
                    
                    if let responseString = String(data: data, encoding: .utf8) {
                        print("Raw response: \(responseString)")
                    }
                }
                
                showingJoinedStudents = true
            }
        }.resume()
    }
    
    // MARK: - Logout Function
    func logout() {
        withAnimation {
            showingMenu = false
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            dismiss()
        }
    }
}

// MARK: - Menu Row Component
struct MenuRow: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(color)
                    .frame(width: 24)
                
                Text(title)
                    .font(.body)
                    .foregroundColor(.primary)
                    .fontWeight(.medium)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .background(Color.white)
    }
}

struct ADHome_Previews: PreviewProvider {
    static var previews: some View {
        ADHome(userId: 1, adId: 10, email: "ad@example.com")
    }
}
