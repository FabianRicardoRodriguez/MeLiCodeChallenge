//
//  ItemServicesFactory.swift
//  MeLiCodeChallenge
//

import Foundation

struct ItemServicesFactory {

    static func create() -> ItemServicesProtocol {
        ItemServices(client: URLSessionHTTPClient())
    }
}
