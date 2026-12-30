//
//  CategoriesObservableObjectProtocol.swift
//  MeLiCodeChallenge
//
//  Created by Fabián Ricardo Rodríguez Avellaneda on 19/06/21.
//

import Foundation

// Functions that notifies changes to `Published` parameters within Observable Objects
@MainActor
protocol HomeViewProtocol {
    
    func refreshCategoriesCards(data: [Category])
    
    func refreshProductsCards(data: [Product])
    
    var showErrorObservable: Bool { get set }

    var isLoadingObservable: Bool { get set }

}
