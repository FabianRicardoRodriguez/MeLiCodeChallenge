//
//  Coordinator.swift
//  MeLiCodeChallenge
//
//  Created by Fabián Ricardo Rodríguez Avellaneda on 19/06/21.
//

import UIKit

@MainActor
protocol Coordinator {
    var navigationController: UINavigationController { get set }
}
