import Foundation

final class APIService {
    static let shared = APIService()

    private let baseURL: String
    private let paymentURL: String
    private let session: URLSession
    private let decoder: JSONDecoder

    private init() {
        baseURL = Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String
            ?? "https://api.zhix.club"
        paymentURL = Bundle.main.object(forInfoDictionaryKey: "PAYMENT_BASE_URL") as? String
            ?? "https://payment.zhix.club"

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        config.timeoutIntervalForResource = 30
        config.waitsForConnectivity = true
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        session = URLSession(configuration: config)

        decoder = JSONDecoder()
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        fmt.locale = Locale(identifier: "en_US_POSIX")
        decoder.dateDecodingStrategy = .formatted(fmt)
    }

    // MARK: - Auth

    func login(email: String, password: String) async throws -> AuthResponse {
        let body = ["email": email, "password": password]
        return try await request(path: "/api/auth/login", method: "POST", body: body, auth: false)
    }

    func register(email: String, password: String, phone: String, nickname: String) async throws -> AuthResponse {
        let body = RegisterRequest(email: email, password: password, phone: phone, nickname: nickname)
        return try await requestCodable(path: "/api/auth/register", method: "POST", body: body, auth: false)
    }

    // MARK: - Articles

    func fetchArticles(limit: Int = 20, offset: Int = 0) async throws -> [Article] {
        return try await request(path: "/api/articles?limit=\(limit)&offset=\(offset)", method: "GET", body: nil as [String: String]?, auth: true)
    }

    func fetchArticle(id: Int) async throws -> Article {
        return try await request(path: "/api/articles/\(id)", method: "GET", body: nil as [String: String]?, auth: true)
    }

    func searchArticles(query: String) async throws -> [Article] {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return try await request(path: "/api/articles?search=\(encoded)", method: "GET", body: nil as [String: String]?, auth: true)
    }

    func likeArticle(id: Int) async throws {
        let _: EmptyResponse = try await request(path: "/api/articles/\(id)/like", method: "POST", body: nil as [String: String]?, auth: true)
    }

    func checkFavorite(id: Int) async throws -> Bool {
        let result: [String: Bool] = try await request(path: "/api/articles/\(id)/favorite/check", method: "GET", body: nil as [String: String]?, auth: true)
        return result["isFavorited"] ?? false
    }

    func addFavorite(id: Int) async throws {
        let _: EmptyResponse = try await request(path: "/api/articles/\(id)/favorite", method: "POST", body: nil as [String: String]?, auth: true)
    }

    func removeFavorite(id: Int) async throws {
        let _: EmptyResponse = try await request(path: "/api/articles/\(id)/favorite", method: "DELETE", body: nil as [String: String]?, auth: true)
    }

    // MARK: - Payment

    func processApplePayment(tokenData: Data, amount: Double, productType: String, productId: Int, orderId: String) async throws -> PaymentResponse {
        let body: [String: Any] = [
            "token": ["paymentData": tokenData.base64EncodedString()],
            "amount": amount,
            "productType": productType,
            "productId": productId,
            "orderId": orderId
        ]
        return try await requestRaw(baseURL: paymentURL, path: "/api/payment/apple-pay/process", method: "POST", body: body, auth: true)
    }

    // MARK: - Core request

    private func request<Body: Encodable, Response: Decodable>(
        path: String, method: String, body: Body?, auth: Bool, retries: Int = 2
    ) async throws -> Response {
        var urlReq = try buildRequest(baseURL: baseURL, path: path, method: method, auth: auth)
        if let body = body {
            urlReq.httpBody = try JSONEncoder().encode(body)
        }
        return try await execute(urlReq, retries: retries)
    }

    private func requestCodable<Body: Encodable, Response: Decodable>(
        path: String, method: String, body: Body, auth: Bool
    ) async throws -> Response {
        var urlReq = try buildRequest(baseURL: baseURL, path: path, method: method, auth: auth)
        urlReq.httpBody = try JSONEncoder().encode(body)
        return try await execute(urlReq, retries: 1)
    }

    private func requestRaw<Response: Decodable>(
        baseURL: String, path: String, method: String, body: [String: Any], auth: Bool
    ) async throws -> Response {
        var urlReq = try buildRequest(baseURL: baseURL, path: path, method: method, auth: auth)
        urlReq.httpBody = try JSONSerialization.data(withJSONObject: body)
        return try await execute(urlReq, retries: 1)
    }

    private func buildRequest(baseURL: String, path: String, method: String, auth: Bool) throws -> URLRequest {
        guard let url = URL(string: baseURL + path) else {
            throw APIError.invalidURL
        }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if auth, let token = TokenManager.shared.token {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return req
    }

    private func execute<Response: Decodable>(_ request: URLRequest, retries: Int) async throws -> Response {
        var lastError: Error = APIError.invalidResponse
        for attempt in 0...retries {
            do {
                let (data, response) = try await session.data(for: request)
                guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
                if http.statusCode == 401 { throw APIError.unauthorized }
                guard (200..<300).contains(http.statusCode) else {
                    let msg = (try? decoder.decode(ErrorResponse.self, from: data))?.error ?? "HTTP \(http.statusCode)"
                    throw APIError.serverError(msg)
                }
                if Response.self == EmptyResponse.self {
                    return EmptyResponse() as! Response
                }
                return try decoder.decode(Response.self, from: data)
            } catch let error as APIError {
                throw error
            } catch {
                lastError = error
                if attempt < retries {
                    try await Task.sleep(nanoseconds: UInt64(500_000_000 * (attempt + 1)))
                }
            }
        }
        throw lastError
    }
}

struct EmptyResponse: Decodable {}

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case unauthorized
    case serverError(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .invalidResponse: return "Invalid server response"
        case .unauthorized: return "请重新登录"
        case .serverError(let msg): return msg
        }
    }
}
