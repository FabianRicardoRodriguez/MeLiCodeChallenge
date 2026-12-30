//
//  Product+Presentation.swift
//  MeLiCodeChallenge
//

import Foundation

// The texts the product views show, derived from the models.

extension Product {
    var priceText: String { price.formatted() }

    /// For example `12x $ 158.325`, or an empty text when the product has no installments.
    var installmentsText: String {
        guard let installments else { return "" }
        return "\(installments.quantity)x \(installments.amount.formatted())"
    }

    var shippingText: String {
        hasFreeShipping ? Constants.Products.Localizable.shippingFree
                        : Constants.Products.Localizable.shippingNotIncluded
    }
}

extension ProductDetail {
    var priceText: String { price.formatted() }

    var shippingText: String {
        hasFreeShipping ? Constants.Products.Localizable.shippingFree : ""
    }
}
