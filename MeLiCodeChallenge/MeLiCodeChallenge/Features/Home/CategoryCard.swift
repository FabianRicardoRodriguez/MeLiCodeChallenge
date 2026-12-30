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
            Colors.gray

            RemoteImage(url: category.pictureURL)
                .scaledToFit()

            Text(category.name)
                .font(.title).bold()
                .background(Colors.gray)
                .cornerRadius(5)
                .padding(20)
        }
        // The same proportions the card had when its height was computed from the screen width.
        .aspectRatio(0.9594, contentMode: .fit)
        .cornerRadius(20)
        .shadow(radius: 5)
    }
}

struct CategoryCard_Previews: PreviewProvider {
    static var previews: some View {
        CategoryCard(category: Category(id: "1", name: "Computación", pictureURL: nil))
            .padding()
    }
}
