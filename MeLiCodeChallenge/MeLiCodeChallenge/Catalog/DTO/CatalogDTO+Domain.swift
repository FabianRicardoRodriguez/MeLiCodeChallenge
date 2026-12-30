//
//  CatalogDTO+Domain.swift
//  MeLiCodeChallenge
//

import Foundation

// Mapping from API shapes to the app's models. This is the only place that knows both.

extension CategoryDTO {
    /// - Parameter picture: the picture link from the single-category endpoint, when it loaded.
    func toDomain(picture: String? = nil) -> Category {
        Category(id: id,
                 name: name.trimmingCharacters(in: .whitespaces),
                 pictureURL: (picture ?? self.picture).flatMap { URL(secure: $0) })
    }
}

extension ItemDTO {
    /// - Parameter defaultCurrency: used when the item carries no currency.
    func toDomain(defaultCurrency: String) -> Product {
        let currency = currencyId ?? defaultCurrency
        return Product(
            id: id,
            title: title,
            price: Money(amount: price, currencyCode: currency),
            thumbnailURL: thumbnail.flatMap { URL(secure: $0) },
            installments: installments.map {
                Product.Installments(quantity: $0.quantity,
                                     amount: Money(amount: $0.amount, currencyCode: $0.currencyId ?? currency))
            },
            hasFreeShipping: shipping?.freeShipping ?? false
        )
    }
}

extension ItemDetailDTO {
    func toDomain() -> ProductDetail {
        ProductDetail(
            id: id,
            title: title,
            price: Money(amount: price, currencyCode: currencyId),
            pictures: pictures.map { ProductDetail.Picture(id: $0.id, url: URL(secure: $0.secureUrl)) },
            warranty: warranty,
            hasFreeShipping: shipping?.freeShipping ?? false
        )
    }
}
