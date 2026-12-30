//
//  URL+Secure.swift
//  MeLiCodeChallenge
//

import Foundation

extension URL {

    /// Creates a URL from an API string and upgrades `http` to `https`.
    ///
    /// The API returns some picture links with the `http` scheme. The same pictures are
    /// served over `https`, so the app upgrades the scheme and needs no
    /// App Transport Security exception.
    init?(secure string: String) {
        guard var components = URLComponents(string: string), components.host != nil else {
            return nil
        }
        if components.scheme == "http" {
            components.scheme = "https"
        }
        guard let url = components.url else {
            return nil
        }
        self = url
    }
}
