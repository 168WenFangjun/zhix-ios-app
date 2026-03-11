import Foundation

struct User: Codable, Identifiable {
    let id: Int
    let email: String
    let phone: String
    let nickname: String
    let avatar: String
    let role: String
    let isPremium: Bool
    let articleViewCount: Int
    let articleLikeCount: Int
    let loginCount: Int
    let favoriteCount: Int
    let publishedCount: Int
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id, email, phone, nickname, avatar, role
        case isPremium = "isPremium"
        case articleViewCount = "articleViewCount"
        case articleLikeCount = "articleLikeCount"
        case loginCount = "loginCount"
        case favoriteCount = "favoriteCount"
        case publishedCount = "publishedCount"
        case createdAt = "createdAt"
    }

    var isAdmin: Bool { role == "admin" }
    var displayName: String { nickname.isEmpty ? email : nickname }
}

struct Article: Codable, Identifiable {
    let id: Int
    let title: String
    let author: String
    let authorId: Int
    let coverImage: String
    let coverAudio: String
    let content: String
    let contentLink: String
    let excerpt: String
    let tags: [String]
    let isPaid: Bool
    let likes: Int
    let views: Int
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id, title, author, tags, content, excerpt, likes, views
        case authorId = "authorId"
        case coverImage = "coverImage"
        case coverAudio = "coverAudio"
        case contentLink = "contentLink"
        case isPaid = "isPaid"
        case createdAt = "createdAt"
    }
}

struct AuthResponse: Codable {
    let token: String
    let user: User
}

struct ErrorResponse: Codable {
    let error: String
}

struct RegisterRequest: Codable {
    let email: String
    let password: String
    let phone: String
    let nickname: String
}

struct PaymentResponse: Codable {
    let success: Bool
    let orderId: String
    let transactionId: String
    let status: String
}
