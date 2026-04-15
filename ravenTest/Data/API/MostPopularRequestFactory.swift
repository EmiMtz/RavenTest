//
//  MostPopularRequestFactory.swift
//  ravenTest
//
//  Created by Emiliano Martinez Vazquez on 15/04/26.
//

import Foundation

struct MostPopularRequestFactory {
    private let baseURL = URL(string: "https://api.nytimes.com/svc/mostpopular/v2")!

    func makeRequest(query: ArticlesQuery, apiKey: String) throws -> URLRequest {
        let trimmedKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmedKey.isEmpty == false else {
            throw MostPopularServiceError.missingAPIKey
        }

        let path: String
        switch query.metric {
        case .viewed:
            path = "viewed/\(query.period.rawValue).json"
        case .emailed:
            path = "emailed/\(query.period.rawValue).json"
        case .shared:
            path = "shared/\(query.period.rawValue)/facebook.json"
        }

        var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "api-key", value: trimmedKey)
        ]

        guard let url = components?.url else {
            throw MostPopularServiceError.invalidRequest
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 20
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        return request
    }
}
