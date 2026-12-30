//
//  LoadState.swift
//  MeLiCodeChallenge
//

import Foundation

/// What a screen that loads something is showing.
///
/// A screen has exactly one of these states at a time. With separate `isLoading`,
/// `showError` and data properties, a failed load could leave the loading placeholder
/// on screen; with one enum that combination cannot be expressed.
enum LoadState<Value: Sendable>: Sendable {
    case loading
    case loaded(Value)
    /// The load succeeded and there is nothing to show.
    case empty
    case failed(APIError)
}

extension LoadState: Equatable where Value: Equatable {}

extension LoadState {
    /// The loaded value, or `nil` in any other state.
    var value: Value? {
        if case .loaded(let value) = self { value } else { nil }
    }
}
