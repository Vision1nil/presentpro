//
//  PresentProTheme.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import SwiftUI

enum PresentProTheme {
    enum Colors {
        static let backgroundTop = Color(red: 0.06, green: 0.06, blue: 0.08)
        static let backgroundBottom = Color(red: 0.02, green: 0.02, blue: 0.03)
        static let accent = Color(red: 0.43, green: 0.36, blue: 0.98)
        static let accent2 = Color(red: 0.12, green: 0.75, blue: 0.93)
        static let textPrimary = Color.white
        static let textSecondary = Color.white.opacity(0.72)
        static let fieldFill = Color.white.opacity(0.08)
        static let fieldStroke = Color.white.opacity(0.16)
        static let danger = Color(red: 0.98, green: 0.35, blue: 0.38)
        static let success = Color(red: 0.26, green: 0.83, blue: 0.55)
    }

    enum Metrics {
        static let cornerRadius: CGFloat = 18
        static let fieldHeight: CGFloat = 52
        static let horizontalPadding: CGFloat = 20
    }
}

