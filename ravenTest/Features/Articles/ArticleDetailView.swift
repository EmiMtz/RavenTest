//
//  ArticleDetailView.swift
//  ravenTest
//
//  Created by Emiliano Martinez Vazquez on 15/04/26.
//

import SwiftUI

struct ArticleDetailView: View {
    let article: Article

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let imageURL = article.imageURL {
                    AsyncImage(url: imageURL) { phase in
                        switch phase {
                        case let .success(image):
                            image
                                .resizable()
                                .scaledToFill()
                        default:
                            Rectangle()
                                .fill(Color(.secondarySystemBackground))
                                .overlay {
                                    Image(systemName: "photo")
                                        .font(.largeTitle)
                                        .foregroundStyle(.secondary)
                                }
                        }
                    }
                    .frame(height: 240)
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text(article.section.uppercased())
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                    Text(article.title)
                        .font(.title.bold())

                    VStack(alignment: .leading, spacing: 6) {
                        Label(article.byline, systemImage: "person")
                        Label(AppDateFormatters.detail.string(from: article.publishedDate), systemImage: "calendar")
                        Label(article.source, systemImage: "building.2")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                    Text(article.abstract)
                        .font(.body)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Link(destination: article.url) {
                    Label("Open on NYTimes.com", systemImage: "arrow.up.right.square")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(20)
        }
        .navigationTitle("Article")
        .navigationBarTitleDisplayMode(.inline)
    }
}
