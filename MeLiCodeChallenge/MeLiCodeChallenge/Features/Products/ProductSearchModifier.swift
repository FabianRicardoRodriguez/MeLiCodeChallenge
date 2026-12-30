//
//  ProductSearchModifier.swift
//  MeLiCodeChallenge
//

import SwiftUI

extension View {
    /// Adds the product search field to a screen and connects it to a `ProductSearchModel`.
    func productSearch(_ search: ProductSearchModel) -> some View {
        modifier(ProductSearchModifier(search: search))
    }
}

private struct ProductSearchModifier: ViewModifier {

    @Bindable var search: ProductSearchModel

    func body(content: Content) -> some View {
        content
            // The drawer keeps the field under the title, where the app always had it.
            .searchable(text: $search.text,
                        placement: .navigationBarDrawer(displayMode: .always),
                        prompt: "Search products")
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .onSubmit(of: .search) {
                search.submit()
            }
            .onChange(of: search.text) { _, text in
                // Cancel and the clear button both empty the text. Leave the search then.
                if text.isEmpty {
                    search.cancel()
                }
            }
    }
}
