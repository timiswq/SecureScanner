//
//  Color+Extensions.swift
//  SecureScanner
//
//  App-local version of the primary color previously provided by MKCommonUI.
//  Original implementation by Qing Wang.
//

import SwiftUI

extension Color {
    /// SecureScanner's primary color, adjusted for light and dark appearances.
    static var markonceRed: Color {
        Color(UIColor { trait in
            if trait.userInterfaceStyle == .dark {
                return UIColor(displayP3Red: 0.834, green: 0.328, blue: 0.341, alpha: 1.0)
            } else {
                return UIColor(red: 0.831, green: 0.012, blue: 0.125, alpha: 1.0)
            }
        })
    }
}
