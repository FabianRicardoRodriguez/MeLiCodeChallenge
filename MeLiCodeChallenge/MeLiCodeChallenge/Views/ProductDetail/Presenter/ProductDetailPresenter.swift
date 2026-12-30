//
//  ProductDetailPresenter.swift
//  MeLiCodeChallenge
//

import Foundation

@MainActor
class ProductDetailPresenter {

    private let repository: any CatalogRepository
    private var view: ProductDetailViewProtocol

    init(repository: any CatalogRepository, view: ProductDetailViewProtocol) {
        self.repository = repository
        self.view = view
    }
}

extension ProductDetailPresenter: ProductDetailPresenterProtocol {
    func loadProductDetail(byProductId productId: String) {
        Task {
            do throws(APIError) {
                view.refreshProductDetail(data: try await repository.productDetail(id: productId))
                view.isLoadingObservable = false
            } catch {
                view.showErrorObservable = true
            }
        }
    }
}
