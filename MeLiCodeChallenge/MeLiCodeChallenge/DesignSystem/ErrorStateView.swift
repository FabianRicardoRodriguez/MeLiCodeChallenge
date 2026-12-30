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
            Label(Constants.Categories.Localizable.alertErrorDescription, systemImage: "wifi.exclamationmark")
        } description: {
            Text(error.localizedDescription)
        } actions: {
            Button("Try again", action: retry)
                .buttonStyle(.borderedProminent)
        }
    }
}

struct ErrorStateView_Previews: PreviewProvider {
    static var previews: some View {
        ErrorStateView(error: .http(status: 403), retry: {})
    }
}
