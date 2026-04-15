//
//  AppConfiguration.swift
//  ravenTest
//
//  Created by Emiliano Martinez Vazquez on 15/04/26.
//

import Foundation

struct AppConfiguration {
    let apiKey: String

    init(bundle: Bundle) {
        let bundledKey = bundle.object(forInfoDictionaryKey: "NYTAPIKey") as? String
        let trimmedKey = bundledKey?.trimmingCharacters(in: .whitespacesAndNewlines)

        self.apiKey = (trimmedKey?.isEmpty == false ? trimmedKey : nil)
            ?? "qTl6HA9lEk9bHwEMNSrdjRAceMnSqQEZ"
    }
}
