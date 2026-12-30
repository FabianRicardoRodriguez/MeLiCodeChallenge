//
//  ListAnimationView.swift
//  MeLiCodeChallenge
//
//  Created by Fabián Ricardo Rodríguez Avellaneda on 22/06/21.
//

import SwiftUI

/// The placeholder of one list row: a picture and three lines of text.
struct ListAnimationView: View {

    var body: some View {
        HStack(spacing: 12) {
            ShimmerAnimationView()
                .frame(width: 100, height: 100)

            VStack(alignment: .leading) {
                ShimmerAnimationView()
                    .frame(height: 40)
                ShimmerAnimationView()
                    .frame(height: 20)
                    .padding(.trailing, 50)
                ShimmerAnimationView()
                    .frame(width: 100, height: 10)
            }
        }
        .padding(10)
        .frame(height: 180)
        .background(Color.cardBackground, in: .rect(cornerRadius: 15))
        .shadow(radius: 5)
    }
}

#Preview {
    ListAnimationView()
        .padding()
}
