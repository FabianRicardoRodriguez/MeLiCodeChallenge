//
//  CategoriesServiceFactory.swift
//  MeLiCodeChallenge
//

import Foundation

struct CategoriesServiceFactory {

    static func create() -> CategoryServicesProtocol {
        CategoryServices(client: URLSessionHTTPClient())
    }
}
