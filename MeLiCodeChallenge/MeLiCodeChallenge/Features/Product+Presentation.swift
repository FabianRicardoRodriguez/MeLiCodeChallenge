//
//  Product+Presentation.swift
//  MeLiCodeChallenge
//

import Foundation

// The texts the product views show and VoiceOver reads, derived from the models.

extension Product {
    var priceText: String { price.formatted() }

    /// For example `12x $ 158.325`, or `nil` when the product has no installments.
    var installmentsText: String? {
        guard let installments else { return nil }
        return String(localized: "\(installments.quantity)x \(installments.amount.formatted())")
    }

    var shippingText: String {
        hasFreeShipping ? String(localized: "Free shipping") : String(localized: "Delivery not included")
    }

    /// The whole row as one sentence for VoiceOver:
    /// title, price, installments in words, and shipping.
    var accessibilityLabel: String {
        var parts = [title, priceText]
        if let installments {
            parts.append(String(localized: "\(installments.quantity) installments of \(installments.amount.formatted())"))
        }
        parts.append(shippingText)
        return parts.joined(separator: ", ")
    }
}

extension ProductDetail {
    var priceText: String { price.formatted() }
}
