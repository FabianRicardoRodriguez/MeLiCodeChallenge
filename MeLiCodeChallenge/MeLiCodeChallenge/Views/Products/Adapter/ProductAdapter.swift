//
//  ProductAdapter.swift
//  MeLiCodeChallenge
//

import Foundation

class ProductAdapter {
    // MARK: - Properties
    let productServices = ServicesProvider.create(repository: ItemServicesProtocol.self)
}

// The presenters still use completion handlers, so the adapter bridges to the
// async services with a Task. The catalog repository replaces this bridge.
extension ProductAdapter: ProductAdapterProtocol {
    func fetchProducts(byQuery query: String, handler: @escaping (Result<[ProductModel], APIError>) -> Void) {
        let services = productServices
        Task {
            do throws(APIError) {
                let items = try await services.getItems(fromSite: Constants.Categories.Localizable.site, byQuery: query)
                handler(.success(items.map({ $0.model })))
            } catch {
                handler(.failure(error))
            }
        }
    }

    func fetchProductDetail(withId id: String, handler: @escaping (Result<ProductDetailModel, APIError>) -> Void) {
        let services = productServices
        Task {
            do throws(APIError) {
                handler(.success(try await services.getItemDetail(id: id).model))
            } catch {
                handler(.failure(error))
            }
        }
    }

    func fetchProducts(byCategory categoryId: String,
                       handler: @escaping (Result<[ProductModel], APIError>) -> Void) {
        let services = productServices
        Task {
            do throws(APIError) {
                let items = try await services.getItems(fromSite: Constants.Categories.Localizable.site, byCategory: categoryId)
                handler(.success(items.map({ $0.model })))
            } catch {
                handler(.failure(error))
            }
        }
    }
}
