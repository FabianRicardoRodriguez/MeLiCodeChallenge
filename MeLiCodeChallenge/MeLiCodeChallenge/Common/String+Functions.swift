//
//  String+Functions.swift
//  MeLiCodeChallenge
//
//  Created by Fabián Ricardo Rodríguez Avellaneda on 22/06/21.
//

import Foundation

extension String {

    func localized(inContext bundle: Bundle, withComment comment: String = "") -> String {
        return NSLocalizedString(self, tableName: "Localizable", bundle: bundle, comment: comment)
    }
    
}
