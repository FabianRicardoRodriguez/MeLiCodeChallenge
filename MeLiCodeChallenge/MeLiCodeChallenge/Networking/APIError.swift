//
//  APIError.swift
//  MeLiCodeChallenge
//

import Foundation

/// The one error type the networking layer throws.
///
/// Every failure of a request is mapped to one of these cases, so callers can
/// switch over them without casting.
enum APIError: Error, Equatable, Sendable {
    /// The endpoint could not be turned into a URL.
    case invalidURL
    /// The request did not reach the server or got no answer (offline, timeout, DNS).
    case transport(URLError.Code)
    /// The server answered with a status code outside 200...299.
    case http(status: Int)
    /// The answer arrived but did not match the expected JSON.
    case decoding(description: String)
    /// The request was cancelled, for example because a newer search replaced it.
    case cancelled
}

extension APIError: LocalizedError {
    /// What the error screen tells the user.
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            String(localized: "The request address is not valid.")
        case .transport:
            String(localized: "The server could not be reached. Check your connection and try again.")
        case .http(let status):
            String(localized: "The server answered with an error (\(status)).")
        case .decoding:
            String(localized: "The server answer could not be read.")
        case .cancelled:
            String(localized: "The request was cancelled.")
        }
    }
}
