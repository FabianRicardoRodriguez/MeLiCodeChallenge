//
//  Category.swift
//  MeLiCodeChallenge
//

import Foundation

/// A top-level category of the marketplace, as the screens use it.
struct Category: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let pictureURL: URL?
}
