import Foundation
import Security

// MARK: - Keychain helper

private enum Keychain {
    static func save(_ value: String, forKey key: String) {
        let data = Data(value.utf8)
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrAccount: key,
            kSecAttrService: "com.bookreserve.app"
        ]
        SecItemDelete(query as CFDictionary)
        var addQuery = query
        addQuery[kSecValueData] = data
        SecItemAdd(addQuery as CFDictionary, nil)
    }

    static func load(forKey key: String) -> String? {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrAccount: key,
            kSecAttrService: "com.bookreserve.app",
            kSecReturnData: true,
            kSecMatchLimit: kSecMatchLimitOne
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func delete(forKey key: String) {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrAccount: key,
            kSecAttrService: "com.bookreserve.app"
        ]
        SecItemDelete(query as CFDictionary)
    }
}

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case server(String)
    case decoding

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL."
        case .invalidResponse:
            return "Invalid server response."
        case .server(let message):
            return message
        case .decoding:
            return "Unable to read server response."
        }
    }
}

final class APIClient {
    static let shared = APIClient()

    private let baseURL = URL(string: "http://localhost:3000")!
    private let tokenKey = "bookreserve.authToken"
    private let userRoleKey = "bookreserve.userRole"
    private let userNameKey = "bookreserve.userName"
    private let userEmailKey = "bookreserve.userEmail"
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()

    var token: String? {
        get { Keychain.load(forKey: tokenKey) }
        set {
            if let v = newValue { Keychain.save(v, forKey: tokenKey) }
            else { Keychain.delete(forKey: tokenKey) }
        }
    }

    var savedRole: String? {
        get { Keychain.load(forKey: userRoleKey) }
        set {
            if let v = newValue { Keychain.save(v, forKey: userRoleKey) }
            else { Keychain.delete(forKey: userRoleKey) }
        }
    }

    var savedName: String? {
        get { Keychain.load(forKey: userNameKey) }
        set {
            if let v = newValue { Keychain.save(v, forKey: userNameKey) }
            else { Keychain.delete(forKey: userNameKey) }
        }
    }

    var savedEmail: String? {
        get { Keychain.load(forKey: userEmailKey) }
        set {
            if let v = newValue { Keychain.save(v, forKey: userEmailKey) }
            else { Keychain.delete(forKey: userEmailKey) }
        }
    }

    func clearSession() {
        Keychain.delete(forKey: tokenKey)
        Keychain.delete(forKey: userRoleKey)
        Keychain.delete(forKey: userNameKey)
        Keychain.delete(forKey: userEmailKey)
    }

    // MARK: - Auth

    func login(email: String, password: String) async throws -> AuthResponse {
        let response: AuthResponse = try await send(
            path: "/auth/login",
            method: "POST",
            body: LoginRequest(email: email, password: password)
        )
        token = response.accessToken
        savedRole = response.user.role
        savedName = response.user.name
        savedEmail = response.user.email
        return response
    }

    func register(name: String, email: String, password: String) async throws -> MessageResponse {
        try await send(
            path: "/auth/register",
            method: "POST",
            body: RegisterRequest(email: email, name: name, password: password, role: "User")
        )
    }

    func verifyEmail(email: String, code: String) async throws -> AuthResponse {
        let response: AuthResponse = try await send(
            path: "/auth/verify-email",
            method: "POST",
            body: VerifyEmailRequest(email: email, code: code)
        )
        token = response.accessToken
        savedRole = response.user.role
        savedName = response.user.name
        savedEmail = response.user.email
        return response
    }

    func resendVerification(email: String) async throws -> MessageResponse {
        try await send(
            path: "/auth/resend-verification",
            method: "POST",
            body: ResendVerificationRequest(email: email)
        )
    }

    func forgotPassword(email: String) async throws -> MessageResponse {
        try await send(
            path: "/auth/forgot-password",
            method: "POST",
            body: ForgotPasswordRequest(email: email)
        )
    }

    func resetPassword(email: String, code: String, newPassword: String) async throws -> MessageResponse {
        try await send(
            path: "/auth/reset-password",
            method: "POST",
            body: ResetPasswordRequest(email: email, code: code, newPassword: newPassword)
        )
    }

    // MARK: - Books

    func fetchBooks(search: String? = nil, category: String? = nil, language: String? = nil, page: Int = 1, limit: Int = 100) async throws -> PaginatedBooksResponse {
        var components = URLComponents(url: baseURL.appending(path: "/books"), resolvingAgainstBaseURL: false)
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "limit", value: "\(limit)")
        ]
        if let search, !search.isEmpty {
            queryItems.append(URLQueryItem(name: "search", value: search))
        }
        if let category, !category.isEmpty, category != "All" {
            queryItems.append(URLQueryItem(name: "category", value: category))
        }
        if let language, !language.isEmpty, language != "All" {
            queryItems.append(URLQueryItem(name: "language", value: language))
        }
        components?.queryItems = queryItems
        guard let url = components?.url else { throw APIError.invalidURL }
        return try await send(url: url, method: "GET", bodyData: nil)
    }

    func createBook(_ request: CreateBookRequest) async throws -> BookDTO {
        try await send(path: "/books", method: "POST", body: request)
    }

    func updateBook(id: String, _ request: CreateBookRequest) async throws -> BookDTO {
        try await send(path: "/books/\(id)", method: "PUT", body: request)
    }

    func deleteBook(id: String) async throws -> BookDTO {
        try await send(url: baseURL.appending(path: "/books/\(id)"), method: "DELETE", bodyData: nil)
    }

    func uploadCover(data: Data, fileName: String, mimeType: String) async throws -> CoverUploadResponse {
        let boundary = "Boundary-\(UUID().uuidString)"
        var request = URLRequest(url: baseURL.appending(path: "/books/upload-cover"))
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        addAuthHeader(to: &request)

        var body = Data()
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"image\"; filename=\"\(fileName)\"\r\n")
        body.append("Content-Type: \(mimeType)\r\n\r\n")
        body.append(data)
        body.append("\r\n--\(boundary)--\r\n")

        return try await send(request: request, bodyData: body)
    }

    // MARK: - Reservations

    func fetchReservations() async throws -> [ReservationDTO] {
        try await send(url: baseURL.appending(path: "/reservations"), method: "GET", bodyData: nil)
    }

    func createReservation(bookId: String) async throws -> ReservationDTO {
        let dueDate = ISO8601DateFormatter().string(from: Date().addingTimeInterval(7 * 24 * 60 * 60))
        return try await send(
            path: "/reservations",
            method: "POST",
            body: CreateReservationRequest(bookId: bookId, dueDate: dueDate)
        )
    }

    func updateReservationStatus(id: String, status: String) async throws -> ReservationDTO {
        try await send(
            path: "/reservations/\(id)/status",
            method: "PATCH",
            body: UpdateReservationStatusRequest(status: status)
        )
    }

    func cancelReservation(id: String) async throws -> ReservationDTO {
        try await send(url: baseURL.appending(path: "/reservations/\(id)/cancel"), method: "POST", bodyData: nil)
    }

    // MARK: - Notifications

    func fetchNotifications() async throws -> [NotificationDTO] {
        try await send(url: baseURL.appending(path: "/notifications"), method: "GET", bodyData: nil)
    }

    func fetchUnreadCount() async throws -> UnreadCountResponse {
        try await send(url: baseURL.appending(path: "/notifications/unread-count"), method: "GET", bodyData: nil)
    }

    func markNotificationRead(id: String) async throws -> NotificationDTO {
        try await send(url: baseURL.appending(path: "/notifications/\(id)/read"), method: "PATCH", bodyData: nil)
    }

    func markAllNotificationsRead() async throws -> MessageResponse {
        try await send(url: baseURL.appending(path: "/notifications/read-all"), method: "POST", bodyData: nil)
    }

    // MARK: - Networking

    private func send<T: Decodable, Body: Encodable>(
        path: String,
        method: String,
        body: Body
    ) async throws -> T {
        let bodyData = try encoder.encode(body)
        var request = URLRequest(url: baseURL.appending(path: path))
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        addAuthHeader(to: &request)
        return try await send(request: request, bodyData: bodyData)
    }

    private func send<T: Decodable>(
        url: URL,
        method: String,
        bodyData: Data?
    ) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        addAuthHeader(to: &request)
        return try await send(request: request, bodyData: bodyData)
    }

    private func send<T: Decodable>(request: URLRequest, bodyData: Data?) async throws -> T {
        var request = request
        request.httpBody = bodyData
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else {
            throw APIError.server(parseServerMessage(from: data) ?? "Server error \(http.statusCode).")
        }
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decoding
        }
    }

    private func addAuthHeader(to request: inout URLRequest) {
        if let token, !token.isEmpty {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
    }

    private func parseServerMessage(from data: Data) -> String? {
        guard
            let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let message = object["message"]
        else {
            return nil
        }
        if let text = message as? String {
            return text
        }
        if let messages = message as? [String] {
            return messages.joined(separator: "\n")
        }
        return nil
    }
}

private extension Data {
    mutating func append(_ string: String) {
        append(Data(string.utf8))
    }
}
