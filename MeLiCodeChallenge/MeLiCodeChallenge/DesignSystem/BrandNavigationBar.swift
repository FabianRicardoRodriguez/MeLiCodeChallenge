//
//  BrandNavigationBar.swift
//  MeLiCodeChallenge
//

import SwiftUI

extension View {
    /// The yellow navigation bar of the app.
    ///
    /// The bar is yellow in light and dark mode, so its content always uses the light
    /// color scheme: dark text on yellow.
    ///
    /// The title is inline on every screen: iOS 26 draws a large title under a visible
    /// bar background, so a large title would be hidden by the yellow.
    func brandNavigationBar() -> some View {
        self
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.brandYellow, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
    }
}
