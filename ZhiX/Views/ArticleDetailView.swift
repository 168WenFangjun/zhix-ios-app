import SwiftUI

struct ArticleDetailView: View {
    let article: Article
    @StateObject private var viewModel: ArticleDetailViewModel
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showPaywall = false

    init(article: Article) {
        self.article = article
        _viewModel = StateObject(wrappedValue: ArticleDetailViewModel(article: article))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if !article.coverImage.isEmpty {
                    AsyncImage(url: URL(string: article.coverImage)) { image in
                        image.resizable().aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Rectangle().fill(Color.gray.opacity(0.2))
                    }
                    .frame(height: 250)
                    .clipped()
                }

                VStack(alignment: .leading, spacing: 16) {
                    Text(article.title)
                        .font(.system(size: 28, weight: .bold))

                    HStack {
                        Text(article.author).font(.subheadline).foregroundColor(.secondary)
                        Spacer()
                        Label("\(article.views)", systemImage: "eye")
                        Label("\(article.likes)", systemImage: "heart")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)

                    Text(article.createdAt.formatted(date: .long, time: .omitted))
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Divider()

                    if viewModel.canViewContent {
                        Text(article.content)
                            .font(.body)
                            .lineSpacing(8)
                    } else {
                        VStack(spacing: 20) {
                            if !viewModel.previewContent.isEmpty {
                                Text(viewModel.previewContent)
                                    .font(.body)
                                    .lineSpacing(8)
                            }
                            paywallBanner
                        }
                    }
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack {
                    Button {
                        Task { await viewModel.toggleLike() }
                    } label: {
                        Image(systemName: viewModel.isLiked ? "heart.fill" : "heart")
                            .foregroundColor(viewModel.isLiked ? .red : .primary)
                    }

                    Button {
                        Task { await viewModel.toggleFavorite() }
                    } label: {
                        Image(systemName: viewModel.isFavorited ? "bookmark.fill" : "bookmark")
                            .foregroundColor(viewModel.isFavorited ? .blue : .primary)
                    }

                    Menu {
                        Button { themeManager.toggleTheme() } label: {
                            Label("切换主题", systemImage: "moon")
                        }
                        Button {
                            let url = "https://zhix.club/articles/\(article.id)"
                            let av = UIActivityViewController(activityItems: [url], applicationActivities: nil)
                            UIApplication.shared.connectedScenes
                                .compactMap { $0 as? UIWindowScene }
                                .first?.windows.first?.rootViewController?
                                .present(av, animated: true)
                        } label: {
                            Label("分享", systemImage: "square.and.arrow.up")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
        .alert("操作失败", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("确定") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView(article: article)
        }
        .task {
            await viewModel.loadDetails()
        }
    }

    private var paywallBanner: some View {
        VStack(spacing: 16) {
            Image(systemName: "lock.fill")
                .font(.system(size: 50))
                .foregroundColor(.orange)
            Text("此文章需要会员权限")
                .font(.headline)
            Button {
                showPaywall = true
            } label: {
                Text("立即解锁")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.blue)
                    .cornerRadius(12)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}
