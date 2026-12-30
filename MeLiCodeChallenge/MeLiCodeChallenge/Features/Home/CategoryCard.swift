//
//  CategoryCard.swift
//  MeLiCodeChallenge
//

import SwiftUI

/// A category on the home screen: its picture with its name on top.
struct CategoryCard: View {

    let category: Category

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.cardBackground

            RemoteImage(url: category.pictureURL)
                .scaledToFit()

            Text(category.name)
                .font(.title).bold()
                .padding(.horizontal, 4)
                .background(Color.cardBackground, in: .rect(cornerRadius: 5))
                .padding(20)
        }
        // The card keeps its proportions on every screen width.
        .aspectRatio(0.9594, contentMode: .fit)
        .clipShape(.rect(cornerRadius: 20))
        .shadow(radius: 5)
    }
}

#Preview("Light") {
    CategoryCard(category: .preview)
        .padding()
}

#Preview("Dark, large text") {
    CategoryCard(category: .preview)
        .padding()
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility2)
}
