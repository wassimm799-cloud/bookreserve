import Foundation
import Combine

enum ReservationStatus: String, CaseIterable {
    case pending = "Pending"
    case active = "Active"
    case returned = "Returned"
    case cancelled = "Cancelled"
}

struct AppNotification: Identifiable {
    let id: String
    let title: String
    let message: String
    var read: Bool
    let createdAt: String?
}

@MainActor
final class AppViewModel: ObservableObject {
    @Published var books: [BookDTO] = []
    @Published var reservations: [ReservationDTO] = []
    @Published var notifications: [AppNotification] = []
    @Published var user: UserDTO?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?
    @Published var searchText = ""
    @Published var selectedCategory = "All"
    @Published var selectedLanguage = "All"
    @Published var booksPage = 1
    @Published var booksTotalPages = 1
    @Published var isLoadingMore = false
    @Published var unreadNotificationCount = 0

    private let api: APIClient
    private var notificationTimer: Timer?

    init(api: APIClient) {
        self.api = api
        if api.token != nil {
            user = UserDTO(
                id: "",
                email: api.savedEmail ?? "",
                name: api.savedName,
                role: api.savedRole ?? "User",
                isVerified: true
            )
            startNotificationPolling()
        }
    }

    convenience init() {
        self.init(api: .shared)
    }

    var isAuthenticated: Bool {
        user != nil || api.token != nil
    }

    var isAdmin: Bool {
        user?.role == "Admin" || api.savedRole == "Admin"
    }

    var categories: [String] {
        let values = books.map(\.category).filter { !$0.isEmpty }
        return ["All"] + Array(Set(values)).sorted()
    }

    var languages: [String] {
        let values = books.compactMap(\.language).filter { !$0.isEmpty }
        let unique = Array(Set(values)).sorted()
        return ["All"] + unique
    }

    var featuredBooks: [BookDTO] {
        let featured = books.filter { $0.featured == true }
        return (featured.isEmpty ? Array(books.prefix(5)) : Array(featured.prefix(5)))
    }

    var popularBooks: [BookDTO] {
        books.sorted { ($0.rating ?? 0) > ($1.rating ?? 0) }
    }

    var visibleBooks: [BookDTO] {
        books.filter { book in
            let categoryMatches = selectedCategory == "All" || book.category == selectedCategory
            let languageMatches = selectedLanguage == "All" || book.language == selectedLanguage
            let searchMatches = searchText.isEmpty
                || book.title.localizedCaseInsensitiveContains(searchText)
                || book.author.localizedCaseInsensitiveContains(searchText)
                || book.category.localizedCaseInsensitiveContains(searchText)
            return categoryMatches && languageMatches && searchMatches
        }
    }

    // MARK: - Books

    func loadBooks() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let response = try await api.fetchBooks(
                search: searchText.isEmpty ? nil : searchText,
                category: selectedCategory == "All" ? nil : selectedCategory,
                language: selectedLanguage == "All" ? nil : selectedLanguage
            )
            books = response.data
            booksPage = response.page
            booksTotalPages = response.totalPages
            if api.token != nil {
                reservations = (try? await api.fetchReservations()) ?? reservations
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func loadMoreBooks() async {
        guard !isLoadingMore, booksPage < booksTotalPages else { return }
        isLoadingMore = true
        defer { isLoadingMore = false }
        do {
            let response = try await api.fetchBooks(
                search: searchText.isEmpty ? nil : searchText,
                category: selectedCategory == "All" ? nil : selectedCategory,
                language: selectedLanguage == "All" ? nil : selectedLanguage,
                page: booksPage + 1
            )
            books.append(contentsOf: response.data)
            booksPage = response.page
            booksTotalPages = response.totalPages
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func searchBooks() async {
        await loadBooks()
    }

    // MARK: - Auth

    func login(email: String, password: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let response = try await api.login(email: email, password: password)
            user = response.user
            await loadBooks()
            await loadReservations()
            startNotificationPolling()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func register(name: String, email: String, password: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let response = try await api.register(name: name, email: email, password: password)
            successMessage = response.message
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func verifyEmail(email: String, code: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let response = try await api.verifyEmail(email: email, code: code)
            user = response.user
            await loadBooks()
            await loadReservations()
            startNotificationPolling()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func resendVerification(email: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let response = try await api.resendVerification(email: email)
            successMessage = response.message
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func forgotPassword(email: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let response = try await api.forgotPassword(email: email)
            successMessage = response.message
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func resetPassword(email: String, code: String, newPassword: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let response = try await api.resetPassword(email: email, code: code, newPassword: newPassword)
            successMessage = response.message
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func logout() {
        stopNotificationPolling()
        api.clearSession()
        user = nil
        books = []
        reservations = []
        notifications = []
        unreadNotificationCount = 0
        searchText = ""
        selectedCategory = "All"
        selectedLanguage = "All"
    }

    // MARK: - Reservations

    func loadReservations() async {
        guard api.token != nil else { return }
        do {
            reservations = try await api.fetchReservations()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func reserve(_ book: BookDTO) async {
        let hasActiveReservation = reservations.contains { reservation in
            guard reservation.book?.id == book.id else { return false }
            let status = reservation.status.lowercased()
            return status != "returned" && status != "cancelled"
        }
        guard !book.availability.localizedCaseInsensitiveContains("reserved"), !hasActiveReservation else {
            errorMessage = "This book is already reserved."
            return
        }

        isLoading = true
        defer { isLoading = false }
        do {
            let reservation = try await api.createReservation(bookId: book.id)
            reservations.insert(reservation, at: 0)
            if let index = books.firstIndex(where: { $0.id == book.id }) {
                books[index] = BookDTO(
                    id: book.id,
                    title: book.title,
                    author: book.author,
                    category: book.category,
                    description: book.description,
                    availability: "Reserved",
                    coverImage: book.coverImage,
                    featured: book.featured,
                    rating: book.rating,
                    language: book.language,
                    isbn: book.isbn,
                    publishedDate: book.publishedDate,
                    pageCount: book.pageCount
                )
            }
            successMessage = "Reservation requested for \(book.title)."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateReservationStatus(reservationId: String, status: ReservationStatus) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let updated = try await api.updateReservationStatus(id: reservationId, status: status.rawValue)
            if let index = reservations.firstIndex(where: { $0.id == reservationId }) {
                reservations[index] = updated
            }
            if let bookId = updated.book?.id {
                let availability = (status == .returned || status == .cancelled) ? "Available" : "Reserved"
                if let bookIndex = books.firstIndex(where: { $0.id == bookId }) {
                    let b = books[bookIndex]
                    books[bookIndex] = BookDTO(
                        id: b.id, title: b.title, author: b.author,
                        category: b.category, description: b.description,
                        availability: availability, coverImage: b.coverImage,
                        featured: b.featured, rating: b.rating, language: b.language,
                        isbn: b.isbn, publishedDate: b.publishedDate, pageCount: b.pageCount
                    )
                }
            }
            successMessage = "Reservation updated to \(status.rawValue)."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func cancelReservation(reservationId: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let updated = try await api.cancelReservation(id: reservationId)
            if let index = reservations.firstIndex(where: { $0.id == reservationId }) {
                reservations[index] = updated
            }
            if let bookId = updated.book?.id,
               let bookIndex = books.firstIndex(where: { $0.id == bookId }) {
                let b = books[bookIndex]
                books[bookIndex] = BookDTO(
                    id: b.id, title: b.title, author: b.author,
                    category: b.category, description: b.description,
                    availability: "Available", coverImage: b.coverImage,
                    featured: b.featured, rating: b.rating, language: b.language,
                    isbn: b.isbn, publishedDate: b.publishedDate, pageCount: b.pageCount
                )
            }
            successMessage = "Reservation cancelled."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Admin Books

    func createBook(
        title: String,
        author: String,
        category: String,
        description: String,
        availability: String,
        imageData: Data?,
        imageFileName: String?,
        imageMimeType: String?
    ) async {
        isLoading = true
        defer { isLoading = false }
        do {
            var coverURL: String?
            if let imageData {
                let upload = try await api.uploadCover(
                    data: imageData,
                    fileName: imageFileName ?? "book-cover.jpg",
                    mimeType: imageMimeType ?? "image/jpeg"
                )
                coverURL = upload.url
            }
            let book = try await api.createBook(
                CreateBookRequest(
                    title: title,
                    author: author,
                    category: category,
                    description: description,
                    availability: availability,
                    coverImage: coverURL
                )
            )
            books.insert(book, at: 0)
            successMessage = "Book created successfully."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateBook(
        bookId: String,
        title: String,
        author: String,
        category: String,
        description: String,
        availability: String,
        imageData: Data?,
        imageFileName: String?,
        imageMimeType: String?,
        existingCoverImage: String?
    ) async {
        isLoading = true
        defer { isLoading = false }
        do {
            var coverURL = existingCoverImage
            if let imageData {
                let upload = try await api.uploadCover(
                    data: imageData,
                    fileName: imageFileName ?? "book-cover.jpg",
                    mimeType: imageMimeType ?? "image/jpeg"
                )
                coverURL = upload.url
            }
            let updated = try await api.updateBook(
                id: bookId,
                CreateBookRequest(
                    title: title,
                    author: author,
                    category: category,
                    description: description,
                    availability: availability,
                    coverImage: coverURL
                )
            )
            if let index = books.firstIndex(where: { $0.id == bookId }) {
                books[index] = updated
            }
            successMessage = "Book updated successfully."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteBook(bookId: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            _ = try await api.deleteBook(id: bookId)
            books.removeAll { $0.id == bookId }
            successMessage = "Book deleted."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Notifications

    func loadNotifications() async {
        guard api.token != nil else { return }
        do {
            let dtos = try await api.fetchNotifications()
            notifications = dtos.map {
                AppNotification(id: $0.id, title: $0.title, message: $0.message, read: $0.read, createdAt: $0.createdAt)
            }
            unreadNotificationCount = notifications.filter { !$0.read }.count
        } catch {
            // silent
        }
    }

    func markAllNotificationsRead() async {
        guard api.token != nil else { return }
        do {
            _ = try await api.markAllNotificationsRead()
            for i in notifications.indices {
                notifications[i].read = true
            }
            unreadNotificationCount = 0
        } catch {
            // silent
        }
    }

    func startNotificationPolling() {
        stopNotificationPolling()
        Task { await loadNotifications() }
        notificationTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                await self?.loadNotifications()
            }
        }
    }

    func stopNotificationPolling() {
        notificationTimer?.invalidate()
        notificationTimer = nil
    }
}
