import SwiftUI

struct ArticleListView: View {
    @StateObject private var viewModel = ArticleListViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.articles.isEmpty && !viewModel.isLoading {
                    if let error = viewModel.errorMessage {
                        ContentUnavailableView(error, systemImage: "exclamationmark.triangle")
                    } else {
                        ContentUnavailableView("暂无文章", systemImage: "newspaper")
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.articles) { article in
                                NavigationLink(destination: ArticleDetailView(article: article)) {
                                    ArticleCard(article: article)
                                }
                                .buttonStyle(PlainButtonStyle())
                                .onAppear {
                                    if article.id == viewModel.articles.last?.id {
                                        Task { await viewModel.loadMore() }
                                    }
                                }
                            }
                            if viewModel.isLoading {
                                ProgressView().padding()
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("发现")
            .refreshable {
                await viewModel.loadArticles(refresh: true)
            }
            .task {
                await viewModel.loadArticles(refresh: true)
            }
            .overlay {
                if viewModel.isLoading && viewModel.articles.isEmpty {
                    ProgressView()
                }
            }
        }
    }
}

struct ArticleCard: View {
    let article: Article

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !article.coverImage.isEmpty {
                AsyncImage(url: URL(string: article.coverImage)) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle().fill(Color.gray.opacity(0.2))
                }
                .frame(height: 200)
                .clipped()
                .cornerRadius(12)
            }

            Text(article.title)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.primary)
                .lineLimit(2)

            if !article.excerpt.isEmpty {
                Text(article.excerpt)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(3)
            }

            HStack {
                Label("\(article.views)", systemImage: "eye")
                Label("\(article.likes)", systemImage: "heart")
                Spacer()
                if article.isPaid {
                    Label("付费", systemImage: "lock.fill")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
                Text(article.createdAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}
