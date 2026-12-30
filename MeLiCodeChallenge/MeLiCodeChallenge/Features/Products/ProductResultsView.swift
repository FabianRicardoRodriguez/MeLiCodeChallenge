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
                        // VoiceOver reads the row as one button: title, price, installments, shipping.
                        .accessibilityLabel(product.accessibilityLabel)
                        .accessibilityIdentifier("product-\(product.id)")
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

#Preview("Loaded") {
    NavigationStack {
        ProductResultsView(state: .loaded([.preview]), retry: {})
    }
}

#Preview("Empty") {
    ProductResultsView(state: .empty, retry: {})
}

#Preview("Loading") {
    ProductResultsView(state: .loading, retry: {})
}
