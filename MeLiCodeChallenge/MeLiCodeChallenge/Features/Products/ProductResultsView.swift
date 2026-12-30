//
//  ProductResultsView.swift
//  MeLiCodeChallenge
//

import SwiftUI

/// A list of products in any load state: placeholders, rows, an empty message, or an error with retry.
/// A row navigates to `Route.product`.
struct ProductResultsView: View {

    let state: LoadState<[Product]>
    let retry: () -> Void

    var body: some View {
        switch state {
        case .loading:
            LoadingListView()
        case .loaded(let products):
            ScrollView {
                LazyVStack(spacing: 20) {
                    ForEach(products) { product in
                        NavigationLink(value: Route.product(product.id)) {
                            ProductRow(product: product)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
        case .empty:
            ContentUnavailableView("No products found", systemImage: "magnifyingglass")
        case .failed(let error):
            ErrorStateView(error: error, retry: retry)
        }
    }
}
