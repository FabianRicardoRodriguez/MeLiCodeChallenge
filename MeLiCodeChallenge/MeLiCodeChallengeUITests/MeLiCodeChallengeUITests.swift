//
//  MeLiCodeChallengeUITests.swift
//  MeLiCodeChallengeUITests
//
//  Created by Fabián Ricardo Rodríguez Avellaneda on 30/05/21.
//

import XCTest

final class MeLiCodeChallengeUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    // XCUIApplication is isolated to the main actor in Swift 6.
    @MainActor
    func testExample() throws {
        let app = XCUIApplication()
        app.launch()
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
