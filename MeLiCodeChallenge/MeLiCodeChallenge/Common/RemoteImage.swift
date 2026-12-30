//
//  RemoteImage.swift
//  MeLiCodeChallenge
//

import SwiftUI

/// A remote picture that shows the bundled default image while it loads or when it fails.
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
                Image("DefaultImage").resizable()
            }
        }
    }
}

struct RemoteImage_Previews: PreviewProvider {
    static var previews: some View {
        RemoteImage(url: nil)
            .frame(width: 100, height: 100)
    }
}
