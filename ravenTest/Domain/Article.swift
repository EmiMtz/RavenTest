//
//  Article.swift
//  ravenTest
//
//  Created by Emiliano Martinez Vazquez on 15/04/26.
//

import Foundation

struct Article: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let url: URL
    let title: String
    let abstract: String
    let byline: String
    let publishedDate: Date
    let source: String
    let section: String
    let thumbnailURL: URL?
    let imageURL: URL?
}

#if DEBUG
extension Article {
    static let preview = Article(
        id: "100000009999",
        url: URL(string: "https://www.nytimes.com")!,
        title: "How a Senior iOS Engineer Keeps an App Simple Without Losing Quality",
        abstract: "A practical walkthrough on using SwiftUI, dependency injection, and file-based caching to keep an app maintainable and fast.",
        byline: "By Raven Candidate",
        publishedDate: Date(timeIntervalSinceNow: -86_400),
        source: "The New York Times",
        section: "Technology",
        thumbnailURL: nil,
        imageURL: nil
    )
}
#endif
