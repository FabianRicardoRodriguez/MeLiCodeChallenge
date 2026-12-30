//
//  LoadingListView.swift
//  MeLiCodeChallenge
//

import SwiftUI

/// Shimmering placeholder rows, shown while a list loads.
struct LoadingListView: View {
    var body: some View {
        ScrollView {
            VStack {
                ForEach(0...2, id: \.self) { _ in
                    ListAnimationView()
                        .frame(height: 180)
                        .padding()
                }
            }
        }
        .padding(.bottom, 1)
    }
}
