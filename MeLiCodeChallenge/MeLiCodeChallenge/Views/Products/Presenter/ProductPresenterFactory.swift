//
//  ProductPresenterFactory.swift
//  MeLiCodeChallenge
//

import Foundation

@MainActor
struct ProductPresenterFactory {
    var presenter: ProductPresenterProtocol

    init(observableObject: ProductListViewProtocol) {
        presenter = ProductPresenter(repository: CatalogSource.current, view: observableObject)
    }
}
