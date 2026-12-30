//
//  ProductDetailAdapter.swift
//  MeLiCodeChallenge
//

import Foundation

class ProductDetailAdapter {
    // MARK: - Properties
    let productServices = ServicesProvider.create(repository: ItemServicesProtocol.self)
}

extension ProductDetailAdapter: ProductDetailAdapterProtocol {
    func fetchProductsDetail(byProductId productId: String, handler: @escaping (Result<ProductDetailModel, APIError>) -> Void) {
        let services = productServices
        Task { @MainActor in
            do throws(APIError) {
                handler(.success(try await services.getItemDetail(id: productId).model))
            } catch {
                handler(.failure(error))
            }
        }
    }
}
