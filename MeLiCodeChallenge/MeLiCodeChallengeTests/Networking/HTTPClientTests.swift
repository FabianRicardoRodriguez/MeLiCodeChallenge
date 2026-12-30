//
//  HTTPClientTests.swift
//  MeLiCodeChallengeTests
//

import Foundation
import Testing
@testable import MeLiCodeChallenge

@Suite("URLSessionHTTPClient")
struct HTTPClientTests {

    private func makeClient(_ stub: StubURLProtocol.Stub) -> (client: URLSessionHTTPClient, baseURL: URL) {
        let (session, baseURL) = StubURLProtocol.makeSession(stub: stub)
        return (URLSessionHTTPClient(session: session, baseURL: baseURL), baseURL)
    }

    @Test("A 200 answer is decoded and the request goes to the endpoint URL")
    func decodesSuccess() async throws {
        let body = Data(#"{"id":"MCO1747","name":"Accesorios para Vehículos","picture":"https://example.com/p.png"}"#.utf8)
        let (client, baseURL) = makeClient(.init(body: body))

        let category: CategoryDTO = try await client.get(.category(id: "MCO1747"))

        #expect(category.id == "MCO1747")
        #expect(category.name == "Accesorios para Vehículos")
        #expect(category.picture == "https://example.com/p.png")
        #expect(StubURLProtocol.requestedURLs(for: baseURL).map(\.path) == ["/categories/MCO1747"])
    }

    @Test("A status outside 200...299 throws http with that status", arguments: [403, 404, 500])
    func mapsHTTPStatus(status: Int) async {
        let (client, _) = makeClient(.init(status: status, body: Data(#"{"message":"forbidden"}"#.utf8)))

        await #expect(throws: APIError.http(status: status)) {
            let _: CategoryDTO = try await client.get(.category(id: "MCO1747"))
        }
    }

    @Test("JSON of another shape throws a decoding error")
    func mapsDecodingFailure() async {
        let (client, _) = makeClient(.init(body: Data(#"{"unexpected":true}"#.utf8)))

        do throws(APIError) {
            let _: CategoryDTO = try await client.get(.category(id: "MCO1747"))
            Issue.record("Expected a decoding error")
        } catch {
            guard case .decoding = error else {
                Issue.record("Expected a decoding error, got \(error)")
                return
            }
        }
    }

    @Test("No connection throws a transport error with the URLError code")
    func mapsTransportFailure() async {
        let (client, _) = makeClient(.init(error: URLError(.notConnectedToInternet)))

        await #expect(throws: APIError.transport(.notConnectedToInternet)) {
            let _: CategoryDTO = try await client.get(.category(id: "MCO1747"))
        }
    }

    @Test("A cancelled request throws cancelled, not a transport error")
    func mapsCancellation() async {
        let (client, _) = makeClient(.init(error: URLError(.cancelled)))

        await #expect(throws: APIError.cancelled) {
            let _: CategoryDTO = try await client.get(.category(id: "MCO1747"))
        }
    }
}
