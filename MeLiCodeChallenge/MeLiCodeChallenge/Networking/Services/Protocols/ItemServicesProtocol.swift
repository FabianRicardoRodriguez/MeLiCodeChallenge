//
//  ItemServicesProtocol.swift
//  MeLiCodeChallenge
//

import Foundation

protocol ItemServicesProtocol: Sendable {

    /// Items of a site that match a free text query, for example "Motorola G6".
    func getItems(fromSite site: String, byQuery query: String) async throws(APIError) -> [Item]

    /// Items of a site that belong to a category.
    func getItems(fromSite site: String, byCategory categoryId: String) async throws(APIError) -> [Item]

    /// One item with its pictures.
    func getItemDetail(id: String) async throws(APIError) -> ItemDetail
}
