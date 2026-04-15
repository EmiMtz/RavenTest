//
//  AppDateFormatters.swift
//  ravenTest
//
//  Created by Emiliano Martinez Vazquez on 15/04/26.
//

import Foundation

enum AppDateFormatters {
    static let article: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    static let detail: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        return formatter
    }()

    static let lastUpdated: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}
