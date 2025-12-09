import SwiftUI

// MARK: - Models

struct StudentNotification: Codable, Identifiable {
    var id: Int { notification_id ?? Int.random(in: 1...Int.max) }

    let notification_id: Int?
    let notification_title: String?
    let message: String?
    let sent_datetime: String?
    let notification_status: String?
    let student_name: String?
}

// MARK: - View

struct StudentNotificationsView: View {
    let regNo: String
    let email: String?

    private let apiBase = "http://10.211.55.6/ILOMSAppWebApi"

    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var notifications: [StudentNotification] = []
    @State private var searchText = ""
    @State private var selectedFilter: NotificationFilter = .all

    enum NotificationFilter: String, CaseIterable, Identifiable {
        case all = "All"
        case upcoming = "Upcoming"
        case completed = "Completed"
        case rejected = "Rejected"
        case hired = "Hired"
        case cancelled = "Cancelled"

        var id: String { rawValue }
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            searchAndFilter
            content
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .task {
            await fetchNotifications()
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                VStack(spacing: 2) {
                    Text("Notifications")
                        .font(.system(size: 18, weight: .semibold))
                    Text("Interview updates")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                Spacer()

                Circle()
                    .fill(Color.mint)
                    .frame(width: 32, height: 32)
                    .overlay(
                        Text(studentInitial)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                    )
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Divider()
        }
        .background(Color.white)
    }

    private var studentInitial: String {
        if let email = email, let first = email.first {
            return String(first).uppercased()
        }
        if let first = regNo.first {
            return String(first).uppercased()
        }
        return "S"
    }

    // MARK: - Search & Filter

    private var searchAndFilter: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                    .font(.system(size: 14))

                TextField("Search company, role, or status", text: $searchText)
                    .font(.system(size: 14))

                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 36)
            .background(Color.white)
            .cornerRadius(8)
            .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(NotificationFilter.allCases) { filter in
                        StudentFilterChip(title: filter.rawValue,
                                          isSelected: selectedFilter == filter) {
                            selectedFilter = filter
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 8)
        }
        .padding(.top, 12)
        .background(Color.white)
    }

    // MARK: - Content

    private var content: some View {
        Group {
            if isLoading {
                VStack {
                    Spacer()
                    ProgressView("Loading updates...")
                    Spacer()
                }
            } else if let errorMessage = errorMessage {
                VStack(spacing: 16) {
                    Spacer()
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 48))
                        .foregroundColor(.orange)
                    Text(errorMessage)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                    Button("Retry") {
                        Task { await fetchNotifications() }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    Spacer()
                }
                .padding()
            } else if filteredNotifications.isEmpty {
                VStack(spacing: 12) {
                    Spacer()
                    Image(systemName: "bell.slash")
                        .font(.system(size: 52))
                        .foregroundColor(.gray)
                    Text("No notifications yet")
                        .font(.system(size: 17, weight: .semibold))
                    Text("Scheduled interviews, rejections, and hiring confirmations will appear here.")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                    Button("Refresh") {
                        Task { await fetchNotifications() }
                    }
                    .buttonStyle(.bordered)
                    .tint(.blue)
                    Spacer()
                }
                .padding()
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredNotifications) { notification in
                            notificationCard(notification)
                                .padding(.horizontal, 16)
                        }
                    }
                    .padding(.vertical, 14)
                }
            }
        }
    }

    private func notificationCard(_ item: StudentNotification) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                statusBadge(item.notification_status ?? "info")

                VStack(alignment: .leading, spacing: 4) {
                    Text(item.notification_title ?? "Notification")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(2)

                    Text(item.student_name ?? "")
                        .font(.system(size: 12))
                        .foregroundColor(.blue)
                        .lineLimit(1)

                    Text(item.message ?? "")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                        .lineLimit(3)
                }

                Spacer()
            }

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                if let date = item.sent_datetime {
                    HStack(spacing: 6) {
                        Image(systemName: "calendar")
                        Text(formatDate(date))
                    }
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                }
            }
        }
        .padding(14)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 3, y: 1)
    }

    // MARK: - Helpers

    private var filteredNotifications: [StudentNotification] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        let filteredBySearch: [StudentNotification]
        if query.isEmpty {
            filteredBySearch = notifications
        } else {
            filteredBySearch = notifications.filter {
                ($0.notification_title ?? "").lowercased().contains(query) ||
                ($0.message ?? "").lowercased().contains(query) ||
                ($0.notification_status ?? "").lowercased().contains(query)
            }
        }

        switch selectedFilter {
        case .all:
            return filteredBySearch
        case .upcoming:
            return filteredBySearch.filter { ($0.notification_status ?? "").lowercased() == "scheduled" }
        case .completed:
            return filteredBySearch.filter { ($0.notification_status ?? "").lowercased() == "completed" }
        case .rejected:
            return filteredBySearch.filter { ($0.notification_status ?? "").lowercased() == "rejected" }
        case .hired:
            return filteredBySearch.filter { ($0.notification_status ?? "").lowercased() == "hired" || ($0.notification_status ?? "").lowercased() == "accepted" }
        case .cancelled:
            return filteredBySearch.filter { ($0.notification_status ?? "").lowercased() == "cancelled" }
        }
    }

    private func statusBadge(_ status: String) -> some View {
        let normalized = status.lowercased()
        let config: (text: String, color: Color) = {
            switch normalized {
            case "scheduled":
                return ("Scheduled", .blue)
            case "completed":
                return ("Completed", .gray)
            case "rejected":
                return ("Rejected", .red)
            case "hired", "accepted":
                return ("Hired", .green)
            case "cancelled":
                return ("Cancelled", .orange)
            case "unread":
                return ("Unread", .blue)
            case "read":
                return ("Read", .gray)
            default:
                return (status.capitalized, .gray)
            }
        }()

        return Text(config.text)
            .font(.system(size: 11, weight: .semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(config.color.opacity(0.15))
            .foregroundColor(config.color)
            .cornerRadius(8)
    }

    private func defaultLogo(_ name: String?) -> some View {
        let initial = name?.first.map { String($0).uppercased() } ?? "C"
        let colors: [Color] = [.blue, .green, .orange, .purple, .red, .indigo, .mint, .pink]
        let color = colors.randomElement() ?? .blue

        return Circle()
            .fill(color.opacity(0.85))
            .frame(width: 40, height: 40)
            .overlay(
                Text(initial)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
            )
    }

    private func formatDate(_ raw: String) -> String {
        let input = DateFormatter()
        input.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        input.locale = Locale(identifier: "en_US_POSIX")

        let output = DateFormatter()
        output.dateFormat = "MMM d, yyyy, h:mm a"

        if let date = input.date(from: raw) {
            return output.string(from: date)
        }
        return raw
    }

    // MARK: - API

    @MainActor
    private func fetchNotifications() async {
        isLoading = true
        errorMessage = nil

        defer { isLoading = false }

        // API: /api/student/notifications/{regNo}
        guard let url = URL(string: "\(apiBase)/api/student/notifications/\(regNo)") else {
            errorMessage = "Invalid notifications URL"
            return
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)

            if let http = response as? HTTPURLResponse,
               !(200...299).contains(http.statusCode) {
                errorMessage = "Server error: \(http.statusCode)"
                return
            }

            struct NotificationsResponse: Codable {
                let success: Bool?
                let notifications: [StudentNotification]?
            }

            let decoded = try JSONDecoder().decode(NotificationsResponse.self, from: data)
            notifications = decoded.notifications ?? []
        } catch {
            errorMessage = "Failed to load notifications: \(error.localizedDescription)"
        }
    }
}

// MARK: - Filter Chip

private struct StudentFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue.opacity(0.15) : Color.gray.opacity(0.15))
                .foregroundColor(isSelected ? .blue : .gray)
                .cornerRadius(12)
        }
    }
}

