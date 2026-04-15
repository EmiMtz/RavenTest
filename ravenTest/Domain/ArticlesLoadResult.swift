//
//  ArticlesLoadResult.swift
//  ravenTest
//
//  Created by Emiliano Martinez Vazquez on 15/04/26.
//

import Foundation

enum ArticlesOrigin: String, Codable, Equatable, Sendable {
    case remote
    case cache
}

struct ArticlesLoadResult: Equatable, Sendable {
    let articles: [Article]
    let lastUpdated: Date
    let origin: ArticlesOrigin
}

struct CachedArticlesPayload: Codable, Equatable, Sendable {
    let query: ArticlesQuery
    let articles: [Article]
    let lastUpdated: Date
}
