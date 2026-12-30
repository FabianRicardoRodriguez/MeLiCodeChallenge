//
//  LoaderSpinnerAnimationView.swift
//  MeLiCodeChallenge
//
//  Created by Fabián Ricardo Rodríguez Avellaneda on 27/06/21.
//

import SwiftUI

/// A spinning arc with a "Loading" caption, shown while the product detail loads.
struct LoaderSpinnerAnimationView: View {

    @State private var isSpinning = false

    var body: some View {
        VStack {
            Circle()
                .trim(from: 0.0, to: 0.65)
                .stroke(Colors.blue, style: StrokeStyle(lineWidth: 5.0, lineCap: .round))
                .frame(width: 80, height: 80)
                .rotationEffect(.degrees(isSpinning ? 360 : 0))
                // A repeating SwiftUI animation replaces the Timer that changed the angle
                // from a closure outside the main actor.
                .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: isSpinning)
                .onAppear {
                    isSpinning = true
                }

            Text("Loading ...")
                .padding()
        }
    }
}

struct LoaderView_Previews: PreviewProvider {
    static var previews: some View {
        LoaderSpinnerAnimationView()
    }
}
