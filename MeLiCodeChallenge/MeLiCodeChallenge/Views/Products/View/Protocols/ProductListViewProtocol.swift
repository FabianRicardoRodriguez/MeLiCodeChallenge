//
//  ProductListObservableObjectProtocol.swift
//  MeLiCodeChallenge
//
//  Created by Fabián Ricardo Rodríguez Avellaneda on 21/06/21.
//

import Foundation

@MainActor
protocol ProductListViewProtocol {
    func refreshProductsCards(data: [Product])
    
    var showErrorObservable: Bool { get set }

    var isLoadingObservable: Bool { get set }
}
