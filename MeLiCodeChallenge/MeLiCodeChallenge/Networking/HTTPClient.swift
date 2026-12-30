//
//  HTTPClient.swift
//  MeLiCodeChallenge
//

import Foundation
import os

/// Loads and decodes one API endpoint.
///
/// The protocol is the seam for tests: unit tests use `URLSessionHTTPClient` with a
/// stubbed `URLProtocol`, and layers above it can use a fake client.
protocol HTTPClient: Sendable {
    func get<Response: Decodable>(_ endpoint: Endpoint) async throws(APIError) -> Response
}

/// The `URLSession` implementation of `HTTPClient`.
struct URLSessionHTTPClient: HTTPClient {

    static let productionBaseURL = URL(string: "https://api.mercadolibre.com")!

    private let session: URLSession
    private let baseURL: URL
    private let logger = Logger(subsystem: "com.MeLiCodeChallenge", category: "Networking")

    init(session: URLSession = .shared, baseURL: URL = URLSessionHTTPClient.productionBaseURL) {
        self.session = session
        self.baseURL = baseURL
    }

    func get<Response: Decodable>(_ endpoint: Endpoint) async throws(APIError) -> Response {
        let url = try endpoint.url(relativeTo: baseURL)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url)
        } catch let error as URLError where error.code == .cancelled {
            throw .cancelled
        } catch is CancellationError {
            throw .cancelled
        } catch let error as URLError {
            logger.error("Request failed: \(url.absoluteString, privacy: .public) \(error.code.rawValue)")
            throw .transport(error.code)
        } catch {
            logger.error("Request failed: \(url.absoluteString, privacy: .public) \(error.localizedDescription)")
            throw .transport(.unknown)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw .transport(.badServerResponse)
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            logger.error("Status \(httpResponse.statusCode) for \(url.absoluteString, privacy: .public)")
            throw .http(status: httpResponse.statusCode)
        }

        do {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            return try decoder.decode(Response.self, from: data)
        } catch {
            logger.error("Decoding failed for \(url.absoluteString, privacy: .public): \(String(describing: error))")
            throw .decoding(description: String(describing: error))
        }
    }
}
