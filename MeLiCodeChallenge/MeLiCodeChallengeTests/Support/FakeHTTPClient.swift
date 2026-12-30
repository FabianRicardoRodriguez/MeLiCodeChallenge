//
//  FakeHTTPClient.swift
//  MeLiCodeChallengeTests
//

import Foundation
@testable import MeLiCodeChallenge

/// An `HTTPClient` that answers each endpoint from a table, optionally after a pause.
struct FakeHTTPClient: HTTPClient {

    /// JSON text or an error for each endpoint. An endpoint that is not listed answers 404.
    var answers: [Endpoint: Result<String, APIError>] = [:]
    /// How long each endpoint waits before it answers.
    var delays: [Endpoint: Duration] = [:]

    func get<Response: Decodable>(_ endpoint: Endpoint) async throws(APIError) -> Response {
        if let delay = delays[endpoint] {
            do {
                try await Task.sleep(for: delay)
            } catch {
                throw .cancelled
            }
        }
        guard let answer = answers[endpoint] else {
            throw .http(status: 404)
        }
        let json = try answer.get()
        do {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            return try decoder.decode(Response.self, from: Data(json.utf8))
        } catch {
            throw .decoding(description: String(describing: error))
        }
    }
}
