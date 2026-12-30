//
//  HomePresenterFactory.swift
//  MeLiCodeChallenge
//

import Foundation

@MainActor
struct HomePresenterFactory {
    var presenter: HomePresenterProtocol

    init(observableObject: HomeViewProtocol) {
        presenter = HomePresenter(repository: CatalogSource.current, view: observableObject)
    }
}
