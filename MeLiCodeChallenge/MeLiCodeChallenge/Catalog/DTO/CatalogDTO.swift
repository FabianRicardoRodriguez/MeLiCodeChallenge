//
//  CatalogDTO.swift
//  MeLiCodeChallenge
//

import Foundation

// The JSON shapes of the MercadoLibre API. Only the catalog repositories use them;
// the rest of the app works with `Category`, `Product` and `ProductDetail`.
// Keys are converted from snake_case by the decoder (`currency_id` -> `currencyId`).

struct CategoryDTO: Decodable, Equatable, Sendable {
    let id: String
    let name: String
    /// Only the single-category endpoint sends the picture.
    let picture: String?
}

/// The answer of the search endpoint.
struct SearchResponseDTO: Decodable, Equatable, Sendable {
    let results: [ItemDTO]
}

struct ItemDTO: Decodable, Equatable, Sendable {
    let id: String
    let title: String
    let categoryId: String?
    let price: Decimal
    let currencyId: String?
    let thumbnail: String?
    let installments: InstallmentsDTO?
    let shipping: ShippingDTO?
}

struct ItemDetailDTO: Decodable, Equatable, Sendable {
    let id: String
    let title: String
    let price: Decimal
    let currencyId: String
    let pictures: [PictureDTO]
    let shipping: ShippingDTO?
    /// The API sends `null` for items without a warranty.
    let warranty: String?
}

struct PictureDTO: Decodable, Equatable, Sendable {
    let id: String
    let secureUrl: String
}

struct InstallmentsDTO: Decodable, Equatable, Sendable {
    let quantity: Int
    let amount: Decimal
    let currencyId: String?
}

struct ShippingDTO: Decodable, Equatable, Sendable {
    let freeShipping: Bool
}
