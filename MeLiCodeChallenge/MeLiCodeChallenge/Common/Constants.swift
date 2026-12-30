//
//  Constants.swift
//  MeLiCodeChallenge
//
//  Created by Fabián Ricardo Rodríguez Avellaneda on 19/06/21.
//

import Foundation

struct Constants{
    struct Categories {
        // Localizable value
        struct Localizable {
            static let title = "categories.navigationBar.title".localized(inContext: HomeCoordinator.self)
            static let alertErrorTitle = "categories.alert.error.title".localized(inContext: HomeCoordinator.self)
            static let alertErrorDescription = "categories.alert.error.description".localized(inContext: HomeCoordinator.self)
            static let alertErrorButton = "categories.alert.error.button".localized(inContext: HomeCoordinator.self)
        }
    }
    
    struct Products {
        // Localizable values
        struct Localizable {
            static let titleList = "navigationBar.title.products".localized(inContext: HomeCoordinator.self)
            static let titleDetail = "navigationBar.title.product.detail".localized(inContext: HomeCoordinator.self)
            static let shippingFree = "product.shipping.free".localized(inContext: HomeCoordinator.self)
            static let shippingNotIncluded = "product.shipping.notincluded".localized(inContext: HomeCoordinator.self)
        }
    }
}
