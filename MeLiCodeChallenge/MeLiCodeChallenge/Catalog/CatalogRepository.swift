//
//  CatalogRepository.swift
//  MeLiCodeChallenge
//

import Foundation

/// Everything the screens need from the marketplace catalog.
///
/// The screens depend on this protocol only. `RemoteCatalogRepository` talks to the
/// MercadoLibre API, `SampleCatalogRepository` reads JSON bundled with the app, and
/// tests use a stub.
protocol CatalogRepository: Sendable {

    /// The top-level categories with their pictures, in the order the API lists them.
    func categories() async throws(APIError) -> [Category]

    /// The products of a category.
    func products(inCategory categoryID: Category.ID) async throws(APIError) -> [Product]

    /// The products that match a free text search.
    func searchProducts(matching query: String) async throws(APIError) -> [Product]

    /// One product with its pictures.
    func productDetail(id: Product.ID) async throws(APIError) -> ProductDetail
}

/// The MercadoLibre site the app shows.
enum Site {
    /// Colombia.
    static let colombia = "MCO"
    static let colombiaCurrency = "COP"
}
