//
//  ContentView.swift
//  ravenTest
//
//  Created by Emiliano Martinez Vazquez on 15/04/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel: ArticlesViewModel

    init(viewModel: ArticlesViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.articles.isEmpty {
                    ProgressView("Loading articles…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let message = viewModel.emptyStateMessage, viewModel.articles.isEmpty {
                    ContentUnavailableView {
                        Label("Unable to Load Articles", systemImage: "wifi.exclamationmark")
                    } description: {
                        Text(message)
                    } actions: {
                        Button("Retry") {
                            viewModel.retry()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    List(viewModel.articles) { article in
                        NavigationLink(value: article) {
                            ArticleRowView(article: article)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Most Popular")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Article.self) { article in
                ArticleDetailView(article: article)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.retry()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .accessibilityLabel("Refresh articles")
                }
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                filtersSection
            }
            .safeAreaInset(edge: .bottom) {
                if let bannerMessage = viewModel.bannerMessage {
                    banner(text: bannerMessage)
                }
            }
            .refreshable {
                await viewModel.refresh()
            }
            .task {
                await viewModel.loadIfNeeded()
            }
        }
    }

    private var filtersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("Metric", selection: Binding(
                get: { viewModel.selectedMetric },
                set: { viewModel.select(metric: $0) }
            )) {
                ForEach(PopularMetric.allCases) { metric in
                    Text(metric.title).tag(metric)
                }
            }
            .pickerStyle(.segmented)

            Picker("Period", selection: Binding(
                get: { viewModel.selectedPeriod },
                set: { viewModel.select(period: $0) }
            )) {
                ForEach(PopularPeriod.allCases) { period in
                    Text(period.title).tag(period)
                }
            }
            .pickerStyle(.segmented)

            Text(viewModel.filterSummary)
                .font(.footnote)
                .foregroundStyle(.secondary)

            if let lastUpdated = viewModel.lastUpdated {
                Text("Last update: \(AppDateFormatters.lastUpdated.string(from: lastUpdated))")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            if viewModel.isShowingCachedContent {
                Label("Offline mode: showing the latest saved articles.", systemImage: "externaldrive")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .background(.bar)
    }

    private func banner(text: String) -> some View {
        Text(text)
            .font(.footnote.weight(.medium))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(.thinMaterial)
    }
}

private struct PreviewArticlesRepository: ArticlesRepository {
    func fetchArticles(for query: ArticlesQuery) async throws -> ArticlesLoadResult {
        ArticlesLoadResult(
            articles: [Article.preview, Article.preview],
            lastUpdated: Date(),
            origin: .remote
        )
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView(
            viewModel: ArticlesViewModel(
                repository: PreviewArticlesRepository()
            )
        )
    }
}
