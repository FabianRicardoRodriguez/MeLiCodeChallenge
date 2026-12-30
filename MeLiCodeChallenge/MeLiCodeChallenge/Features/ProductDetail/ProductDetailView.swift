//
//  ProductDetailView.swift
//  MeLiCodeChallenge
//

import SwiftUI

struct ProductDetailView: View {

    let viewModel: ProductDetailViewModel

    var body: some View {
        VStack {
            Rectangle()
                .fill(Colors.yellow)
                .edgesIgnoringSafeArea(.all)
                .frame(height: 1)

            switch viewModel.state {
            case .loading:
                Spacer()
                LoaderSpinnerAnimationView()
                Spacer()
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
        .task {
            await viewModel.loadIfNeeded()
        }
    }

    private func content(_ product: ProductDetail) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading) {
                TabView {
                    ForEach(product.pictures) { picture in
                        RemoteImage(url: picture.url)
                            .scaledToFit()
                    }
                }
                .tabViewStyle(PageTabViewStyle())
                .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
                .aspectRatio(1, contentMode: .fit)

                Text(product.title)
                    .font(.title)
                    .padding(.top, 10)

                HStack {
                    Text(product.priceText)
                        .font(.title)
                    Text(product.price.currencyCode)
                        .font(.system(size: 14))
                        .foregroundColor(Colors.green)
                }
                .padding(.top, 15)

                if let warranty = product.warranty {
                    Text(warranty)
                        .foregroundColor(Colors.darkGray)
                        .padding(.top, 5)
                }

                if product.hasFreeShipping {
                    HStack {
                        Image(systemName: "car")
                        Text(product.shippingText)
                    }
                    .foregroundColor(Colors.green)
                    .padding(.top, 20)
                }
            }
        }
        .padding()
    }
}

struct ProductDetailView_Previews: PreviewProvider {
    static var previews: some View {
        ProductDetailView(viewModel: ProductDetailViewModel(productID: "MCO900137",
                                                            repository: SampleCatalogRepository()))
    }
}
