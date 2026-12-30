//
//  HomeView.swift
//  MeLiCodeChallenge
//

import SwiftUI

struct HomeView: View {

    let viewModel: HomeViewModel
    let onSelectCategory: (Category) -> Void
    let onSelectProduct: (Product) -> Void

    var body: some View {
        VStack {
            SearchHeaderView(search: viewModel.search)

            if let results = viewModel.search.results {
                ProductResultsView(state: results,
                                   retry: { viewModel.search.submit() },
                                   onSelect: onSelectProduct)
            } else {
                categories
            }
        }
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
                    ForEach(categories) { category in
                        CategoryCard(category: category)
                            .onTapGesture {
                                onSelectCategory(category)
                            }
                    }
                }
                .padding(.horizontal, 25)
                .padding(.bottom, 25)
            }
            .padding(.bottom, 1)
        case .empty:
            ContentUnavailableView("No categories", systemImage: "square.grid.2x2")
        case .failed(let error):
            ErrorStateView(error: error) {
                Task { await viewModel.loadCategories() }
            }
        }
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView(viewModel: HomeViewModel(repository: SampleCatalogRepository()),
                 onSelectCategory: { _ in },
                 onSelectProduct: { _ in })
    }
}
