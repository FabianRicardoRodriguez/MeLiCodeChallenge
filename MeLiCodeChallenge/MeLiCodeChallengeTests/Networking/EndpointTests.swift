//
//  EndpointTests.swift
//  MeLiCodeChallengeTests
//

import Foundation
import Testing
@testable import MeLiCodeChallenge

@Suite("Endpoint URLs")
struct EndpointTests {

    private let baseURL = URL(string: "https://api.mercadolibre.com")!

    @Test("Each endpoint builds the documented URL", arguments: [
        (Endpoint.categories(site: "MCO"), "https://api.mercadolibre.com/sites/MCO/categories"),
        (Endpoint.category(id: "MCO1747"), "https://api.mercadolibre.com/categories/MCO1747"),
        (Endpoint.search(site: "MCO", query: "moto"), "https://api.mercadolibre.com/sites/MCO/search?q=moto"),
        (Endpoint.categoryItems(site: "MCO", categoryID: "MCO1747"), "https://api.mercadolibre.com/sites/MCO/search?category=MCO1747"),
        (Endpoint.item(id: "MCO123"), "https://api.mercadolibre.com/items/MCO123"),
    ])
    func buildsURL(endpoint: Endpoint, expected: String) throws {
        #expect(try endpoint.url(relativeTo: baseURL).absoluteString == expected)
    }

    @Test("Search text with spaces, accents and symbols is percent-encoded")
    func encodesSearchText() throws {
        let url = try Endpoint.search(site: "MCO", query: "portátil lenovo & más 1+1=2").url(relativeTo: baseURL)

        #expect(url.absoluteString ==
                "https://api.mercadolibre.com/sites/MCO/search?q=port%C3%A1til%20lenovo%20%26%20m%C3%A1s%201%2B1%3D2")
        // The query still has exactly one parameter, and it decodes to the original text.
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems
        #expect(items == [URLQueryItem(name: "q", value: "portátil lenovo & más 1+1=2")])
    }
}
