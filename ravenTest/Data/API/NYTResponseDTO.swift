//
//  NYTResponseDTO.swift
//  ravenTest
//
//  Created by Emiliano Martinez Vazquez on 15/04/26.
//

import Foundation

struct MostPopularResponseDTO: Decodable {
    let results: [ArticleDTO]
}

struct ArticleDTO: Decodable {
    let id: Int64?
    let assetID: Int64?
    let url: String
    let title: String
    let abstract: String
    let byline: String
    let publishedDate: String
    let source: String
    let section: String
    let media: [MediaDTO]?

    enum CodingKeys: String, CodingKey {
        case id
        case assetID = "asset_id"
        case url
        case title
        case abstract
        case byline
        case publishedDate = "published_date"
        case source
        case section
        case media
    }

    var article: Article? {
        guard
            let articleURL = URL(string: url),
            let publishedDate = Self.dateFormatter.date(from: publishedDate)
        else {
            return nil
        }

        let metadata = media?.flatMap(\.metadata) ?? []
        let thumbnailURL = metadata.first(where: { $0.format == "Standard Thumbnail" })?.url
        let imageURL = metadata
            .sorted(by: { ($0.width * $0.height) > ($1.width * $1.height) })
            .first?.url

        let stableIdentifier = assetID.map(String.init) ?? id.map(String.init) ?? articleURL.absoluteString

        return Article(
            id: stableIdentifier,
            url: articleURL,
            title: title,
            abstract: abstract,
            byline: byline,
            publishedDate: publishedDate,
            source: source,
            section: section,
            thumbnailURL: thumbnailURL,
            imageURL: imageURL
        )
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}

struct MediaDTO: Decodable {
    let metadata: [MediaMetadataDTO]

    enum CodingKeys: String, CodingKey {
        case metadata = "media-metadata"
    }
}

struct MediaMetadataDTO: Decodable {
    let url: URL?
    let format: String
    let height: Int
    let width: Int
}
