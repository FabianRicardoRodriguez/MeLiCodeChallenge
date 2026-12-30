//
//  RootView.swift
//  MeLiCodeChallenge
//

import SwiftUI

/// The screens a user can navigate to from the home screen.
enum Route: Hashable {
    case category(Category)
    case product(Product.ID)
}

/// The navigation of the app: the home screen, and the screens pushed on top of it.
///
/// Screens navigate with `NavigationLink(value:)` and a `Route`. This view is the only
/// place that knows which view shows a route, which is what the coordinator did before.
struct RootView: View {

    let repository: any CatalogRepository
    var showsSampleDataNotice = false

    @State private var path: [Route] = []

    var body: some View {
        NavigationStack(path: $path) {
            HomeView(repository: repository, showsSampleDataNotice: showsSampleDataNotice)
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .category(let category):
                        ProductListView(category: category, repository: repository)
                    case .product(let id):
                        ProductDetailView(productID: id, repository: repository)
                    }
                }
        }
    }
}

struct RootView_Previews: PreviewProvider {
    static var previews: some View {
        RootView(repository: SampleCatalogRepository(), showsSampleDataNotice: true)
    }
}
