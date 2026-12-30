//
//  PreviewData.swift
//  MeLiCodeChallenge
//

#if DEBUG
import Foundation

// Models for Xcode previews.

extension Category {
    static let preview = Category(id: "MCO1648", name: "Computación", pictureURL: nil)
}

extension Product {
    static let preview = Product(
        id: "MCO900248",
        title: "Portátil 14 pulgadas 8 GB RAM 256 GB SSD",
        price: Money(amount: 1_899_900, currencyCode: "COP"),
        thumbnailURL: nil,
        installments: .init(quantity: 12, amount: Money(amount: 158_325, currencyCode: "COP")),
        hasFreeShipping: true
    )
}
#endif
