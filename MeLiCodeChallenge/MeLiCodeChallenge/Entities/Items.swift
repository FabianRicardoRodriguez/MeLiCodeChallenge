//
//  Items.swift
//  MeLiCodeChallenge
//

import Foundation

/// The answer of the search endpoint.
struct Items: Decodable, Equatable, Sendable {
    let results: [Item]
}
