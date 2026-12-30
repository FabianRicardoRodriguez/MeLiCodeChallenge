//
//  ProductListView.swift
//  MeLiCodeChallenge
//

import SwiftUI

struct ProductListView: View {

    @State private var viewModel: ProductListViewModel

    init(category: Category, repository: any CatalogRepository) {
        _viewModel = State(initialValue: ProductListViewModel(category: category, repository: repository))
    }

    var body: some View {
        ProductResultsView(state: viewModel.content) {
            Task { await viewModel.retry() }
        }
        .navigationTitle(viewModel.category.name)
        .brandNavigationBar()
        .productSearch(viewModel.search)
        .task {
            await viewModel.loadProductsIfNeeded()
        }
    }
}

struct ProductListView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ProductListView(category: Category(id: "MCO1648", name: "Computación", pictureURL: nil),
                            repository: SampleCatalogRepository())
        }
    }
}
