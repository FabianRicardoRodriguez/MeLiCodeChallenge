//
//  LoaderSpinnerAnimationView.swift
//  MeLiCodeChallenge
//
//  Created by Fabián Ricardo Rodríguez Avellaneda on 27/06/21.
//

import SwiftUI

/// A spinning arc with a "Loading" caption, shown while the product detail loads.
/// With Reduce Motion on, the system progress indicator replaces the arc.
struct LoaderSpinnerAnimationView: View {

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isSpinning = false

    var body: some View {
        VStack {
            if reduceMotion {
                ProgressView()
                    .controlSize(.large)
            } else {
                Circle()
                    .trim(from: 0.0, to: 0.65)
                    .stroke(Color.brandBlue, style: StrokeStyle(lineWidth: 5.0, lineCap: .round))
                    .frame(width: 80, height: 80)
                    .rotationEffect(.degrees(isSpinning ? 360 : 0))
                    .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: isSpinning)
                    .onAppear {
                        isSpinning = true
                    }
            }

            Text("Loading…")
                .padding()
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    LoaderSpinnerAnimationView()
}
