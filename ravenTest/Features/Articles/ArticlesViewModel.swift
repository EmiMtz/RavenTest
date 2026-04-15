//
//  ArticlesViewModel.swift
//  ravenTest
//
//  Created by Emiliano Martinez Vazquez on 15/04/26.
//

import Combine
import Foundation

@MainActor
final class ArticlesViewModel: ObservableObject {
    @Published private(set) var articles: [Article] = []
    @Published private(set) var isLoading = false
    @Published private(set) var emptyStateMessage: String?
    @Published private(set) var bannerMessage: String?
    @Published private(set) var lastUpdated: Date?
    @Published private(set) var isShowingCachedContent = false
    @Published var selectedMetric: PopularMetric = .viewed
    @Published var selectedPeriod: PopularPeriod = .seven

    private let repository: ArticlesRepository
    private var hasLoaded = false
    private var loadTask: Task<Void, Never>?

    init(repository: ArticlesRepository) {
        self.repository = repository
    }

    var filterSummary: String {
        "\(selectedMetric.title) in the last \(selectedPeriod.rawValue) day\(selectedPeriod.rawValue == 1 ? "" : "s")"
    }

    func loadIfNeeded() async {
        guard hasLoaded == false else { return }
        hasLoaded = true
        await performLoad(showLoader: true)
    }

    func refresh() async {
        await performLoad(showLoader: false)
    }

    func retry() {
        scheduleLoad(showLoader: true)
    }

    func select(metric: PopularMetric) {
        guard selectedMetric != metric else { return }
        selectedMetric = metric
        scheduleLoad(showLoader: true)
    }

    func select(period: PopularPeriod) {
        guard selectedPeriod != period else { return }
        selectedPeriod = period
        scheduleLoad(showLoader: true)
    }

    private var currentQuery: ArticlesQuery {
        ArticlesQuery(metric: selectedMetric, period: selectedPeriod)
    }

    private func scheduleLoad(showLoader: Bool) {
        loadTask?.cancel()
        loadTask = Task { [weak self] in
            await self?.performLoad(showLoader: showLoader)
        }
    }

    private func performLoad(showLoader: Bool) async {
        let requestedQuery = currentQuery

        if showLoader {
            isLoading = true
        }

        emptyStateMessage = nil

        do {
            let result = try await repository.fetchArticles(for: requestedQuery)
            guard Task.isCancelled == false, requestedQuery == currentQuery else { return }

            articles = result.articles
            lastUpdated = result.lastUpdated
            isShowingCachedContent = result.origin == .cache
            bannerMessage = result.origin == .cache
                ? "Showing cached articles because the latest request was not available."
                : nil

            if result.articles.isEmpty {
                emptyStateMessage = "No articles were returned for this combination."
            }
        } catch {
            guard Task.isCancelled == false, requestedQuery == currentQuery else { return }

            let message = (error as? LocalizedError)?.errorDescription ?? "Unable to load articles."
            isShowingCachedContent = false

            if articles.isEmpty {
                emptyStateMessage = message
                bannerMessage = nil
            } else {
                bannerMessage = message
            }
        }

        isLoading = false
    }
}
