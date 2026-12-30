//
//  ErrorStateView.swift
//  MeLiCodeChallenge
//

import SwiftUI

/// What a screen shows when its load failed: what happened, and a way to try again.
struct ErrorStateView: View {

    let error: APIError
    let retry: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("Something went wrong", systemImage: "wifi.exclamationmark")
        } description: {
            Text(error.localizedDescription)
        } actions: {
            Button("Try again", action: retry)
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("retry")
        }
    }
}

#Preview("Server error") {
    ErrorStateView(error: .http(status: 403), retry: {})
}

#Preview("Offline, dark") {
    ErrorStateView(error: .transport(.notConnectedToInternet), retry: {})
        .preferredColorScheme(.dark)
}
