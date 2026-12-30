//
//  ShimmerAnimationView.swift
//  MeLiCodeChallenge
//
//  Created by Fabián Ricardo Rodríguez Avellaneda on 22/06/21.
//

import SwiftUI

/// A rounded placeholder with a highlight that sweeps across it.
///
/// The colors come from `Color.primary`, so the placeholder works in light and dark mode.
/// With Reduce Motion on, the highlight does not move.
struct ShimmerAnimationView: View {

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// -1 puts the highlight left of the view, 1 right of it.
    @State private var phase: CGFloat = -1

    var body: some View {
        RoundedRectangle(cornerRadius: 10)
            .fill(Color.primary.opacity(0.08))
            .overlay {
                GeometryReader { proxy in
                    LinearGradient(colors: [.clear, Color.primary.opacity(0.10), .clear],
                                   startPoint: .leading,
                                   endPoint: .trailing)
                        .offset(x: phase * proxy.size.width)
                }
            }
            .clipShape(.rect(cornerRadius: 10))
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
    }
}

#Preview {
    ShimmerAnimationView()
        .frame(width: 250, height: 40)
}
