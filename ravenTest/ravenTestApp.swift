//
//  ravenTestApp.swift
//  ravenTest
//
//  Created by Emiliano Martinez Vazquez on 15/04/26.
//

import SwiftUI

@main
struct ravenTestApp: App {
    private let container = AppContainer.live

    var body: some Scene {
        WindowGroup {
            ContentView(
                viewModel: ArticlesViewModel(repository: container.articlesRepository)
            )
        }
    }
}
