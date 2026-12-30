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
            static let title = "categories.navigationBar.title".localized(inContext: Bundle.main)
            static let alertErrorTitle = "categories.alert.error.title".localized(inContext: Bundle.main)
            static let alertErrorDescription = "categories.alert.error.description".localized(inContext: Bundle.main)
            static let alertErrorButton = "categories.alert.error.button".localized(inContext: Bundle.main)
        }
    }
    
    struct Products {
        // Localizable values
        struct Localizable {
            static let titleDetail = "navigationBar.title.product.detail".localized(inContext: Bundle.main)
            static let shippingFree = "product.shipping.free".localized(inContext: Bundle.main)
            static let shippingNotIncluded = "product.shipping.notincluded".localized(inContext: Bundle.main)
        }
    }
}
