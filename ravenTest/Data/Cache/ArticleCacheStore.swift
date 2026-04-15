//
//  ArticleCacheStore.swift
//  ravenTest
//
//  Created by Emiliano Martinez Vazquez on 15/04/26.
//

import Foundation

protocol ArticleCacheStoring {
    func load(for query: ArticlesQuery) async throws -> CachedArticlesPayload?
    func save(_ payload: CachedArticlesPayload, for query: ArticlesQuery) async throws
}

actor FileArticleCacheStore: ArticleCacheStoring {
    private let fileManager: FileManager
    private let directoryURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(
        fileManager: FileManager = .default,
        directoryURL: URL? = nil
    ) {
        self.fileManager = fileManager
        self.directoryURL = directoryURL ?? Self.defaultDirectoryURL(fileManager: fileManager)

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        self.encoder = encoder

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder
    }

    func load(for query: ArticlesQuery) async throws -> CachedArticlesPayload? {
        let fileURL = fileURL(for: query)
        guard fileManager.fileExists(atPath: fileURL.path) else {
            return nil
        }

        let data = try Data(contentsOf: fileURL)
        return try decoder.decode(CachedArticlesPayload.self, from: data)
    }

    func save(_ payload: CachedArticlesPayload, for query: ArticlesQuery) async throws {
        try ensureDirectory()
        let data = try encoder.encode(payload)
        try data.write(to: fileURL(for: query), options: .atomic)
    }

    private func ensureDirectory() throws {
        try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
    }

    private func fileURL(for query: ArticlesQuery) -> URL {
        directoryURL
            .appendingPathComponent("\(query.metric.rawValue)-\(query.period.rawValue).json")
    }

    private static func defaultDirectoryURL(fileManager: FileManager) -> URL {
        let baseURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory

        return baseURL.appendingPathComponent("MostPopularCache", isDirectory: true)
    }
}
