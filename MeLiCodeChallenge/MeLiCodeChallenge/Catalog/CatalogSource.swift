//
//  CatalogSource.swift
//  MeLiCodeChallenge
//

import Foundation

/// Where the app reads the catalog from.
enum CatalogSource: String, Sendable {
    /// JSON bundled with the app. The default, because the public API refuses most
    /// requests without an access token.
    case sample
    /// The MercadoLibre API. Start the app with `-catalog live` to use it.
    case live

    /// Reads the `-catalog` launch argument. Anything else than `live` means sample data.
    init(arguments: [String] = ProcessInfo.processInfo.arguments) {
        if let flag = arguments.firstIndex(of: "-catalog"),
           arguments.indices.contains(flag + 1),
           let source = CatalogSource(rawValue: arguments[flag + 1]) {
            self = source
        } else {
            self = .sample
        }
    }

    func makeRepository() -> any CatalogRepository {
        switch self {
        case .sample:
            return SampleCatalogRepository()
        case .live:
            return RemoteCatalogRepository()
        }
    }

    /// The repository of the running app.
    static let current: any CatalogRepository = CatalogSource().makeRepository()
}
