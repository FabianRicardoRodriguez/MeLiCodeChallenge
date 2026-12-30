//
//  EntityDecodingTests.swift
//  MeLiCodeChallengeTests
//

import Foundation
import Testing
@testable import MeLiCodeChallenge

@Suite("Decoding API entities")
struct EntityDecodingTests {

    private func decode<T: Decodable>(_ type: T.Type, from json: String) throws -> T {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(type, from: Data(json.utf8))
    }

    @Test("An item with a null warranty and no shipping still decodes")
    func itemDetailWithNullWarranty() throws {
        let detail = try decode(ItemDetail.self, from: """
        {
          "id": "MCO1", "title": "Casco", "price": 189900, "currency_id": "COP",
          "pictures": [{"id": "P1", "url": "http://x.test/1.jpg", "secure_url": "https://x.test/1.jpg"}],
          "warranty": null
        }
        """)

        #expect(detail.warranty == nil)
        #expect(detail.shipping == nil)
        #expect(detail.currencyId == "COP")
        #expect(detail.pictures == [Picture(id: "P1", secureUrl: "https://x.test/1.jpg")])
        // The view model shows an empty warranty line instead of failing the screen.
        #expect(detail.model.warranty == "")
    }

    @Test("Prices decode as exact decimals", arguments: [
        ("1299900", "1299900"),
        ("1299900.99", "1299900.99"),
        ("0.1", "0.1"),
        ("89.9", "89.9"),
    ])
    func exactPrices(json: String, expected: String) throws {
        let item = try decode(Item.self, from: #"{"id": "MCO2", "title": "Item", "price": \#(json)}"#)

        #expect(item.price == Decimal(string: expected))
        #expect(item.thumbnail == nil)
    }

    @Test("A search answer maps snake_case keys")
    func searchResults() throws {
        let items = try decode(Items.self, from: """
        {
          "site_id": "MCO",
          "results": [{
            "id": "MCO3", "title": "Portátil", "price": 2499000, "currency_id": "COP",
            "thumbnail": "http://x.test/t.jpg", "available_quantity": 4,
            "installments": {"quantity": 12, "amount": 208250, "rate": 0, "currency_id": "COP"},
            "shipping": {"free_shipping": true}
          }]
        }
        """)

        let item = try #require(items.results.first)
        #expect(item.currencyId == "COP")
        #expect(item.availableQuantity == 4)
        #expect(item.installments?.quantity == 12)
        #expect(item.installments?.amount == 208250)
        #expect(item.shipping?.freeShipping == true)
        #expect(item.model.thumbnailUrl?.scheme == "https")
    }

    @Test("Prices are formatted without losing cents")
    func priceFormatting() {
        let unitedStates = Locale(identifier: "en_US")
        #expect(Decimal(string: "1299900")?.currencyFormat(locale: unitedStates) == "$1,299,900")
        #expect(Decimal(string: "1299900.99")?.currencyFormat(locale: unitedStates) == "$1,299,900.99")
    }
}
