//
//  ProductSearchModelTests.swift
//  MeLiCodeChallengeTests
//

import Foundation
import Testing
@testable import MeLiCodeChallenge

@MainActor
@Suite("ProductSearchModel")
struct ProductSearchModelTests {

    @Test("Before a search there are no results to show")
    func initialState() {
        let model = ProductSearchModel(repository: StubCatalogRepository())

        #expect(model.results == nil)
    }

    @Test("A search shows the products the repository finds, for the trimmed text")
    func loaded() async {
        var repository = StubCatalogRepository()
        repository.onSearch = { (query: String) throws(APIError) in [.fixture(title: query)] }
        let model = ProductSearchModel(repository: repository)

        model.text = "  casco moto \n"
        await model.search()

        #expect(model.results == .loaded([.fixture(title: "casco moto")]))
    }

    @Test("A search without matches shows the empty state")
    func empty() async {
        let model = ProductSearchModel(repository: StubCatalogRepository())

        model.text = "nothing"
        await model.search()

        #expect(model.results == .empty)
    }

    @Test("A failed search shows the error, and searching again recovers")
    func failedThenRetry() async {
        let answers = AnswerQueue<[Product]>([.failure(.http(status: 403)), .success([.fixture()])])
        var repository = StubCatalogRepository()
        repository.onSearch = { (_: String) throws(APIError) in try await answers.next() }
        let model = ProductSearchModel(repository: repository)
        model.text = "casco"

        await model.search()
        #expect(model.results == .failed(.http(status: 403)))

        await model.search()
        #expect(model.results == .loaded([.fixture()]))
    }

    @Test("Blank text does not search", arguments: ["", "   ", "\n"])
    func blank(text: String) async {
        let answers = AnswerQueue<[Product]>([])
        var repository = StubCatalogRepository()
        repository.onSearch = { (_: String) throws(APIError) in try await answers.next() }
        let model = ProductSearchModel(repository: repository)

        model.text = text
        await model.search()

        #expect(model.results == nil)
        #expect(await answers.callCount == 0)
    }

    @Test("Cancel clears the text and the old results")
    func cancel() async {
        var repository = StubCatalogRepository()
        repository.onSearch = { (_: String) throws(APIError) in [.fixture()] }
        let model = ProductSearchModel(repository: repository)
        model.text = "casco"
        await model.search()

        model.cancel()

        #expect(model.results == nil)
        #expect(model.text == "")
    }

    @Test("A slow answer to an old search does not replace the results of a newer search")
    func slowOldSearchLoses() async {
        let gate = Gate()
        var repository = StubCatalogRepository()
        repository.onSearch = { (query: String) throws(APIError) in
            if query == "old" {
                await gate.pass()
            }
            return [.fixture(title: query)]
        }
        let model = ProductSearchModel(repository: repository)

        // The old search starts and its request stays in flight.
        model.text = "old"
        let oldSearch = Task { await model.search() }
        await gate.waitForArrival()

        // A newer search starts and finishes first.
        model.text = "new"
        await model.search()
        #expect(model.results == .loaded([.fixture(title: "new")]))

        // The old request answers late. Its answer is dropped.
        await gate.open()
        await oldSearch.value
        #expect(model.results == .loaded([.fixture(title: "new")]))
    }

    @Test("An answer that arrives after Cancel does not bring the results back")
    func answerAfterCancelIsDropped() async {
        let gate = Gate()
        var repository = StubCatalogRepository()
        repository.onSearch = { (query: String) throws(APIError) in
            await gate.pass()
            return [.fixture(title: query)]
        }
        let model = ProductSearchModel(repository: repository)
        model.text = "casco"
        let search = Task { await model.search() }
        await gate.waitForArrival()

        model.cancel()
        await gate.open()
        await search.value

        #expect(model.results == nil)
    }
}
