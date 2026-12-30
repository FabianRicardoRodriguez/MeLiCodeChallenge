//
//  SearchHeaderView.swift
//  MeLiCodeChallenge
//

import SwiftUI

/// The yellow header with the search bar, on top of the home screen and the product list.
struct SearchHeaderView: View {

    @Bindable var search: ProductSearchModel

    var body: some View {
        ZStack(alignment: .top) {
            Rectangle()
                .fill(LinearGradient(gradient: Gradient(colors: [Colors.yellow, .white]), startPoint: .center, endPoint: .bottom))
                .edgesIgnoringSafeArea(.all)
                .frame(height: 90)

            SearchBarView(text: $search.text,
                          onSubmit: { search.submit() },
                          onCancel: { search.cancel() })
        }
    }
}
