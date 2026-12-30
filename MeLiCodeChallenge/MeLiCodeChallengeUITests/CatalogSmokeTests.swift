//
//  CatalogSmokeTests.swift
//  MeLiCodeChallengeUITests
//

import XCTest

/// Walks through the app's main paths on the bundled sample data.
///
/// The tests never use the network for data: the app starts with `-catalog sample`.
/// Pictures may or may not load; no test depends on them.
@MainActor
final class CatalogSmokeTests: XCTestCase {

    private var app: XCUIApplication!

    // Sample products the tests look for.
    private let computingCategory = "category-MCO1648"
    private let laptop = "product-MCO900248"
    private let keyboard = "product-MCO900285"

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        // English texts and US number formats, whatever the simulator is set to.
        app.launchArguments = ["-catalog", "sample", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()
    }

    func testBrowseFromCategoryToProductDetail() {
        // Home: the categories, and the notice that this is sample data.
        let category = app.buttons[computingCategory]
        XCTAssertTrue(category.waitForExistence(timeout: 15), "The categories did not load")
        XCTAssertEqual(category.label, "Computación")
        XCTAssertTrue(app.staticTexts["sample-data-notice"].exists)

        // Category: its products, each one a button that VoiceOver reads as one sentence.
        category.tap()
        let product = app.buttons[keyboard]
        XCTAssertTrue(product.waitForExistence(timeout: 15), "The products of the category did not load")
        XCTAssertEqual(
            readable(product.label),
            "Teclado mecánico retroiluminado en español, COP 159,900, 3 installments of COP 53,300, Free shipping"
        )
        XCTAssertEqual(productButtons.count, 3)

        // Detail: title, price, warranty and shipping of the product that was tapped.
        product.tap()
        let title = app.staticTexts["product-title"]
        XCTAssertTrue(title.waitForExistence(timeout: 15), "The product detail did not load")
        XCTAssertEqual(title.label, "Teclado mecánico retroiluminado en español")
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "159,900")).firstMatch.exists)
        XCTAssertTrue(app.staticTexts["Garantía del vendedor: 6 meses"].exists)
        XCTAssertTrue(app.staticTexts["Free shipping"].exists)

        // Back to the list and back to the home screen.
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(product.waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(category.waitForExistence(timeout: 5))
    }

    func testSearchShowsResultsAndClearingItBringsTheCategoriesBack() {
        let category = app.buttons[computingCategory]
        XCTAssertTrue(category.waitForExistence(timeout: 15), "The categories did not load")

        // The search ignores the missing accent: "portatil" finds "Portátil".
        search(for: "portatil")
        XCTAssertTrue(app.buttons[laptop].waitForExistence(timeout: 15), "The search results did not load")
        XCTAssertEqual(productButtons.count, 3)
        XCTAssertFalse(category.exists, "The categories should be replaced by the results")

        // Clearing the search leaves it: the results go away and the categories come back.
        let clearButton = app.searchFields.firstMatch.buttons.firstMatch
        XCTAssertTrue(clearButton.waitForExistence(timeout: 5))
        clearButton.tap()
        XCTAssertTrue(category.waitForExistence(timeout: 5), "The categories did not come back")
        XCTAssertEqual(productButtons.count, 0, "The old results are still on screen")
    }

    func testSearchWithoutMatchesShowsTheEmptyState() {
        XCTAssertTrue(app.buttons[computingCategory].waitForExistence(timeout: 15), "The categories did not load")

        search(for: "zzzz")

        XCTAssertTrue(app.staticTexts["No products found"].waitForExistence(timeout: 15))
        XCTAssertEqual(productButtons.count, 0)
    }

    // MARK: - Helpers

    private var productButtons: XCUIElementQuery {
        app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "product-"))
    }

    /// Currency formatting puts a no-break space between the code and the amount.
    /// This turns it into a plain space, so expected texts can be typed normally.
    private func readable(_ label: String) -> String {
        label.replacingOccurrences(of: "\u{00A0}", with: " ")
    }

    private func search(for text: String) {
        let field = app.searchFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText(text + "\n")
    }
}
