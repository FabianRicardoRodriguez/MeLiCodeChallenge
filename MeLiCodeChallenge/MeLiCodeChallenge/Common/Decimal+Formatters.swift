//
//  Decimal+Formatters.swift
//  MeLiCodeChallenge
//

import Foundation

extension Decimal {
    /// Formats a price with a `$` symbol and the locale's grouping,
    /// for example `$1,299,900` in the United States and `$ 1.299.900` in Colombia.
    func currencyFormat(locale: Locale = .current) -> String {
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .currency
        formatter.currencySymbol = "$"
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        return formatter.string(from: self as NSDecimalNumber) ?? "$ 0"
    }
}
