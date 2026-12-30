//
//  MeLiCodeChallengeApp.swift
//  MeLiCodeChallenge
//

import SwiftUI

@main
struct MeLiCodeChallengeApp: App {

    /// Sample data by default; the API when the app starts with `-catalog live`.
    private let source = CatalogSource()

    var body: some Scene {
        WindowGroup {
            RootView(repository: source.makeRepository(),
                     showsSampleDataNotice: source == .sample)
        }
    }
}
