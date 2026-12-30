//
//  CategoryServicesProtocol.swift
//  MeLiCodeChallenge
//

import Foundation

protocol CategoryServicesProtocol: Sendable {

    /// The top-level categories of a site, for example `MCO` for Colombia.
    func getCategories(fromSite site: String) async throws(APIError) -> [Category]

    /// One category with its picture.
    func getCategory(withId id: String) async throws(APIError) -> Category
}
