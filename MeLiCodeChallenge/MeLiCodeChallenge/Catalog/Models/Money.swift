//
//  Money.swift
//  MeLiCodeChallenge
//

import Foundation

/// An amount in a currency. The amount is `Decimal`, so no cents are lost.
struct Money: Hashable, Sendable {
    let amount: Decimal
    /// ISO 4217 code, for example `COP`.
    let currencyCode: String

    /// The amount with the currency symbol of the locale, for example `$ 1.299.900` in Colombia.
    /// Cents are shown only when the amount has them.
    func formatted(locale: Locale = .current) -> String {
        amount.formatted(
            .currency(code: currencyCode)
            .precision(.fractionLength(0...2))
            .locale(locale)
        )
    }
}
