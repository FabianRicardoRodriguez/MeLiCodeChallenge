//
//  SearchBarView.swift
//  MeLiCodeChallenge
//
//  Created by Fabián Ricardo Rodríguez Avellaneda on 22/06/21.
//

import SwiftUI
import UIKit

struct SearchBarView: UIViewRepresentable {

    //MARK: - Binding
    @Binding var text: String
    /// Called when the user taps the keyboard's search button.
    let onSubmit: () -> Void
    /// Called when the user taps Cancel.
    let onCancel: () -> Void

    //MARK: - Required by UIViewRepresentable
    func makeUIView(context: Context) -> UISearchBar {
        let searchBar = UISearchBar(frame: .zero)
        searchBar.delegate = context.coordinator

        searchBar.placeholder = "Search"
        searchBar.autocapitalizationType = .none
        searchBar.searchBarStyle = .minimal
        searchBar.searchTextField.backgroundColor = .white

        return searchBar
    }

    func updateUIView(_ uiView: UISearchBar, context: Context) {
        context.coordinator.searchBarView = self
        uiView.text = text
    }

    func makeCoordinator() -> Coordinator {
        return Coordinator(searchBarView: self)
    }

    //MARK: - Coordinator
    //Coordinator class Allows the view to implement the UIKit delegates
    class Coordinator: NSObject, UISearchBarDelegate {

        var searchBarView: SearchBarView

        init(searchBarView: SearchBarView) {
            self.searchBarView = searchBarView
        }

        func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
            searchBarView.text = searchText
        }

        func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
            searchBar.resignFirstResponder()
            searchBarView.text = searchBar.text ?? ""
            searchBarView.onSubmit()
        }

        func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
            searchBar.showsCancelButton = true
        }

        func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
            searchBar.showsCancelButton = false
            searchBar.resignFirstResponder()
            // Before, Cancel only emptied the bar and the old results stayed on screen.
            searchBarView.onCancel()
        }
    }
}
