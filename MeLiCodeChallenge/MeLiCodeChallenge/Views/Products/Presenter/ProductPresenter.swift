//
//  ProductPresenter.swift
//  MeLiCodeChallenge
//

import Foundation

@MainActor
class ProductPresenter {

    private let repository: any CatalogRepository
    private var view: ProductListViewProtocol

    init(repository: any CatalogRepository, view: ProductListViewProtocol) {
        self.repository = repository
        self.view = view
    }
}

extension ProductPresenter: ProductPresenterProtocol {
    func loadProducts(byCategory categoryId: String) {
        view.isLoadingObservable = true

        Task {
            do throws(APIError) {
                view.refreshProductsCards(data: try await repository.products(inCategory: categoryId))
                view.isLoadingObservable = false
            } catch {
                view.showErrorObservable = true
            }
        }
    }

    func loadProducts(byQuery query: String) {
        view.isLoadingObservable = true

        Task {
            do throws(APIError) {
                view.refreshProductsCards(data: try await repository.searchProducts(matching: query))
                view.isLoadingObservable = false
            } catch {
                view.showErrorObservable = true
            }
        }
    }
}
