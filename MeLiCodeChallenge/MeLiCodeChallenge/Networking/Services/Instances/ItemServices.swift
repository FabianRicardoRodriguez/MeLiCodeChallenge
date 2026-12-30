//
//  ItemServices.swift
//  MeLiCodeChallenge
//

import Foundation

struct ItemServices: ItemServicesProtocol {

    let client: HTTPClient

    func getItems(fromSite site: String, byQuery query: String) async throws(APIError) -> [Item] {
        let items: Items = try await client.get(.search(site: site, query: query))
        return items.results
    }

    func getItems(fromSite site: String, byCategory categoryId: String) async throws(APIError) -> [Item] {
        let items: Items = try await client.get(.categoryItems(site: site, categoryID: categoryId))
        return items.results
    }

    func getItemDetail(id: String) async throws(APIError) -> ItemDetail {
        try await client.get(.item(id: id))
    }
}
