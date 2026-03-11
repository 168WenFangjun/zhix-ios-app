import SwiftUI

struct SearchView: View {
    @State private var searchText = ""
    @State private var searchResults: [Article] = []
    @State private var isSearching = false
    @State private var searchTask: Task<Void, Never>?

    var body: some View {
        NavigationStack {
            Group {
                if searchResults.isEmpty && !searchText.isEmpty && !isSearching {
                    ContentUnavailableView("没有找到结果", systemImage: "magnifyingglass")
                } else {
                    List(searchResults) { article in
                        NavigationLink(destination: ArticleDetailView(article: article)) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(article.title).font(.headline)
                                if !article.excerpt.isEmpty {
                                    Text(article.excerpt)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                        .lineLimit(2)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("搜索")
            .searchable(text: $searchText, prompt: "搜索文章")
            .onChange(of: searchText) { _, newValue in
                searchTask?.cancel()
                searchTask = Task {
                    try? await Task.sleep(nanoseconds: 400_000_000)
                    guard !Task.isCancelled else { return }
                    await performSearch(query: newValue)
                }
            }
            .overlay {
                if isSearching { ProgressView() }
            }
        }
    }

    private func performSearch(query: String) async {
        guard !query.isEmpty else { searchResults = []; return }
        isSearching = true
        defer { isSearching = false }
        do {
            searchResults = try await APIService.shared.searchArticles(query: query)
        } catch {
            searchResults = []
        }
    }
}

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showMembershipSheet = false

    var body: some View {
        NavigationStack {
            List {
                if authViewModel.isGuest {
                    Section {
                        VStack(spacing: 16) {
                            Image(systemName: "person.crop.circle.badge.questionmark")
                                .font(.system(size: 60))
                                .foregroundColor(.gray)
                            Text("游客模式").font(.title2).fontWeight(.bold)
                            Text("登录以解锁更多功能").font(.subheadline).foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                    }
                } else if let user = authViewModel.currentUser {
                    Section {
                        HStack {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.blue)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(user.displayName).font(.title3).fontWeight(.bold)
                                Text(user.email).font(.subheadline).foregroundColor(.secondary)
                                if user.isPremium {
                                    Label("会员", systemImage: "crown.fill")
                                        .font(.caption).foregroundColor(.orange)
                                }
                                if user.isAdmin {
                                    Label("管理员", systemImage: "shield.fill")
                                        .font(.caption).foregroundColor(.purple)
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    }

                    Section("会员") {
                        Button {
                            showMembershipSheet = true
                        } label: {
                            HStack {
                                Label("升级会员", systemImage: "crown")
                                Spacer()
                                Image(systemName: "chevron.right").font(.caption).foregroundColor(.secondary)
                            }
                        }
                    }
                }

                Section("设置") {
                    NavigationLink(destination: Text("通知设置")) {
                        Label("通知", systemImage: "bell")
                    }
                    NavigationLink(destination: Text("隐私设置")) {
                        Label("隐私", systemImage: "lock")
                    }
                    NavigationLink(destination: Text("关于")) {
                        Label("关于", systemImage: "info.circle")
                    }
                }

                Section {
                    Button(role: .destructive) {
                        authViewModel.logout()
                    } label: {
                        Text("退出登录").frame(maxWidth: .infinity)
                    }
                }
            }
            .navigationTitle("我的")
            .sheet(isPresented: $showMembershipSheet) {
                MembershipView()
            }
        }
    }
}
