//
//  RemoteCatalogRepositoryTests.swift
//  MeLiCodeChallengeTests
//

import Foundation
import Testing
@testable import MeLiCodeChallenge

@Suite("RemoteCatalogRepository")
struct RemoteCatalogRepositoryTests {

    private let listJSON = """
    [{"id": "A", "name": "Autos"}, {"id": "B", "name": "Belleza"}, {"id": "C", "name": "Computación "}]
    """

    private func categoryJSON(_ id: String) -> String {
        #"{"id": "\#(id)", "name": "ignored", "picture": "http://img.test/\#(id).png"}"#
    }

    // MARK: - Categories

    @Test("Categories keep the order of the list when pictures arrive out of order")
    func categoriesKeepOrder() async throws {
        var client = FakeHTTPClient()
        client.answers[.categories(site: "MCO")] = .success(listJSON)
        for id in ["A", "B", "C"] {
            client.answers[.category(id: id)] = .success(categoryJSON(id))
        }
        // The first category's picture is the slowest, the last one's the fastest.
        client.delays = [
            .category(id: "A"): .milliseconds(120),
            .category(id: "B"): .milliseconds(60),
            .category(id: "C"): .zero,
        ]
        let repository = RemoteCatalogRepository(client: client)

        let categories = try await repository.categories()

        #expect(categories.map(\.id) == ["A", "B", "C"])
        #expect(categories.map(\.name) == ["Autos", "Belleza", "Computación"])
        #expect(categories.map(\.pictureURL?.absoluteString) == [
            "https://img.test/A.png", "https://img.test/B.png", "https://img.test/C.png",
        ])
    }

    @Test("A category whose picture fails stays in the list without a picture")
    func categoriesSurviveFailedPicture() async throws {
        var client = FakeHTTPClient()
        client.answers[.categories(site: "MCO")] = .success(listJSON)
        client.answers[.category(id: "A")] = .success(categoryJSON("A"))
        client.answers[.category(id: "B")] = .failure(.http(status: 500))
        client.answers[.category(id: "C")] = .success(#"{"unexpected": true}"#)
        let repository = RemoteCatalogRepository(client: client)

        let categories = try await repository.categories()

        #expect(categories.map(\.id) == ["A", "B", "C"])
        #expect(categories[0].pictureURL != nil)
        #expect(categories[1].pictureURL == nil)
        #expect(categories[2].pictureURL == nil)
    }

    @Test("When the list itself fails, the error reaches the caller")
    func categoriesListFailure() async {
        var client = FakeHTTPClient()
        client.answers[.categories(site: "MCO")] = .failure(.http(status: 403))
        let repository = RemoteCatalogRepository(client: client)

        await #expect(throws: APIError.http(status: 403)) {
            _ = try await repository.categories()
        }
    }

    // MARK: - Products

    private let searchJSON = """
    {
      "site_id": "MCO",
      "results": [
        {
          "id": "MCO3", "title": "Portátil", "price": 2499000.5, "currency_id": "COP",
          "thumbnail": "http://x.test/t.jpg", "available_quantity": 4,
          "installments": {"quantity": 12, "amount": 208250, "rate": 0, "currency_id": "COP"},
          "shipping": {"free_shipping": true}
        },
        {"id": "MCO4", "title": "Mouse", "price": 39900}
      ]
    }
    """

    @Test("Search asks the search endpoint and maps the items")
    func searchMapsProducts() async throws {
        var client = FakeHTTPClient()
        client.answers[.search(site: "MCO", query: "portátil lenovo")] = .success(searchJSON)
        let repository = RemoteCatalogRepository(client: client)

        let products = try await repository.searchProducts(matching: "portátil lenovo")

        let first = try #require(products.first)
        #expect(first.id == "MCO3")
        #expect(first.price == Money(amount: Decimal(string: "2499000.5")!, currencyCode: "COP"))
        #expect(first.thumbnailURL?.absoluteString == "https://x.test/t.jpg")
        #expect(first.installments == .init(quantity: 12, amount: Money(amount: 208250, currencyCode: "COP")))
        #expect(first.hasFreeShipping)

        // An item with only the required fields still maps, with the site's currency.
        let second = try #require(products.last)
        #expect(second.price.currencyCode == "COP")
        #expect(second.thumbnailURL == nil)
        #expect(second.installments == nil)
        #expect(!second.hasFreeShipping)
    }

    @Test("Products of a category ask the search endpoint with the category")
    func categoryProducts() async throws {
        var client = FakeHTTPClient()
        client.answers[.categoryItems(site: "MCO", categoryID: "MCO1648")] = .success(searchJSON)
        let repository = RemoteCatalogRepository(client: client)

        let products = try await repository.products(inCategory: "MCO1648")

        #expect(products.map(\.id) == ["MCO3", "MCO4"])
    }

    @Test("A product with a null warranty and no shipping still loads")
    func detailWithNullWarranty() async throws {
        var client = FakeHTTPClient()
        client.answers[.item(id: "MCO1")] = .success("""
        {
          "id": "MCO1", "title": "Casco", "price": 189900, "currency_id": "COP",
          "pictures": [{"id": "P1", "url": "http://x.test/1.jpg", "secure_url": "https://x.test/1.jpg"}],
          "warranty": null
        }
        """)
        let repository = RemoteCatalogRepository(client: client)

        let detail = try await repository.productDetail(id: "MCO1")

        #expect(detail.warranty == nil)
        #expect(!detail.hasFreeShipping)
        #expect(detail.price == Money(amount: 189900, currencyCode: "COP"))
        #expect(detail.pictures == [.init(id: "P1", url: URL(string: "https://x.test/1.jpg"))])
    }

    @Test("Prices decode as exact decimals", arguments: ["1299900", "1299900.99", "0.1", "89.9"])
    func exactPrices(price: String) async throws {
        var client = FakeHTTPClient()
        client.answers[.search(site: "MCO", query: "x")] =
            .success(#"{"results": [{"id": "MCO2", "title": "Item", "price": \#(price)}]}"#)
        let repository = RemoteCatalogRepository(client: client)

        let products = try await repository.searchProducts(matching: "x")

        #expect(products.first?.price.amount == Decimal(string: price))
    }
}
