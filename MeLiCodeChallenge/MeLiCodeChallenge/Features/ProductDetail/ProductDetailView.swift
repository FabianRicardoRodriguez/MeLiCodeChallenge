//
//  ProductDetailView.swift
//  MeLiCodeChallenge
//

import SwiftUI

struct ProductDetailView: View {

    @State private var viewModel: ProductDetailViewModel

    init(productID: Product.ID, repository: any CatalogRepository) {
        _viewModel = State(initialValue: ProductDetailViewModel(productID: productID, repository: repository))
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading:
                LoaderSpinnerAnimationView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .loaded(let product):
                content(product)
            case .empty:
                ContentUnavailableView("No products found", systemImage: "magnifyingglass")
            case .failed(let error):
                ErrorStateView(error: error) {
                    Task { await viewModel.load() }
                }
            }
        }
        .navigationTitle("Product detail")
        .brandNavigationBar()
        .task {
            await viewModel.loadIfNeeded()
        }
    }

    private func content(_ product: ProductDetail) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                pictures(of: product)

                Text(product.title)
                    .font(.title)
                    .padding(.top, 10)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("product-title")

                HStack(alignment: .firstTextBaseline) {
                    Text(product.priceText)
                        .font(.title)
                    Text(product.price.currencyCode)
                        .font(.subheadline)
                        .foregroundStyle(Color.priceGreen)
                        // The formatted price already tells VoiceOver the currency.
                        .accessibilityHidden(true)
                }
                .padding(.top, 15)

                if let warranty = product.warranty {
                    Text(warranty)
                        .foregroundStyle(.secondary)
                        .padding(.top, 5)
                }

                if product.hasFreeShipping {
                    Label("Free shipping", systemImage: "car")
                        .foregroundStyle(Color.priceGreen)
                        .padding(.top, 20)
                }
            }
            .padding()
        }
        .scrollIndicators(.hidden)
    }

    private func pictures(of product: ProductDetail) -> some View {
        TabView {
            ForEach(Array(product.pictures.enumerated()), id: \.element.id) { index, picture in
                RemoteImage(url: picture.url)
                    .scaledToFit()
                    .accessibilityLabel("Picture \(index + 1) of \(product.pictures.count)")
                    .accessibilityAddTraits(.isImage)
            }
        }
        .tabViewStyle(.page)
        .indexViewStyle(.page(backgroundDisplayMode: .always))
        .aspectRatio(1, contentMode: .fit)
    }
}

#Preview("Sample product") {
    NavigationStack {
        ProductDetailView(productID: "MCO900248", repository: SampleCatalogRepository())
    }
}

#Preview("Not found, dark") {
    NavigationStack {
        ProductDetailView(productID: "missing", repository: SampleCatalogRepository())
    }
    .preferredColorScheme(.dark)
}
