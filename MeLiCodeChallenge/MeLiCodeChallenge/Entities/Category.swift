//
//  Category.swift
//  MeLiCodeChallenge
//

import Foundation

struct Category: Decodable, Equatable, Sendable {
    let id: String
    let name: String
    let picture: String?
}
