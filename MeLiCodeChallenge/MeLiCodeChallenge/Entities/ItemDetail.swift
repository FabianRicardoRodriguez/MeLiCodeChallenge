//
//  ItemDetail.swift
//  MeLiCodeChallenge
//

import Foundation

struct ItemDetail: Decodable, Equatable, Sendable {
    let id: String
    let title: String
    let price: Decimal
    let currencyId: String
    let pictures: [Picture]
    let shipping: Shipping?
    /// The API sends `null` for items without a warranty.
    let warranty: String?
}
