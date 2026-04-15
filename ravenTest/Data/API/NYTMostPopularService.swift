//
//  NYTMostPopularService.swift
//  ravenTest
//
//  Created by Emiliano Martinez Vazquez on 15/04/26.
//

import Foundation

protocol HTTPSession {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

extension URLSession: HTTPSession {}

protocol MostPopularServicing {
    func fetchArticles(for query: ArticlesQuery) async throws -> [Article]
}

struct NYTMostPopularService: MostPopularServicing {
    private let configuration: AppConfiguration
    private let session: HTTPSession
    private let requestFactory: MostPopularRequestFactory
    private let decoder: JSONDecoder

    init(
        configuration: AppConfiguration,
        session: HTTPSession = URLSession.shared,
        requestFactory: MostPopularRequestFactory = MostPopularRequestFactory(),
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.configuration = configuration
        self.session = session
        self.requestFactory = requestFactory
        self.decoder = decoder
    }

    func fetchArticles(for query: ArticlesQuery) async throws -> [Article] {
        let request = try requestFactory.makeRequest(query: query, apiKey: configuration.apiKey)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw MostPopularServiceError.map(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw MostPopularServiceError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw MostPopularServiceError.requestFailed(statusCode: httpResponse.statusCode)
        }

        do {
            let payload = try decoder.decode(MostPopularResponseDTO.self, from: data)
            return payload.results.compactMap(\.article)
        } catch {
            throw MostPopularServiceError.decodingFailed
        }
    }
}
