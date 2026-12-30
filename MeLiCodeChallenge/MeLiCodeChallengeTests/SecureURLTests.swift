//
//  SecureURLTests.swift
//  MeLiCodeChallengeTests
//

import Foundation
import Testing
@testable import MeLiCodeChallenge

@Suite("Picture links")
struct SecureURLTests {

    @Test("An http picture link is upgraded to https")
    func upgradesHTTP() {
        let url = URL(secure: "http://http2.mlstatic.com/D_123-I.jpg")
        #expect(url?.absoluteString == "https://http2.mlstatic.com/D_123-I.jpg")
    }

    @Test("An https picture link is kept as it is")
    func keepsHTTPS() {
        let url = URL(secure: "https://http2.mlstatic.com/D_123-O.jpg")
        #expect(url?.absoluteString == "https://http2.mlstatic.com/D_123-O.jpg")
    }

    @Test("Text that is not a link gives no URL", arguments: ["", "DefaultImage", "not a url"])
    func rejectsNonLinks(text: String) {
        #expect(URL(secure: text) == nil)
    }
}
