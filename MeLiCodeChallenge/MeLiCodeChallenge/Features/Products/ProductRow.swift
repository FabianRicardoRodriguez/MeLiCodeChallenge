//
//  ProductRow.swift
//  MeLiCodeChallenge
//

import SwiftUI

/// A product in a list: thumbnail, title, price, installments and shipping.
struct ProductRow: View {

    let product: Product

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // With accessibility text sizes the labels go under the thumbnail,
        // so the text has the full width of the row.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))

        layout {
            RemoteImage(url: product.thumbnailURL)
                .scaledToFit()
                .frame(width: 100, height: 100)
                .background(Color.thumbnailBackground)
                .clipShape(.rect(cornerRadius: 20))

            labels
        }
        .padding(10)
        .frame(maxWidth: .infinity, minHeight: 180, alignment: .leading)
        .background(Color.cardBackground, in: .rect(cornerRadius: 15))
        .shadow(radius: 5)
    }

    private var labels: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(product.title)
                .font(.body)
                .multilineTextAlignment(.leading)
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? 4 : 2)

            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    price
                    currency
                }
                VStack(alignment: .leading) {
                    price
                    currency
                }
            }

            if let installments = product.installmentsText {
                Text(installments)
                    .font(.subheadline)
                    .foregroundStyle(Color.priceGreen)
            }

            Text(product.shippingText)
                .font(.footnote)
                .foregroundStyle(Color.priceGreen)
        }
    }

    private var price: some View {
        Text(product.priceText)
            .font(.title)
    }

    private var currency: some View {
        Text(product.price.currencyCode)
            .font(.subheadline)
            .foregroundStyle(Color.priceGreen)
    }
}

#Preview("Light") {
    ProductRow(product: .preview)
        .padding()
}

#Preview("Dark") {
    ProductRow(product: .preview)
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("Accessibility text size") {
    ScrollView {
        ProductRow(product: .preview)
            .padding()
    }
    .dynamicTypeSize(.accessibility3)
}
