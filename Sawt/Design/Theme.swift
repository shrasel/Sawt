//
//  Theme.swift
//  Sawt
//
//  Created by Shahjahan Rasel on 11/5/25.
//

import SwiftUI

/// App-wide design system following Apple HIG with Islamic aesthetic
enum Theme {
    
    // MARK: - Colors (Palette A: Mint/Sage - Light Islamic Theme)
    enum Colors {
        // Primary Backgrounds
        static let background = Color(red: 0.969, green: 0.980, blue: 0.973) // #F7FAF8 Mint Mist
        static let cardBackground = Color.white // #FFFFFF Pure
        
        // Text
        static let primaryText = Color(red: 0.063, green: 0.137, blue: 0.102) // #10231A Deep Olive
        static let secondaryText = Color(red: 0.247, green: 0.353, blue: 0.298) // #3F5A4C Sage Ink
        
        // Accent & Interactive
        static let accent = Color(red: 0.098, green: 0.635, blue: 0.600) // #19A299 Teal Jadid
        static let accentLight = Color(red: 0.098, green: 0.635, blue: 0.600).opacity(0.15)
        
        // Strokes & Dividers
        static let stroke = Color(red: 0.898, green: 0.925, blue: 0.910) // #E5ECE8
        static let strokeSubtle = Color(red: 0.898, green: 0.925, blue: 0.910).opacity(0.5)
        
        // Status & State
        static let success = Color(red: 0.180, green: 0.490, blue: 0.357) // #2E7D5B Downloaded/Success
        static let playing = Color(red: 0.098, green: 0.635, blue: 0.600) // Same as accent
        
        // Legacy support (keep for compatibility)
        static let mediumGray = Color(red: 0.5, green: 0.5, blue: 0.52)
        static let lightGray = Color(red: 0.9, green: 0.9, blue: 0.92)
        static let secondaryBackground = Color(red: 0.247, green: 0.353, blue: 0.298).opacity(0.05)
        
        // Shadows
        static let shadowColor = Color.black.opacity(0.06)
    }
    
    // MARK: - Typography
    enum Typography {
        // Display & Titles
        static let display = Font.system(size: 34, weight: .bold, design: .rounded)
        static let largeTitle = Font.system(size: 28, weight: .bold, design: .rounded)
        static let title1 = Font.system(size: 22, weight: .semibold, design: .default)
        static let title2 = Font.system(size: 20, weight: .semibold, design: .default)
        static let title3 = Font.system(size: 18, weight: .medium, design: .default)
        
        // Body Text
        static let headline = Font.system(size: 17, weight: .semibold, design: .default)
        static let body = Font.system(size: 17, weight: .regular, design: .default)
        static let callout = Font.system(size: 16, weight: .regular, design: .default)
        static let subheadline = Font.system(size: 15, weight: .regular, design: .default)
        static let footnote = Font.system(size: 13, weight: .regular, design: .default)
        static let caption = Font.system(size: 12, weight: .regular, design: .default)
        static let caption2 = Font.system(size: 11, weight: .regular, design: .default)
        
        // Arabic Text (Naskh-style, readable)
        static let arabicLarge = Font.system(size: 26, weight: .medium, design: .serif)
        static let arabicMedium = Font.system(size: 22, weight: .regular, design: .serif)
        static let arabicBody = Font.system(size: 20, weight: .regular, design: .serif)
        static let arabicCaption = Font.system(size: 16, weight: .regular, design: .serif)
    }
    
    // MARK: - Spacing (8pt grid)
    enum Spacing {
        static let xxxs: CGFloat = 2
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
        static let xxxl: CGFloat = 40
    }
    
    // MARK: - Corner Radius
    enum CornerRadius {
        static let xs: CGFloat = 6
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let xxl: CGFloat = 24
    }
    
    // MARK: - Elevation (Shadows)
    enum Elevation {
        static let none = (color: Color.clear, radius: CGFloat(0), x: CGFloat(0), y: CGFloat(0))
        static let low = (color: Color.black.opacity(0.04), radius: CGFloat(4), x: CGFloat(0), y: CGFloat(2))
        static let medium = (color: Color.black.opacity(0.06), radius: CGFloat(8), x: CGFloat(0), y: CGFloat(4))
        static let high = (color: Color.black.opacity(0.08), radius: CGFloat(12), x: CGFloat(0), y: CGFloat(6))
    }
}
