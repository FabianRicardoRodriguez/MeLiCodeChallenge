//
//  ProductRow.swift
//  MeLiCodeChallenge
//

import SwiftUI

/// A product in a list: thumbnail, title, price, installments and shipping.
struct ProductRow: View {

    let product: Product

    var body: some View {
        HStack {
            RemoteImage(url: product.thumbnailURL)
                .scaledToFit()
                .frame(width: 100, height: 100)
                .background(Colors.darkGray)
                .cornerRadius(20)
                .shadow(radius: 5)
                .padding(.leading, 10)

            labels
                .padding([.top, .bottom, .trailing], 10)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, minHeight: 180)
        .background(Colors.gray)
        .cornerRadius(15)
        .shadow(radius: 10)
    }

    private var labels: some View {
        VStack(alignment: .leading) {
            Text(product.title)
                .multilineTextAlignment(.leading)
                .lineLimit(2)

            HStack {
                Text(product.priceText)
                    .font(.title)
                Text(product.price.currencyCode)
                    .font(.system(size: 15))
                    .foregroundColor(Colors.green)
            }
            .padding(.top, 5)

            if !product.installmentsText.isEmpty {
                Text(product.installmentsText)
                    .font(.system(size: 15))
                    .foregroundColor(Colors.green)
            }

            Text(product.shippingText)
                .font(.system(size: 14))
                .padding(.top, 5)
                .foregroundColor(Colors.green)
        }
    }
}

struct ProductRow_Previews: PreviewProvider {
    static var previews: some View {
        ProductRow(product: Product(id: "1",
                                    title: "Portátil 14 pulgadas 8 GB RAM 256 GB SSD",
                                    price: Money(amount: 1_899_900, currencyCode: "COP"),
                                    thumbnailURL: nil,
                                    installments: .init(quantity: 12, amount: Money(amount: 158_325, currencyCode: "COP")),
                                    hasFreeShipping: true))
            .padding()
    }
}
