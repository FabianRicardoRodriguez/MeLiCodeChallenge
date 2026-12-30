//
//  Endpoint.swift
//  MeLiCodeChallenge
//

import Foundation

/// The MercadoLibre API calls the app makes.
enum Endpoint: Hashable, Sendable {
    /// The top-level categories of a site, for example `MCO`.
    case categories(site: String)
    /// One category, including its picture.
    case category(id: String)
    /// Items of a site that match a free text query.
    case search(site: String, query: String)
    /// Items of a site that belong to a category.
    case categoryItems(site: String, categoryID: String)
    /// One item with its pictures.
    case item(id: String)


    private var path: String {
        switch self {
        case .categories(let site):
            return "/sites/\(site)/categories"
        case .category(let id):
            return "/categories/\(id)"
        case .search(let site, _), .categoryItems(let site, _):
            return "/sites/\(site)/search"
        case .item(let id):
            return "/items/\(id)"
        }
    }

    private var queryItems: [URLQueryItem] {
        switch self {
        case .search(_, let query):
            return [URLQueryItem(name: "q", value: query)]
        case .categoryItems(_, let categoryID):
            return [URLQueryItem(name: "category", value: categoryID)]
        case .categories, .category, .item:
            return []
        }
    }

    /// Builds the full URL. `URLComponents` percent-encodes the path and the query,
    /// so a search for "portátil lenovo & más" is a valid URL.
    func url(relativeTo baseURL: URL) throws(APIError) -> URL {
        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            throw .invalidURL
        }
        components.path += path
        if !queryItems.isEmpty {
            components.queryItems = queryItems
            // URLComponents leaves "+" as it is, and servers read it as a space.
            components.percentEncodedQuery = components.percentEncodedQuery?
                .replacingOccurrences(of: "+", with: "%2B")
        }
        guard let url = components.url else {
            throw .invalidURL
        }
        return url
    }
}
