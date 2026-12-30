//
//  ProductListViewModel.swift
//  MeLiCodeChallenge
//

import Foundation
import Observation

/// The state of the product list of one category, with a product search.
@MainActor
@Observable
final class ProductListViewModel {

    let category: Category
    let search: ProductSearchModel

    private(set) var products: LoadState<[Product]> = .loading
    private let repository: any CatalogRepository

    init(category: Category, repository: any CatalogRepository) {
        self.category = category
        self.repository = repository
        self.search = ProductSearchModel(repository: repository)
    }

    /// What the list shows: the search results while a search is active,
    /// and the products of the category otherwise.
    var content: LoadState<[Product]> {
        search.results ?? products
    }

    func loadProductsIfNeeded() async {
        if case .loaded = products { return }
        await loadProducts()
    }

    func loadProducts() async {
        products = .loading
        do throws(APIError) {
            let list = try await repository.products(inCategory: category.id)
            products = list.isEmpty ? .empty : .loaded(list)
        } catch {
            guard error != .cancelled else { return }
            products = .failed(error)
        }
    }

    /// Loads again whatever failed: the search, or the products of the category.
    func retry() async {
        if search.results != nil {
            await search.search()
        } else {
            await loadProducts()
        }
    }
}
