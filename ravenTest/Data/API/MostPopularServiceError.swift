//
//  MostPopularServiceError.swift
//  ravenTest
//
//  Created by Emiliano Martinez Vazquez on 15/04/26.
//

import Foundation

enum MostPopularServiceError: LocalizedError, Equatable {
    case missingAPIKey
    case invalidRequest
    case invalidResponse
    case requestFailed(statusCode: Int)
    case noConnection
    case timedOut
    case decodingFailed
    case unknown

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "The API key is missing."
        case .invalidRequest:
            return "The request could not be created."
        case .invalidResponse:
            return "The server response was invalid."
        case let .requestFailed(statusCode):
            switch statusCode {
            case 401, 403:
                return "The NYT API key was rejected."
            case 429:
                return "The NYT API rate limit was reached."
            default:
                return "The request failed with status code \(statusCode)."
            }
        case .noConnection:
            return "No internet connection. Trying cached articles when available."
        case .timedOut:
            return "The request took too long. Please try again."
        case .decodingFailed:
            return "The app could not read the response from the server."
        case .unknown:
            return "Something went wrong while loading the articles."
        }
    }

    static func map(_ error: Error) -> MostPopularServiceError {
        if let serviceError = error as? MostPopularServiceError {
            return serviceError
        }

        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost:
                return .noConnection
            case .timedOut:
                return .timedOut
            default:
                return .unknown
            }
        }

        return .unknown
    }
}
