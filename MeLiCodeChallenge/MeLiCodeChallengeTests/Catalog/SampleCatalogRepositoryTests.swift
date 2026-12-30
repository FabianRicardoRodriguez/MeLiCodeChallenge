//
//  SampleCatalogRepositoryTests.swift
//  MeLiCodeChallengeTests
//

import Foundation
import Testing
@testable import MeLiCodeChallenge

@Suite("SampleCatalogRepository")
struct SampleCatalogRepositoryTests {

    // The tests are hosted by the app, so the sample files are in the main bundle.
    private let repository = SampleCatalogRepository(delay: .zero)

    @Test("The bundled categories decode and have https pictures")
    func categories() async throws {
        let categories = try await repository.categories()

        #expect(categories.count == 13)
        #expect(categories.first?.name == "Accesorios para Vehículos")
        #expect(categories.allSatisfy { $0.pictureURL?.scheme == "https" })
    }

    @Test("Every category has products, and every product has a detail")
    func everyProductHasADetail() async throws {
        for category in try await repository.categories() {
            let products = try await repository.products(inCategory: category.id)
            #expect(!products.isEmpty, "\(category.name) has no sample products")

            for product in products {
                let detail = try await repository.productDetail(id: product.id)
                #expect(detail.title == product.title)
                #expect(detail.price == product.price)
                #expect(!detail.pictures.isEmpty)
            }
        }
    }

    @Test("Search ignores case and accents and needs every word", arguments: [
        ("portatil", 3),          // the laptop, the portable speaker and the laptop backpack
        ("PORTÁTIL ssd", 1),
        ("casco moto", 1),
        ("no existe este producto", 0),
    ])
    func search(query: String, expectedCount: Int) async throws {
        let products = try await repository.searchProducts(matching: query)

        #expect(products.count == expectedCount)
    }

    @Test("The sample data has a product without warranty, as the API has")
    func nullWarranty() async throws {
        let products = try await repository.searchProducts(matching: "forros asientos")
        let product = try #require(products.first)

        let detail = try await repository.productDetail(id: product.id)

        #expect(detail.warranty == nil)
    }

    @Test("An unknown product answers 404, as the API does")
    func unknownProduct() async {
        await #expect(throws: APIError.http(status: 404)) {
            _ = try await repository.productDetail(id: "MCO0")
        }
    }
}
