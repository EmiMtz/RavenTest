//
//  ravenTestTests.swift
//  ravenTestTests
//
//  Created by Emiliano Martinez Vazquez on 15/04/26.
//

import Foundation
import Testing
@testable import ravenTest

struct ravenTestTests {

    @Test("The request factory rejects a blank API key")
    func requestFactoryRejectsBlankAPIKey() {
        let factory = MostPopularRequestFactory()

        #expect(throws: MostPopularServiceError.missingAPIKey) {
            try factory.makeRequest(
                query: ArticlesQuery(metric: .viewed, period: .seven),
                apiKey: "   "
            )
        }
    }

    @Test("The request factory builds the viewed endpoint correctly")
    func requestFactoryBuildsViewedEndpoint() throws {
        let factory = MostPopularRequestFactory()
        let request = try factory.makeRequest(
            query: ArticlesQuery(metric: .viewed, period: .seven),
            apiKey: "demo-key"
        )

        #expect(request.url?.absoluteString == "https://api.nytimes.com/svc/mostpopular/v2/viewed/7.json?api-key=demo-key")
        #expect(request.httpMethod == "GET")
    }

    @Test("The request factory builds the shared endpoint with the required channel")
    func requestFactoryBuildsSharedEndpoint() throws {
        let factory = MostPopularRequestFactory()
        let request = try factory.makeRequest(
            query: ArticlesQuery(metric: .shared, period: .thirty),
            apiKey: "demo-key"
        )

        #expect(request.url?.absoluteString == "https://api.nytimes.com/svc/mostpopular/v2/shared/30/facebook.json?api-key=demo-key")
    }

    @Test("The transport error mapper recognizes connection failures")
    func serviceErrorMapsConnectionFailure() {
        let error = URLError(.notConnectedToInternet)

        #expect(MostPopularServiceError.map(error) == .noConnection)
    }

    @Test("The transport error mapper recognizes request timeouts")
    func serviceErrorMapsTimeout() {
        let error = URLError(.timedOut)

        #expect(MostPopularServiceError.map(error) == .timedOut)
    }

    @Test("The article DTO maps the payload into a domain article")
    func articleDTOMapsIntoDomainArticle() throws {
        let dto = ArticleDTO(
            id: 42,
            assetID: 84,
            url: "https://www.nytimes.com/2024/02/13/technology/sample-article.html",
            title: "Mapped Article",
            abstract: "DTO mapping coverage.",
            byline: "By Mapper",
            publishedDate: "2024-02-13",
            source: "The New York Times",
            section: "Technology",
            media: [
                MediaDTO(
                    metadata: [
                        MediaMetadataDTO(
                            url: URL(string: "https://static01.nyt.com/images/thumb.jpg"),
                            format: "Standard Thumbnail",
                            height: 75,
                            width: 75
                        ),
                        MediaMetadataDTO(
                            url: URL(string: "https://static01.nyt.com/images/large.jpg"),
                            format: "mediumThreeByTwo440",
                            height: 293,
                            width: 440
                        )
                    ]
                )
            ]
        )

        let article = try #require(dto.article)

        #expect(article.id == "84")
        #expect(article.title == "Mapped Article")
        #expect(article.thumbnailURL?.absoluteString == "https://static01.nyt.com/images/thumb.jpg")
        #expect(article.imageURL?.absoluteString == "https://static01.nyt.com/images/large.jpg")
    }

    @Test("The file cache store persists and reloads cached payloads")
    func fileCacheStorePersistsPayload() async throws {
        let directoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        let store = FileArticleCacheStore(directoryURL: directoryURL)
        let query = ArticlesQuery(metric: .shared, period: .thirty)
        let payload = CachedArticlesPayload(
            query: query,
            articles: [sampleArticle],
            lastUpdated: Date(timeIntervalSince1970: 987)
        )

        defer { try? FileManager.default.removeItem(at: directoryURL) }

        try await store.save(payload, for: query)
        let loadedPayload = try await store.load(for: query)

        #expect(loadedPayload == payload)
    }

    @Test("The repository returns remote articles and saves them in cache")
    func repositoryReturnsRemoteArticlesAndCachesThem() async throws {
        let query = ArticlesQuery(metric: .viewed, period: .seven)
        let article = sampleArticle
        let service = ServiceStub(result: .success([article]))
        let cacheStore = CacheStoreSpy()
        let repository = DefaultArticlesRepository(service: service, cacheStore: cacheStore)

        let result = try await repository.fetchArticles(for: query)

        #expect(result.articles == [article])
        #expect(result.origin == .remote)

        let savedPayload = await cacheStore.savedPayload
        #expect(savedPayload?.articles == [article])
        #expect(savedPayload?.query == query)
    }

    @Test("The repository falls back to cache when the request fails")
    func repositoryFallsBackToCache() async throws {
        let query = ArticlesQuery(metric: .emailed, period: .one)
        let payload = CachedArticlesPayload(
            query: query,
            articles: [sampleArticle],
            lastUpdated: Date(timeIntervalSince1970: 123)
        )
        let service = ServiceStub(result: .failure(MostPopularServiceError.noConnection))
        let cacheStore = CacheStoreSpy(initialPayload: payload)
        let repository = DefaultArticlesRepository(service: service, cacheStore: cacheStore)

        let result = try await repository.fetchArticles(for: query)

        #expect(result.origin == ArticlesOrigin.cache)
        #expect(result.articles == payload.articles)
        #expect(result.lastUpdated == payload.lastUpdated)
    }

    @Test("The repository rethrows the service error when cache is unavailable")
    func repositoryRethrowsServiceErrorWithoutCache() async {
        let query = ArticlesQuery(metric: .emailed, period: .one)
        let service = ServiceStub(result: .failure(MostPopularServiceError.noConnection))
        let cacheStore = CacheStoreSpy(initialPayload: nil)
        let repository = DefaultArticlesRepository(service: service, cacheStore: cacheStore)

        await #expect(throws: MostPopularServiceError.noConnection) {
            try await repository.fetchArticles(for: query)
        }
    }

    @MainActor
    @Test("The view model surfaces cached mode when the repository returns offline data")
    func viewModelShowsCachedMode() async throws {
        let repository = RepositoryStub(
            result: .success(
                ArticlesLoadResult(
                    articles: [sampleArticle],
                    lastUpdated: Date(timeIntervalSince1970: 321),
                    origin: .cache
                )
            )
        )
        let viewModel = ArticlesViewModel(repository: repository)

        await viewModel.loadIfNeeded()

        #expect(viewModel.articles.count == 1)
        #expect(viewModel.isShowingCachedContent)
        #expect(viewModel.bannerMessage == "Showing cached articles because the latest request was not available.")
    }

    @MainActor
    @Test("The view model shows an empty state when the request succeeds without articles")
    func viewModelShowsEmptyStateForEmptySuccessfulResponse() async throws {
        let repository = RepositoryStub(
            result: .success(
                ArticlesLoadResult(
                    articles: [],
                    lastUpdated: Date(timeIntervalSince1970: 555),
                    origin: .remote
                )
            )
        )
        let viewModel = ArticlesViewModel(repository: repository)

        await viewModel.loadIfNeeded()

        #expect(viewModel.articles.isEmpty)
        #expect(viewModel.emptyStateMessage == "No articles were returned for this combination.")
        #expect(viewModel.bannerMessage == nil)
    }

    @MainActor
    @Test("The view model exposes an empty state message when nothing can be loaded")
    func viewModelShowsEmptyStateMessageOnFailure() async throws {
        let repository = RepositoryStub(result: .failure(MostPopularServiceError.noConnection))
        let viewModel = ArticlesViewModel(repository: repository)

        await viewModel.loadIfNeeded()

        #expect(viewModel.articles.isEmpty)
        #expect(viewModel.emptyStateMessage == "No internet connection. Trying cached articles when available.")
    }

}

private struct ServiceStub: MostPopularServicing {
    let result: Result<[Article], Error>

    func fetchArticles(for query: ArticlesQuery) async throws -> [Article] {
        try result.get()
    }
}

private actor CacheStoreSpy: ArticleCacheStoring {
    private(set) var savedPayload: CachedArticlesPayload?
    private let initialPayload: CachedArticlesPayload?

    init(initialPayload: CachedArticlesPayload? = nil) {
        self.initialPayload = initialPayload
    }

    func load(for query: ArticlesQuery) async throws -> CachedArticlesPayload? {
        initialPayload
    }

    func save(_ payload: CachedArticlesPayload, for query: ArticlesQuery) async throws {
        savedPayload = payload
    }
}

private struct RepositoryStub: ArticlesRepository {
    let result: Result<ArticlesLoadResult, Error>

    func fetchArticles(for query: ArticlesQuery) async throws -> ArticlesLoadResult {
        try result.get()
    }
}

private let sampleArticle = Article(
    id: "sample-1",
    url: URL(string: "https://www.nytimes.com/2024/02/13/technology/sample-article.html")!,
    title: "Sample Article",
    abstract: "A short summary for testing.",
    byline: "By Test Author",
    publishedDate: Date(timeIntervalSince1970: 1_700_000_000),
    source: "The New York Times",
    section: "Technology",
    thumbnailURL: URL(string: "https://static01.nyt.com/images/2024/02/13/sample-thumb.jpg"),
    imageURL: URL(string: "https://static01.nyt.com/images/2024/02/13/sample-large.jpg")
)
