//
//  StubURLProtocol.swift
//  MeLiCodeChallengeTests
//

import Foundation
import os

/// A `URLProtocol` that answers requests from memory, so tests never touch the network.
///
/// Each test registers its own stub and gets its own host name. Tests can run in
/// parallel because no two tests share a stub.
final class StubURLProtocol: URLProtocol {

    struct Stub: Sendable {
        var status = 200
        var body = Data()
        var error: URLError?
    }

    private struct State {
        var stubs: [String: Stub] = [:]
        var requests: [String: [URL]] = [:]
    }

    private static let state = OSAllocatedUnfairLock(initialState: State())

    /// Registers a stub and returns a session and base URL that reach it.
    static func makeSession(stub: Stub) -> (session: URLSession, baseURL: URL) {
        let host = "stub-\(UUID().uuidString.lowercased()).test"
        state.withLock { $0.stubs[host] = stub }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return (URLSession(configuration: configuration), URL(string: "https://\(host)")!)
    }

    /// The URLs requested from a base URL, in order.
    static func requestedURLs(for baseURL: URL) -> [URL] {
        state.withLock { $0.requests[baseURL.host ?? ""] ?? [] }
    }

    override class func canInit(with request: URLRequest) -> Bool {
        guard let host = request.url?.host else { return false }
        return state.withLock { $0.stubs[host] != nil }
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let url = request.url, let host = url.host else {
            client?.urlProtocol(self, didFailWithError: URLError(.badURL))
            return
        }
        let stub = Self.state.withLock { state -> Stub? in
            state.requests[host, default: []].append(url)
            return state.stubs[host]
        }
        guard let stub else {
            client?.urlProtocol(self, didFailWithError: URLError(.unsupportedURL))
            return
        }
        if let error = stub.error {
            client?.urlProtocol(self, didFailWithError: error)
            return
        }
        let response = HTTPURLResponse(url: url, statusCode: stub.status, httpVersion: "HTTP/1.1", headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: stub.body)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
