//
//  Installments.swift
//  MeLiCodeChallenge
//

import Foundation

// JSON keys are converted from snake_case by the decoder (`currency_id` -> `currencyId`).
struct Installments: Decodable, Equatable, Sendable {
    let quantity: Int
    let amount: Decimal
    let rate: Decimal?
    let currencyId: String?
}
