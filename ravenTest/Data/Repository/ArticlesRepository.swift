//
//  ArticlesRepository.swift
//  ravenTest
//
//  Created by Emiliano Martinez Vazquez on 15/04/26.
//

import Foundation

protocol ArticlesRepository {
    func fetchArticles(for query: ArticlesQuery) async throws -> ArticlesLoadResult
}

final class DefaultArticlesRepository: ArticlesRepository {
    private let service: MostPopularServicing
    private let cacheStore: ArticleCacheStoring

    init(service: MostPopularServicing, cacheStore: ArticleCacheStoring) {
        self.service = service
        self.cacheStore = cacheStore
    }

    func fetchArticles(for query: ArticlesQuery) async throws -> ArticlesLoadResult {
        do {
            let articles = try await service.fetchArticles(for: query)
            let payload = CachedArticlesPayload(query: query, articles: articles, lastUpdated: Date())

            do {
                try await cacheStore.save(payload, for: query)
            } catch {
                assertionFailure("Failed to persist cached articles: \(error)")
            }

            return ArticlesLoadResult(
                articles: articles,
                lastUpdated: payload.lastUpdated,
                origin: .remote
            )
        } catch {
            if let cachedPayload = try await cacheStore.load(for: query) {
                return ArticlesLoadResult(
                    articles: cachedPayload.articles,
                    lastUpdated: cachedPayload.lastUpdated,
                    origin: .cache
                )
            }

            throw error
        }
    }
}
