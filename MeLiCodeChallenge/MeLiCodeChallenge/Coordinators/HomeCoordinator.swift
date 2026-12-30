//
//  HomeCoordinator.swift
//  MeLiCodeChallenge
//
//  Created by Fabián Ricardo Rodríguez Avellaneda on 22/06/21.
//

import SwiftUI

@MainActor
class HomeCoordinator {
    var navigationController: UINavigationController
    private let repository: any CatalogRepository

    //MARK: - Constructor
    init(navigationController: UINavigationController,
         repository: any CatalogRepository = CatalogSource().makeRepository()) {
        self.navigationController = navigationController
        self.repository = repository

        setUpNavigationController()
        setUpRootViewController()
    }
}

extension HomeCoordinator: Coordinator {

    //MARK: - SetUp
    func setUpNavigationController() {
        self.navigationController.navigationBar.prefersLargeTitles = true
    }

    //MARK: - Navigation

    func setUpRootViewController() {
        let view = HomeView(viewModel: HomeViewModel(repository: repository),
                            onSelectCategory: { [weak self] in self?.navigateToProducts(of: $0) },
                            onSelectProduct: { [weak self] in self?.navigateToProduct(withProductId: $0.id) })
        let viewController = UIHostingController(rootView: view)
        viewController.title = Constants.Categories.Localizable.title

        self.navigationController.pushViewController(viewController, animated: true)
    }

    func navigateToProducts(of category: Category) {
        let view = ProductListView(viewModel: ProductListViewModel(category: category, repository: repository),
                                   onSelectProduct: { [weak self] in self?.navigateToProduct(withProductId: $0.id) })
        let vc = UIHostingController(rootView: view)
        vc.title = Constants.Products.Localizable.titleList
        self.navigationController.pushViewController(vc, animated: true)
    }

    func navigateToProduct(withProductId productId: String) {
        let view = ProductDetailView(viewModel: ProductDetailViewModel(productID: productId, repository: repository))
        let vc = UIHostingController(rootView: view)
        vc.title = Constants.Products.Localizable.titleDetail
        self.navigationController.pushViewController(vc, animated: true)
    }
}
