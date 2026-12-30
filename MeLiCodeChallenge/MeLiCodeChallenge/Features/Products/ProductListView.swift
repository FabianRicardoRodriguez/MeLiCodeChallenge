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

#Preview {
    NavigationStack {
        ProductListView(category: .preview, repository: SampleCatalogRepository())
    }
}
