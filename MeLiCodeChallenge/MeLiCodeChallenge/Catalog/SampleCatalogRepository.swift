//
//  SampleCatalogRepository.swift
//  MeLiCodeChallenge
//

import Foundation

/// The catalog from JSON files bundled with the app.
///
/// The public MercadoLibre API stopped answering most catalog requests without an
/// access token (HTTP 403). So that the app still shows every screen, this repository
/// serves sample data through the same protocol. The files have the shape of the real
/// API answers and are decoded with the same DTOs and mapping as live answers.
struct SampleCatalogRepository: CatalogRepository {

    private let bundle: Bundle
    private let delay: Duration
    private let currency = Site.colombiaCurrency

    /// - Parameters:
    ///   - bundle: where the sample files are.
    ///   - delay: a pause before each answer, so loading states are visible. Tests pass `.zero`.
    init(bundle: Bundle = .main, delay: Duration = .milliseconds(400)) {
        self.bundle = bundle
        self.delay = delay
    }

    func categories() async throws(APIError) -> [Category] {
        try await pause()
        let categories: [CategoryDTO] = try load("sample-categories")
        return categories.map { $0.toDomain() }
    }

    func products(inCategory categoryID: Category.ID) async throws(APIError) -> [Product] {
        try await pause()
        return try allItems()
            .filter { $0.categoryId == categoryID }
            .map { $0.toDomain(defaultCurrency: currency) }
    }

    func searchProducts(matching query: String) async throws(APIError) -> [Product] {
        try await pause()
        let words = query.split(whereSeparator: \.isWhitespace)
        return try allItems()
            .filter { item in
                // Every word must be in the title, ignoring case and accents.
                words.allSatisfy { item.title.localizedStandardContains($0) }
            }
            .map { $0.toDomain(defaultCurrency: currency) }
    }

    func productDetail(id: Product.ID) async throws(APIError) -> ProductDetail {
        try await pause()
        let details: [ItemDetailDTO] = try load("sample-items")
        guard let detail = details.first(where: { $0.id == id }) else {
            throw .http(status: 404)
        }
        return detail.toDomain()
    }

    // MARK: - Private

    private func allItems() throws(APIError) -> [ItemDTO] {
        let response: SearchResponseDTO = try load("sample-search")
        return response.results
    }

    private func load<Value: Decodable>(_ name: String) throws(APIError) -> Value {
        guard let url = bundle.url(forResource: name, withExtension: "json") else {
            throw .invalidURL
        }
        do {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            return try decoder.decode(Value.self, from: Data(contentsOf: url))
        } catch {
            throw .decoding(description: String(describing: error))
        }
    }

    private func pause() async throws(APIError) {
        guard delay > .zero else { return }
        do {
            try await Task.sleep(for: delay)
        } catch {
            throw .cancelled
        }
    }
}
