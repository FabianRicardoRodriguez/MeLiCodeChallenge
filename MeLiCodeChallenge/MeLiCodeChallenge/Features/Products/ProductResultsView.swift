//
//  ProductResultsView.swift
//  MeLiCodeChallenge
//

import SwiftUI

/// A list of products in any load state: placeholders, rows, an empty message, or an error with retry.
struct ProductResultsView: View {

    let state: LoadState<[Product]>
    let retry: () -> Void
    let onSelect: (Product) -> Void

    var body: some View {
        switch state {
        case .loading:
            LoadingListView()
        case .loaded(let products):
            ScrollView {
                LazyVStack {
                    ForEach(products) { product in
                        ProductRow(product: product)
                            .onTapGesture {
                                onSelect(product)
                            }
                            .frame(height: 180)
                            .padding()
                    }
                }
            }
            .padding(.bottom, 1)
        case .empty:
            ContentUnavailableView("No products found", systemImage: "magnifyingglass")
        case .failed(let error):
            ErrorStateView(error: error, retry: retry)
        }
    }
}
