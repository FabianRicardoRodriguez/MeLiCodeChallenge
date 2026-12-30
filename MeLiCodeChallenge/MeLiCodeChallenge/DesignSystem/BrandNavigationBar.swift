//
//  BrandNavigationBar.swift
//  MeLiCodeChallenge
//

import SwiftUI

extension View {
    /// The yellow navigation bar of the app, with dark text on it.
    ///
    /// The title is inline on every screen: iOS 26 draws a large title under a visible
    /// bar background, so a large title would be hidden by the yellow.
    func brandNavigationBar() -> some View {
        self
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Colors.yellow, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
    }
}
