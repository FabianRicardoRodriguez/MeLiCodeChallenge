//
//  ViewModelTests.swift
//  MeLiCodeChallengeTests
//

import Foundation
import Testing
@testable import MeLiCodeChallenge

@MainActor
@Suite("HomeViewModel")
struct HomeViewModelTests {

    @Test("The screen starts in the loading state")
    func initialState() {
        let viewModel = HomeViewModel(repository: StubCatalogRepository())

        #expect(viewModel.categories == .loading)
        #expect(viewModel.search.results == nil)
    }

    @Test("Loaded categories are shown in the repository's order")
    func loaded() async {
        let categories: [Category] = [.fixture(id: "A", name: "Autos"), .fixture(id: "B", name: "Belleza")]
        var repository = StubCatalogRepository()
        repository.onCategories = { () throws(APIError) in categories }
        let viewModel = HomeViewModel(repository: repository)

        await viewModel.loadCategoriesIfNeeded()

        #expect(viewModel.categories == .loaded(categories))
    }

    @Test("No categories is the empty state, not an endless placeholder")
    func empty() async {
        let viewModel = HomeViewModel(repository: StubCatalogRepository())

        await viewModel.loadCategories()

        #expect(viewModel.categories == .empty)
    }

    @Test("A failed load leaves the loading state and shows the error; retry recovers")
    func failedThenRetry() async {
        let answers = AnswerQueue<[Category]>([.failure(.transport(.notConnectedToInternet)), .success([.fixture()])])
        var repository = StubCatalogRepository()
        repository.onCategories = { () throws(APIError) in try await answers.next() }
        let viewModel = HomeViewModel(repository: repository)

        await viewModel.loadCategoriesIfNeeded()
        #expect(viewModel.categories == .failed(.transport(.notConnectedToInternet)))

        await viewModel.loadCategories()
        #expect(viewModel.categories == .loaded([.fixture()]))
    }

    @Test("Coming back to the screen does not load loaded categories again")
    func loadsOnce() async {
        let answers = AnswerQueue<[Category]>([.success([.fixture()])])
        var repository = StubCatalogRepository()
        repository.onCategories = { () throws(APIError) in try await answers.next() }
        let viewModel = HomeViewModel(repository: repository)

        await viewModel.loadCategoriesIfNeeded()
        await viewModel.loadCategoriesIfNeeded()

        #expect(await answers.callCount == 1)
        #expect(viewModel.categories == .loaded([.fixture()]))
    }

    @Test("A cancelled load is not shown as an error")
    func cancelled() async {
        var repository = StubCatalogRepository()
        repository.onCategories = { () throws(APIError) in throw APIError.cancelled }
        let viewModel = HomeViewModel(repository: repository)

        await viewModel.loadCategories()

        #expect(viewModel.categories == .loading)
    }
}

@MainActor
@Suite("ProductListViewModel")
struct ProductListViewModelTests {

    @Test("The list shows the products of its category")
    func loaded() async {
        var repository = StubCatalogRepository()
        repository.onProducts = { (categoryID: String) throws(APIError) in [.fixture(title: categoryID)] }
        let viewModel = ProductListViewModel(category: .fixture(id: "MCO1648"), repository: repository)
        #expect(viewModel.content == .loading)

        await viewModel.loadProductsIfNeeded()

        #expect(viewModel.content == .loaded([.fixture(title: "MCO1648")]))
    }

    @Test("A search replaces the category's products, and Cancel brings them back")
    func searchAndCancel() async {
        var repository = StubCatalogRepository()
        repository.onProducts = { (_: String) throws(APIError) in [.fixture(id: "C", title: "From category")] }
        repository.onSearch = { (_: String) throws(APIError) in [.fixture(id: "S", title: "From search")] }
        let viewModel = ProductListViewModel(category: .fixture(), repository: repository)
        await viewModel.loadProductsIfNeeded()

        viewModel.search.text = "casco"
        await viewModel.search.search()
        #expect(viewModel.content == .loaded([.fixture(id: "S", title: "From search")]))

        viewModel.search.cancel()
        #expect(viewModel.content == .loaded([.fixture(id: "C", title: "From category")]))
    }

    @Test("A failed load shows the error, and retry loads the category again")
    func failedThenRetry() async {
        let answers = AnswerQueue<[Product]>([.failure(.http(status: 500)), .success([.fixture()])])
        var repository = StubCatalogRepository()
        repository.onProducts = { (_: String) throws(APIError) in try await answers.next() }
        let viewModel = ProductListViewModel(category: .fixture(), repository: repository)

        await viewModel.loadProductsIfNeeded()
        #expect(viewModel.content == .failed(.http(status: 500)))

        await viewModel.retry()
        #expect(viewModel.content == .loaded([.fixture()]))
    }

    @Test("A category without products is the empty state")
    func empty() async {
        let viewModel = ProductListViewModel(category: .fixture(), repository: StubCatalogRepository())

        await viewModel.loadProducts()

        #expect(viewModel.content == .empty)
    }
}

@MainActor
@Suite("ProductDetailViewModel")
struct ProductDetailViewModelTests {

    @Test("The detail of the requested product is shown")
    func loaded() async {
        var repository = StubCatalogRepository()
        repository.onDetail = { (id: String) throws(APIError) in .fixture(id: id) }
        let viewModel = ProductDetailViewModel(productID: "MCO42", repository: repository)
        #expect(viewModel.state == .loading)

        await viewModel.loadIfNeeded()

        #expect(viewModel.state == .loaded(.fixture(id: "MCO42")))
    }

    @Test("A failed load leaves the spinner and shows the error; retry recovers")
    func failedThenRetry() async {
        let answers = AnswerQueue<ProductDetail>([.failure(.decoding(description: "warranty")), .success(.fixture())])
        var repository = StubCatalogRepository()
        repository.onDetail = { (_: String) throws(APIError) in try await answers.next() }
        let viewModel = ProductDetailViewModel(productID: "MCO1", repository: repository)

        await viewModel.loadIfNeeded()
        #expect(viewModel.state == .failed(.decoding(description: "warranty")))

        await viewModel.load()
        #expect(viewModel.state == .loaded(.fixture()))
    }
}
