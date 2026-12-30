//
//  ProductDetailViewModel.swift
//  MeLiCodeChallenge
//

import Foundation
import Observation

/// The state of the detail screen of one product.
@MainActor
@Observable
final class ProductDetailViewModel {

    let productID: Product.ID
    private(set) var state: LoadState<ProductDetail> = .loading

    private let repository: any CatalogRepository

    init(productID: Product.ID, repository: any CatalogRepository) {
        self.productID = productID
        self.repository = repository
    }

    func loadIfNeeded() async {
        if case .loaded = state { return }
        await load()
    }

    func load() async {
        state = .loading
        do throws(APIError) {
            state = .loaded(try await repository.productDetail(id: productID))
        } catch {
            guard error != .cancelled else { return }
            state = .failed(error)
        }
    }
}
