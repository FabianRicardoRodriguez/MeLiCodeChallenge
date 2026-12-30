//
//  PresentationTests.swift
//  MeLiCodeChallengeTests
//

import Foundation
import Testing
@testable import MeLiCodeChallenge

@Suite("Texts and localization")
struct PresentationTests {

    private let product = Product(
        id: "MCO1",
        title: "Portátil 14 pulgadas",
        price: Money(amount: 1_899_900, currencyCode: "COP"),
        thumbnailURL: nil,
        installments: .init(quantity: 12, amount: Money(amount: 158_325, currencyCode: "COP")),
        hasFreeShipping: true
    )

    @Test("VoiceOver reads a product row as title, price, installments and shipping")
    func accessibilityLabelWithInstallments() {
        let parts = product.accessibilityLabel.components(separatedBy: ", ")

        #expect(parts.count == 4)
        #expect(parts[0] == "Portátil 14 pulgadas")
        #expect(parts[1] == product.priceText)
        #expect(parts[2].contains("12"))
        #expect(parts[2].contains(product.installments!.amount.formatted()))
        // Installments are read in words, not as the "12x" shown on screen.
        #expect(parts[2] != product.installmentsText)
        #expect(parts[3] == product.shippingText)
    }

    @Test("A product without installments has no installments text")
    func noInstallments() {
        let product = Product.fixture()

        #expect(product.installmentsText == nil)
        #expect(product.accessibilityLabel.components(separatedBy: ", ").count == 3)
    }

    /// Every text the code looks up, with its Spanish translation in the String Catalog.
    /// The test fails when a key is renamed in code or in the catalog only.
    @Test("The String Catalog has a Spanish text for every key", arguments: [
        ("Categories", "Categorías"),
        ("Product detail", "Detalle del producto"),
        ("Search products", "Buscar productos"),
        ("Try again", "Reintentar"),
        ("Something went wrong", "Algo salió mal"),
        ("No categories", "No hay categorías"),
        ("No products found", "No se encontraron productos"),
        ("Loading…", "Cargando…"),
        ("Free shipping", "Envío gratis"),
        ("Delivery not included", "Envío no incluido"),
        ("Sample data. The public API now needs an access token.",
         "Datos de ejemplo. La API pública ahora exige un token de acceso."),
        ("The request address is not valid.", "La dirección de la solicitud no es válida."),
        ("The server could not be reached. Check your connection and try again.",
         "No se pudo conectar con el servidor. Revisa tu conexión e inténtalo de nuevo."),
        ("The server answered with an error (%lld).", "El servidor respondió con un error (%lld)."),
        ("The server answer could not be read.", "No se pudo leer la respuesta del servidor."),
        ("The request was cancelled.", "La solicitud fue cancelada."),
        ("%lldx %@", "%1$lldx %2$@"),
        ("%lld installments of %@", "%1$lld cuotas de %2$@"),
        ("Picture %lld of %lld", "Foto %1$lld de %2$lld"),
    ])
    func spanish(key: String, expected: String) throws {
        let url = try #require(Bundle.main.url(forResource: "es", withExtension: "lproj"))
        let spanish = try #require(Bundle(url: url))

        #expect(spanish.localizedString(forKey: key, value: "MISSING", table: nil) == expected)
    }

    @Test("Error messages are built from the catalog's format")
    func errorMessage() {
        #expect(APIError.http(status: 403).localizedDescription.contains("403"))
        #expect(APIError.transport(.timedOut).localizedDescription.isEmpty == false)
    }
}
