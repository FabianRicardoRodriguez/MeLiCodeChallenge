//
//  CategoryListAdapter.swift
//  MeLiCodeChallenge
//

import Foundation

class CategoryAdapter {

    // MARK: - Properties
    let categoryServices = ServicesProvider.create(repository: CategoryServicesProtocol.self)
}

// The presenters still use completion handlers, so the adapter bridges to the
// async services with a Task. The catalog repository replaces this bridge.
extension CategoryAdapter: CategoryAdapterProtocol {

    func fetchCategories(handler: @escaping (Result<[CategoryModel], APIError>) -> Void) {
        let services = categoryServices
        Task {
            do throws(APIError) {
                let categories = try await services.getCategories(fromSite: Constants.Categories.Localizable.site)
                handler(.success(categories.map({ $0.model })))
            } catch {
                handler(.failure(error))
            }
        }
    }

    func fetchCategory(withId id: String,
                       handler: @escaping (Result<CategoryModel, APIError>) -> Void) {
        let services = categoryServices
        Task {
            do throws(APIError) {
                handler(.success(try await services.getCategory(withId: id).model))
            } catch {
                handler(.failure(error))
            }
        }
    }
}
