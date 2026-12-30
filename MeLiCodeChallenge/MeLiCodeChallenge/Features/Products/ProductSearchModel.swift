//
//  ProductSearchModel.swift
//  MeLiCodeChallenge
//

import Foundation
import Observation

/// The search of a screen: the text, and the state of its results.
///
/// The home screen and the product list both search, so both own one of these.
@MainActor
@Observable
final class ProductSearchModel {

    /// The text in the search field.
    var text = ""

    /// The state of the results, or `nil` when the screen is not showing a search.
    private(set) var results: LoadState<[Product]>?

    private let repository: any CatalogRepository
    /// Counts searches. Only the answer of the latest search may change `results`.
    @ObservationIgnored private var generation = 0
    @ObservationIgnored private var task: Task<Void, Never>?

    init(repository: any CatalogRepository) {
        self.repository = repository
    }

    /// Starts a search for the current text and cancels the one in flight.
    func submit() {
        task?.cancel()
        task = Task { await search() }
    }

    /// Searches for the current text and waits for the answer.
    ///
    /// An answer that arrives after a newer search started, or after `cancel()`, is dropped.
    /// So a slow answer to an old query can never replace the results of a newer one.
    func search() async {
        let query = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            cancel()
            return
        }

        generation += 1
        let current = generation
        results = .loading

        do throws(APIError) {
            let products = try await repository.searchProducts(matching: query)
            guard current == generation else { return }
            results = products.isEmpty ? .empty : .loaded(products)
        } catch {
            guard current == generation, error != .cancelled else { return }
            results = .failed(error)
        }
    }

    /// Leaves the search: clears the text and the results.
    func cancel() {
        task?.cancel()
        task = nil
        generation += 1
        text = ""
        results = nil
    }
}
