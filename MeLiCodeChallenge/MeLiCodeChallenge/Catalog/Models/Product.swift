//
//  Product.swift
//  MeLiCodeChallenge
//

import Foundation

/// A product in a list: the result of a search or the content of a category.
struct Product: Identifiable, Hashable, Sendable {

    struct Installments: Hashable, Sendable {
        let quantity: Int
        let amount: Money
    }

    let id: String
    let title: String
    let price: Money
    let thumbnailURL: URL?
    let installments: Installments?
    let hasFreeShipping: Bool
}

/// A product with everything its detail screen shows.
struct ProductDetail: Identifiable, Hashable, Sendable {

    struct Picture: Identifiable, Hashable, Sendable {
        let id: String
        let url: URL?
    }

    let id: String
    let title: String
    let price: Money
    let pictures: [Picture]
    /// `nil` when the seller gives no warranty information.
    let warranty: String?
    let hasFreeShipping: Bool
}
