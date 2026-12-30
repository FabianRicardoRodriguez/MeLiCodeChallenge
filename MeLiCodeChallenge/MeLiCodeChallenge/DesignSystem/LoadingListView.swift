//
//  LoadingListView.swift
//  MeLiCodeChallenge
//

import SwiftUI

/// Shimmering placeholder rows, shown while a list loads.
/// VoiceOver reads the whole placeholder as "Loading…".
struct LoadingListView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                ForEach(0..<3, id: \.self) { _ in
                    ListAnimationView()
                }
            }
            .padding()
        }
        .scrollDisabled(true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading…")
        .accessibilityIdentifier("loading")
    }
}

#Preview {
    LoadingListView()
}
