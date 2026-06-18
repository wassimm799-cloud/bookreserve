import Foundation

// MARK: - Auth

struct LoginRequest: Encodable {
    let email: String
    let password: String
}

struct RegisterRequest: Encodable {
    let email: String
    let name: String
    let password: String
    let role: String
}

struct VerifyEmailRequest: Encodable {
    let email: String
    let code: String
}

struct ResendVerificationRequest: Encodable {
    let email: String
}

struct ForgotPasswordRequest: Encodable {
    let email: String
}

struct ResetPasswordRequest: Encodable {
    let email: String
    let code: String
    let newPassword: String
}

struct MessageResponse: Decodable {
    let message: String
}

struct AuthResponse: Decodable {
    let accessToken: String
    let user: UserDTO
}

struct UserDTO: Decodable, Equatable {
    let id: String
    let email: String
    let name: String?
    let role: String
    let isVerified: Bool

    private enum CodingKeys: String, CodingKey {
        case id
        case mongoId = "_id"
        case email
        case name
        case role
        case isVerified
    }

    init(id: String, email: String, name: String?, role: String, isVerified: Bool) {
        self.id = id
        self.email = email
        self.name = name
        self.role = role
        self.isVerified = isVerified
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(String.self, forKey: .id)
            ?? container.decode(String.self, forKey: .mongoId)
        email = try container.decode(String.self, forKey: .email)
        name = try container.decodeIfPresent(String.self, forKey: .name)
        role = try container.decode(String.self, forKey: .role)
        isVerified = try container.decode(Bool.self, forKey: .isVerified)
    }
}

// MARK: - Books

struct BookDTO: Identifiable, Decodable, Equatable {
    let id: String
    let title: String
    let author: String
    let category: String
    let description: String
    let availability: String
    let coverImage: String?
    let featured: Bool?
    let rating: Double?
    let language: String?
    let isbn: String?
    let publishedDate: String?
    let pageCount: Int?

    private enum CodingKeys: String, CodingKey {
        case id = "_id"
        case title
        case author
        case category
        case description
        case availability
        case coverImage
        case featured
        case rating
        case language
        case isbn
        case publishedDate
        case pageCount
    }
}

struct PaginatedBooksResponse: Decodable {
    let data: [BookDTO]
    let total: Int
    let page: Int
    let limit: Int
    let totalPages: Int
}

struct CreateBookRequest: Encodable {
    let title: String
    let author: String
    let category: String
    let description: String
    let availability: String
    let coverImage: String?
}

struct CoverUploadResponse: Decodable {
    let url: String
}

// MARK: - Reservations

struct ReservationDTO: Identifiable, Decodable {
    let id: String
    let book: BookDTO?
    let user: UserDTO?
    let status: String
    let dueDate: String?
    let createdAt: String?

    private enum CodingKeys: String, CodingKey {
        case id = "_id"
        case book
        case user
        case status
        case dueDate
        case createdAt
    }
}

struct CreateReservationRequest: Encodable {
    let bookId: String
    let dueDate: String
}

struct UpdateReservationStatusRequest: Encodable {
    let status: String
}

// MARK: - Notifications

struct NotificationDTO: Identifiable, Decodable {
    let id: String
    let title: String
    let message: String
    let type: String
    let read: Bool
    let createdAt: String?

    private enum CodingKeys: String, CodingKey {
        case id = "_id"
        case title
        case message
        case type
        case read
        case createdAt
    }
}

struct UnreadCountResponse: Decodable {
    let count: Int
}
