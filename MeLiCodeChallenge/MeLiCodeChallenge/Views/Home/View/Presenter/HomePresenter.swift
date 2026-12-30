//
//  HomePresenter.swift
//  MeLiCodeChallenge
//

import Foundation

@MainActor
class HomePresenter {

    // MARK: - Properties
    private let repository: any CatalogRepository
    private var view: HomeViewProtocol

    init(repository: any CatalogRepository, view: HomeViewProtocol) {
        self.repository = repository
        self.view = view
    }
}

extension HomePresenter: HomePresenterProtocol {

    func loadCategories() {
        view.isLoadingObservable = true

        Task {
            do throws(APIError) {
                // The repository returns the categories in order and with their pictures.
                view.refreshCategoriesCards(data: try await repository.categories())
                view.isLoadingObservable = false
            } catch {
                view.showErrorObservable = true
            }
        }
    }

    func loadProducts(byText text: String) {
        view.isLoadingObservable = true

        Task {
            do throws(APIError) {
                view.refreshProductsCards(data: try await repository.searchProducts(matching: text))
                view.isLoadingObservable = false
            } catch {
                view.showErrorObservable = true
            }
        }
    }
}
