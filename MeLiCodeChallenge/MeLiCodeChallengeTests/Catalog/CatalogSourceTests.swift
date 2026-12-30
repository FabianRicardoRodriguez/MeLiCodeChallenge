//
//  CatalogSourceTests.swift
//  MeLiCodeChallengeTests
//

import Foundation
import Testing
@testable import MeLiCodeChallenge

@Suite("CatalogSource")
struct CatalogSourceTests {

    @Test("Sample data is the default; -catalog live selects the API", arguments: [
        (["App"], CatalogSource.sample),
        (["App", "-catalog", "live"], .live),
        (["App", "-catalog", "sample"], .sample),
        (["App", "-catalog", "other"], .sample),
        (["App", "-catalog"], .sample),
    ])
    func launchArgument(arguments: [String], expected: CatalogSource) {
        #expect(CatalogSource(arguments: arguments) == expected)
    }

    @Test("Money shows cents only when there are some")
    func moneyFormatting() {
        let colombia = Locale(identifier: "es_CO")
        let whole = Money(amount: 1_299_900, currencyCode: "COP").formatted(locale: colombia)
        let cents = Money(amount: Decimal(string: "24900.5")!, currencyCode: "COP").formatted(locale: colombia)

        #expect(whole.contains("1.299.900"))
        #expect(!whole.contains(","))
        #expect(cents.contains("24.900,5"))
    }
}
