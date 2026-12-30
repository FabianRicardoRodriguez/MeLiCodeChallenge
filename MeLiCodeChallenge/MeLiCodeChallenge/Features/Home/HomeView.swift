//
//  HomeView.swift
//  MeLiCodeChallenge
//

import SwiftUI

struct HomeView: View {

    @State private var viewModel: HomeViewModel
    private let showsSampleDataNotice: Bool

    init(repository: any CatalogRepository, showsSampleDataNotice: Bool = false) {
        _viewModel = State(initialValue: HomeViewModel(repository: repository))
        self.showsSampleDataNotice = showsSampleDataNotice
    }

    var body: some View {
        Group {
            if let results = viewModel.search.results {
                ProductResultsView(state: results) {
                    viewModel.search.submit()
                }
            } else {
                categories
            }
        }
        .navigationTitle("Categories")
        .brandNavigationBar()
        .productSearch(viewModel.search)
        .task {
            await viewModel.loadCategoriesIfNeeded()
        }
    }

    @ViewBuilder
    private var categories: some View {
        switch viewModel.categories {
        case .loading:
            LoadingListView()
        case .loaded(let categories):
            ScrollView {
                LazyVStack(spacing: 25) {
                    if showsSampleDataNotice {
                        SampleDataNotice()
                    }
                    ForEach(categories) { category in
                        NavigationLink(value: Route.category(category)) {
                            CategoryCard(category: category)
                        }
                        .buttonStyle(.plain)
                        // VoiceOver reads the card as one button with the category's name.
                        .accessibilityLabel(category.name)
                        .accessibilityIdentifier("category-\(category.id)")
                    }
                }
                .padding(25)
            }
        case .empty:
            ContentUnavailableView("No categories", systemImage: "square.grid.2x2")
        case .failed(let error):
            ErrorStateView(error: error) {
                Task { await viewModel.loadCategories() }
            }
        }
    }
}

/// Tells the user that the catalog on screen is bundled sample data.
private struct SampleDataNotice: View {
    var body: some View {
        Label("Sample data. The public API now needs an access token.", systemImage: "shippingbox")
            .font(.footnote)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityIdentifier("sample-data-notice")
    }
}

#Preview("Sample data") {
    NavigationStack {
        HomeView(repository: SampleCatalogRepository(), showsSampleDataNotice: true)
    }
}

#Preview("Dark") {
    NavigationStack {
        HomeView(repository: SampleCatalogRepository())
    }
    .preferredColorScheme(.dark)
}
