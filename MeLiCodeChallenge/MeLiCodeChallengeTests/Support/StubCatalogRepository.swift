//
//  StubCatalogRepository.swift
//  MeLiCodeChallengeTests
//

import Foundation
@testable import MeLiCodeChallenge

/// A `CatalogRepository` whose answers each test scripts with closures.
struct StubCatalogRepository: CatalogRepository {

    var onCategories: @Sendable () async throws(APIError) -> [Category] = { () throws(APIError) in [] }
    var onProducts: @Sendable (String) async throws(APIError) -> [Product] = { (_: String) throws(APIError) in [] }
    var onSearch: @Sendable (String) async throws(APIError) -> [Product] = { (_: String) throws(APIError) in [] }
    var onDetail: @Sendable (String) async throws(APIError) -> ProductDetail = { (_: String) throws(APIError) in
        throw APIError.http(status: 404)
    }

    func categories() async throws(APIError) -> [Category] {
        try await onCategories()
    }

    func products(inCategory categoryID: Category.ID) async throws(APIError) -> [Product] {
        try await onProducts(categoryID)
    }

    func searchProducts(matching query: String) async throws(APIError) -> [Product] {
        try await onSearch(query)
    }

    func productDetail(id: Product.ID) async throws(APIError) -> ProductDetail {
        try await onDetail(id)
    }
}

/// Answers that are given out one per call, for "fails first, then works" tests.
actor AnswerQueue<Value: Sendable> {

    private var answers: [Result<Value, APIError>]
    private(set) var callCount = 0

    init(_ answers: [Result<Value, APIError>]) {
        self.answers = answers
    }

    func next() throws(APIError) -> Value {
        callCount += 1
        guard !answers.isEmpty else {
            throw .http(status: 500)
        }
        return try answers.removeFirst().get()
    }
}

/// Holds callers until a test opens it, to keep a request "in flight".
actor Gate {

    private var isOpen = false
    private var waiting: [CheckedContinuation<Void, Never>] = []
    private var arrivalObservers: [CheckedContinuation<Void, Never>] = []

    /// Returns when the gate is open.
    func pass() async {
        arrivalObservers.forEach { $0.resume() }
        arrivalObservers = []
        guard !isOpen else { return }
        await withCheckedContinuation { waiting.append($0) }
    }

    /// Returns when a caller is waiting at the gate.
    func waitForArrival() async {
        guard waiting.isEmpty else { return }
        await withCheckedContinuation { arrivalObservers.append($0) }
    }

    func open() {
        isOpen = true
        waiting.forEach { $0.resume() }
        waiting = []
    }
}

// MARK: - Fixtures

extension Product {
    static func fixture(id: String = "MCO1", title: String = "Casco") -> Product {
        Product(id: id,
                title: title,
                price: Money(amount: 189_900, currencyCode: "COP"),
                thumbnailURL: nil,
                installments: nil,
                hasFreeShipping: false)
    }
}

extension ProductDetail {
    static func fixture(id: String = "MCO1") -> ProductDetail {
        ProductDetail(id: id,
                      title: "Casco",
                      price: Money(amount: 189_900, currencyCode: "COP"),
                      pictures: [],
                      warranty: nil,
                      hasFreeShipping: true)
    }
}

extension MeLiCodeChallenge.Category {
    static func fixture(id: String = "MCO1747", name: String = "Accesorios para Vehículos") -> Category {
        Category(id: id, name: name, pictureURL: nil)
    }
}
