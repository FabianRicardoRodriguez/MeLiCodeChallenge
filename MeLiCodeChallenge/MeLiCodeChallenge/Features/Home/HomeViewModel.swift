//
//  HomeViewModel.swift
//  MeLiCodeChallenge
//

import Foundation
import Observation

/// The state of the home screen: the categories, and a product search.
@MainActor
@Observable
final class HomeViewModel {

    private(set) var categories: LoadState<[Category]> = .loading
    let search: ProductSearchModel

    private let repository: any CatalogRepository

    init(repository: any CatalogRepository) {
        self.repository = repository
        self.search = ProductSearchModel(repository: repository)
    }

    /// Loads the categories unless they are already on screen.
    func loadCategoriesIfNeeded() async {
        if case .loaded = categories { return }
        await loadCategories()
    }

    /// Loads the categories. Also the retry action after a failure.
    func loadCategories() async {
        categories = .loading
        do throws(APIError) {
            let list = try await repository.categories()
            categories = list.isEmpty ? .empty : .loaded(list)
        } catch {
            // A cancelled load stays in `loading` and starts again when the screen is back.
            guard error != .cancelled else { return }
            categories = .failed(error)
        }
    }
}
