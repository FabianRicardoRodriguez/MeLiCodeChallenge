//
//  Item.swift
//  MeLiCodeChallenge
//

import Foundation

struct Item: Decodable, Equatable, Sendable {
    let id: String
    let title: String
    /// Money is `Decimal`, not a binary floating point type, so no cents are lost.
    let price: Decimal
    let thumbnail: String?
    let installments: Installments?
    let shipping: Shipping?
    let currencyId: String?
    let availableQuantity: Int?
}
