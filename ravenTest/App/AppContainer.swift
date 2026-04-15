//
//  AppContainer.swift
//  ravenTest
//
//  Created by Emiliano Martinez Vazquez on 15/04/26.
//

import Foundation

struct AppContainer {
    let articlesRepository: ArticlesRepository

    static let live: AppContainer = {
        let configuration = AppConfiguration(bundle: .main)
        let service = NYTMostPopularService(configuration: configuration)
        let cacheStore = FileArticleCacheStore()

        return AppContainer(
            articlesRepository: DefaultArticlesRepository(
                service: service,
                cacheStore: cacheStore
            )
        )
    }()
}
