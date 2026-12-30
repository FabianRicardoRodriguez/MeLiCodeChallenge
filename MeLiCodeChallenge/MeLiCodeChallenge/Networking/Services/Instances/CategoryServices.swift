//
//  CategoryServices.swift
//  MeLiCodeChallenge
//

import Foundation

struct CategoryServices: CategoryServicesProtocol {

    let client: HTTPClient

    func getCategories(fromSite site: String) async throws(APIError) -> [Category] {
        try await client.get(.categories(site: site))
    }

    func getCategory(withId id: String) async throws(APIError) -> Category {
        try await client.get(.category(id: id))
    }
}
