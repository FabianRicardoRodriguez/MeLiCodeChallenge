//
//  RemoteImage.swift
//  MeLiCodeChallenge
//

import SwiftUI

/// A remote picture that shows the bundled placeholder image while it loads or when it fails.
///
/// Wraps `AsyncImage`, so the app needs no third-party image library. `URLSession`'s
/// shared cache keeps the downloaded pictures.
struct RemoteImage: View {

    let url: URL?

    var body: some View {
        AsyncImage(url: url) { phase in
            if let image = phase.image {
                image.resizable()
            } else {
                Image(.placeholder).resizable()
            }
        }
    }
}

#Preview {
    RemoteImage(url: nil)
        .scaledToFit()
        .frame(width: 100, height: 100)
}
