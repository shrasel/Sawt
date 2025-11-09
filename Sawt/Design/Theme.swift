//
//  Theme.swift
//  Sawt
//
//  Created by Shahjahan Rasel on 11/5/25.
//

import SwiftUI

/// App-wide design system following Apple HIG with Islamic aesthetic
enum Theme {
    
    // MARK: - Colors (Modern Devotional - Light + Dark Ready)
    enum Colors {
        // Primary Backgrounds (exact from design tokens)
        static let background = Color(hex: "F7FAF9") // #F7FAF9 Light bg
        static let surface = Color(hex: "FFFFFF") // #FFFFFF Light surface
        static let cardBackground = surface
        
        static let backgroundDark = Color(hex: "0B1211") // #0B1211 Dark bg
        static let surfaceDark = Color(hex: "0F1514") // #0F1514 Dark surface
        static let cardBackgroundDark = surfaceDark
        
        // Text (exact from design tokens)
        static let primaryText = Color(hex: "0B1211") // #0B1211 Light text
        static let secondaryText = Color(hex: "5B6B68") // #5B6B68 Muted
        static let tertiaryText = Color(hex: "A6B3B0") // #A6B3B0
        
        static let primaryTextDark = Color(hex: "F1F5F4") // #F1F5F4 Dark text
        static let secondaryTextDark = Color(hex: "A6B3B0") // #A6B3B0 Dark muted
        
        // Primary & Accent (exact from design tokens)
        static let primary = Color(hex: "0F766E") // #0F766E Teal (light)
        static let accent = Color(hex: "22C55E") // #22C55E Green (light)
        static let accentLight = accent.opacity(0.10)
        
        static let primaryDark = Color(hex: "2DD4BF") // #2DD4BF Teal (dark)
        static let accentDark = Color(hex: "34D399") // #34D399 Green (dark)
        
        // Semantic
        static let success = Color(hex: "22C55E") // Use accent green
        static let warning = Color(hex: "F59E0B")
        static let danger = Color(hex: "EF4444")
        static let info = Color(hex: "0EA5E9")
        
        // Strokes & Dividers (from design tokens: rgba(0,0,0,0.08))
        static let divider = Color.black.opacity(0.08)
        static let stroke = divider
        static let strokeLight = Color.black.opacity(0.04)
        
        static let dividerDark = Color.white.opacity(0.10)
        static let strokeDark = dividerDark
        
        // Interactive States
        static let pressedOverlay = Color.black.opacity(0.05)
        static let hoverOverlay = Color.black.opacity(0.02)
    }
    
    // MARK: - Typography (Inter/SF Pro + Noto Naskh Arabic)
    enum Typography {
        // Design tokens: title=24, h2=20, body=16, caption=13
        // Latin: Inter/SF Pro (system default)
        static let display = Font.system(size: 32, weight: .bold, design: .default)
        static let largeTitle = Font.system(size: 28, weight: .bold, design: .default)
        static let title1 = Font.system(size: 24, weight: .bold, design: .default) // title token
        static let title2 = Font.system(size: 20, weight: .semibold, design: .default) // h2 token
        static let title3 = Font.system(size: 18, weight: .semibold, design: .default)
        
        // Body Text (16/22 line height)
        static let headline = Font.system(size: 16, weight: .semibold, design: .default)
        static let body = Font.system(size: 16, weight: .regular, design: .default) // body token
        static let callout = Font.system(size: 15, weight: .regular, design: .default)
        static let subheadline = Font.system(size: 14, weight: .regular, design: .default)
        
        // Small text (caption token = 13)
        static let footnote = Font.system(size: 13, weight: .regular, design: .default)
        static let caption = Font.system(size: 13, weight: .regular, design: .default) // caption token
        static let caption2 = Font.system(size: 12, weight: .regular, design: .default)
        
        // Arabic: Noto Naskh (with proper kashida/ligatures)
        static let arabicLarge = Font.custom("NotoNaskhArabic-Regular", size: 26)
            .weight(.medium)
        static let arabicMedium = Font.custom("NotoNaskhArabic-Regular", size: 22)
        static let arabicBody = Font.custom("NotoNaskhArabic-Regular", size: 20)
        static let arabicCaption = Font.custom("NotoNaskhArabic-Regular", size: 16)
        
        // Fallback if custom font not available (serif design for Noto Naskh feel)
        static let arabicLargeFallback = Font.system(size: 26, weight: .medium, design: .serif)
        static let arabicMediumFallback = Font.system(size: 22, weight: .regular, design: .serif)
        static let arabicBodyFallback = Font.system(size: 20, weight: .regular, design: .serif)
        static let arabicCaptionFallback = Font.system(size: 16, weight: .regular, design: .serif)
    }
    
    // MARK: - Spacing (Design tokens: [0,4,8,12,16,20,24,32])
    enum Spacing {
        static let none: CGFloat = 0
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
        
        // Legacy aliases
        static let xxxs: CGFloat = 2
        static let xxxl: CGFloat = 40
    }
    
    // MARK: - Corner Radius (Design tokens: sm=8, md=12, lg=16, xl=24)
    enum CornerRadius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
        static let pill: CGFloat = 999
        
        // Legacy aliases
        static let xs: CGFloat = 8
    }
    
        // MARK: - Elevation (card: 0 2px 8px rgba(0,0,0,0.06), popover: 0 8px 24px rgba(0,0,0,0.12))
    struct Elevation {
        let color: Color
        let radius: CGFloat
        let x: CGFloat
        let y: CGFloat
        
        static let none = Elevation(color: .clear, radius: 0, x: 0, y: 0)
        static let card = Elevation(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 2)
        static let popover = Elevation(color: Color.black.opacity(0.12), radius: 24, x: 0, y: 8)
        
        // Aliases for backward compatibility
        static let low = card
        static let medium = Elevation(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
        static let high = popover
    }
    
    // MARK: - Animation (150-220ms easing)
    enum Animation {
        static let fast = SwiftUI.Animation.easeOut(duration: 0.15)
        static let standard = SwiftUI.Animation.easeInOut(duration: 0.18)
        static let smooth = SwiftUI.Animation.easeInOut(duration: 0.22)
        static let spring = SwiftUI.Animation.spring(response: 0.3, dampingFraction: 0.7)
    }
}

// MARK: - Color Extension (Hex Support)
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
