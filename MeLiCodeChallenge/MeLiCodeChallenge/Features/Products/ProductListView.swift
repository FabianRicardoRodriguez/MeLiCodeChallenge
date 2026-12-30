//
//  ProductListView.swift
//  MeLiCodeChallenge
//

import SwiftUI

struct ProductListView: View {

    let viewModel: ProductListViewModel
    let onSelectProduct: (Product) -> Void

    var body: some View {
        VStack {
            SearchHeaderView(search: viewModel.search)

            ProductResultsView(state: viewModel.content,
                               retry: { Task { await viewModel.retry() } },
                               onSelect: onSelectProduct)
        }
        .task {
            await viewModel.loadProductsIfNeeded()
        }
    }
}
