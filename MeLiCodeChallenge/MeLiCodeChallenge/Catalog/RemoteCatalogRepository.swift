//
//  RemoteCatalogRepository.swift
//  MeLiCodeChallenge
//

import Foundation

/// The catalog from the MercadoLibre API.
struct RemoteCatalogRepository: CatalogRepository {

    private let client: any HTTPClient
    private let site: String
    private let currency: String

    init(client: any HTTPClient = URLSessionHTTPClient(),
         site: String = Site.colombia,
         currency: String = Site.colombiaCurrency) {
        self.client = client
        self.site = site
        self.currency = currency
    }

    func categories() async throws(APIError) -> [Category] {
        let list: [CategoryDTO] = try await client.get(.categories(site: site))

        // The list endpoint sends no pictures, so each category needs one more request.
        // The requests run at the same time. Each child task returns its index, so the
        // result keeps the order of the list however the requests finish, and a picture
        // that fails leaves its category in place without a picture.
        let pictures = await withTaskGroup(of: (index: Int, picture: String?).self) { group in
            for (index, category) in list.enumerated() {
                group.addTask {
                    do {
                        let detail: CategoryDTO = try await client.get(.category(id: category.id))
                        return (index, detail.picture)
                    } catch {
                        return (index, nil)
                    }
                }
            }
            var pictures = [String?](repeating: nil, count: list.count)
            for await result in group {
                pictures[result.index] = result.picture
            }
            return pictures
        }

        if Task.isCancelled {
            throw .cancelled
        }
        return zip(list, pictures).map { category, picture in
            category.toDomain(picture: picture)
        }
    }

    func products(inCategory categoryID: Category.ID) async throws(APIError) -> [Product] {
        let response: SearchResponseDTO = try await client.get(.categoryItems(site: site, categoryID: categoryID))
        return response.results.map { $0.toDomain(defaultCurrency: currency) }
    }

    func searchProducts(matching query: String) async throws(APIError) -> [Product] {
        let response: SearchResponseDTO = try await client.get(.search(site: site, query: query))
        return response.results.map { $0.toDomain(defaultCurrency: currency) }
    }

    func productDetail(id: Product.ID) async throws(APIError) -> ProductDetail {
        let detail: ItemDetailDTO = try await client.get(.item(id: id))
        return detail.toDomain()
    }
}
