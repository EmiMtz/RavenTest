//
//  ArticlesQuery.swift
//  ravenTest
//
//  Created by Emiliano Martinez Vazquez on 15/04/26.
//

import Foundation

enum PopularMetric: String, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case viewed
    case emailed
    case shared

    var id: String { rawValue }

    var title: String {
        switch self {
        case .viewed:
            return "Viewed"
        case .emailed:
            return "Emailed"
        case .shared:
            return "Shared"
        }
    }
}

enum PopularPeriod: Int, CaseIterable, Codable, Hashable, Identifiable, Sendable {
    case one = 1
    case seven = 7
    case thirty = 30

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .one:
            return "1 day"
        case .seven:
            return "7 days"
        case .thirty:
            return "30 days"
        }
    }
}

struct ArticlesQuery: Codable, Equatable, Hashable, Sendable {
    var metric: PopularMetric
    var period: PopularPeriod
}
