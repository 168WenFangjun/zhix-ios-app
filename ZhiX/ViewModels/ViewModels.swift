import Foundation
import SwiftUI

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var isGuest = false

    init() {
        restoreSession()
    }

    private func restoreSession() {
        guard TokenManager.shared.isTokenValid else {
            TokenManager.shared.clearAll()
            return
        }
        currentUser = TokenManager.shared.loadUser()
        isAuthenticated = true
    }

    func login(email: String, password: String) async throws {
        isLoading = true
        defer { isLoading = false }
        let response = try await APIService.shared.login(email: email, password: password)
        persist(response: response)
    }

    func register(email: String, password: String, phone: String, nickname: String) async throws {
        isLoading = true
        defer { isLoading = false }
        let response = try await APIService.shared.register(
            email: email, password: password, phone: phone, nickname: nickname
        )
        persist(response: response)
    }

    func continueAsGuest() {
        isGuest = true
        isAuthenticated = true
    }

    func logout() {
        TokenManager.shared.clearAll()
        currentUser = nil
        isAuthenticated = false
        isGuest = false
    }

    func handleUnauthorized() {
        logout()
    }

    private func persist(response: AuthResponse) {
        TokenManager.shared.token = response.token
        TokenManager.shared.saveUser(response.user)
        currentUser = response.user
        isAuthenticated = true
        isGuest = false
    }
}

@MainActor
final class ArticleListViewModel: ObservableObject {
    @Published var articles: [Article] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    private var currentPage = 0
    private let pageSize = 20

    func loadArticles(refresh: Bool = false) async {
        guard !isLoading else { return }
        if refresh { currentPage = 0 }
        isLoading = true
        defer { isLoading = false }
        do {
            let fetched = try await APIService.shared.fetchArticles(limit: pageSize, offset: currentPage * pageSize)
            if refresh {
                articles = fetched
            } else {
                articles.append(contentsOf: fetched)
            }
            if fetched.count == pageSize { currentPage += 1 }
        } catch let error as APIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func loadMore() async {
        await loadArticles(refresh: false)
    }
}

@MainActor
final class ArticleDetailViewModel: ObservableObject {
    @Published var article: Article
    @Published var isLiked = false
    @Published var isFavorited = false
    @Published var errorMessage: String?

    init(article: Article) {
        self.article = article
    }

    var canViewContent: Bool {
        !article.isPaid || (TokenManager.shared.token != nil)
    }

    var previewContent: String {
        let words = article.excerpt.isEmpty ? article.content : article.excerpt
        return String(words.prefix(200)) + (words.count > 200 ? "..." : "")
    }

    func loadDetails() async {
        do {
            isFavorited = try await APIService.shared.checkFavorite(id: article.id)
        } catch {}
    }

    func toggleLike() async {
        do {
            try await APIService.shared.likeArticle(id: article.id)
            isLiked.toggle()
        } catch let error as APIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleFavorite() async {
        do {
            if isFavorited {
                try await APIService.shared.removeFavorite(id: article.id)
            } else {
                try await APIService.shared.addFavorite(id: article.id)
            }
            isFavorited.toggle()
        } catch let error as APIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

final class ThemeManager: ObservableObject {
    @Published var colorScheme: ColorScheme? {
        didSet { UserDefaults.standard.set(colorScheme == .dark ? "dark" : colorScheme == .light ? "light" : "system", forKey: "colorScheme") }
    }

    init() {
        let saved = UserDefaults.standard.string(forKey: "colorScheme")
        colorScheme = saved == "dark" ? .dark : saved == "light" ? .light : nil
    }

    func toggleTheme() {
        colorScheme = colorScheme == .dark ? .light : .dark
    }
}
