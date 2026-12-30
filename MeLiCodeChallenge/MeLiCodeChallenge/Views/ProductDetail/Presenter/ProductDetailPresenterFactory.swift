//
//  ProductDetailPresenterFactory.swift
//  MeLiCodeChallenge
//

import Foundation

@MainActor
struct ProductDetailPresenterFactory {
    var presenter: ProductDetailPresenterProtocol

    init(observableObject: ProductDetailViewProtocol) {
        presenter = ProductDetailPresenter(repository: CatalogSource.current, view: observableObject)
    }
}
