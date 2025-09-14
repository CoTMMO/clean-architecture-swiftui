//
//  Theme.swift
//  CountriesSwiftUI
//
//  Created by User on $(date)
//  Copyright © 2024 User. All rights reserved.
//

import SwiftUI

// MARK: - Theme Types

enum ThemeType: String, CaseIterable, Identifiable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"
    
    var id: String { rawValue }
    
    var displayName: String { rawValue }
    
    var iconName: String {
        switch self {
        case .system: return "gearshape"
        case .light: return "sun.max"
        case .dark: return "moon"
        }
    }
}

// MARK: - Theme Colors

struct ThemeColors {
    let primary: Color
    let secondary: Color
    let background: Color
    let surface: Color
    let text: Color
    let textSecondary: Color
    let accent: Color
    let error: Color
    let success: Color
    let warning: Color
    let border: Color
    let shadow: Color
    
    static let light = ThemeColors(
        primary: Color.blue,
        secondary: Color.gray,
        background: Color(.systemBackground),
        surface: Color(.secondarySystemBackground),
        text: Color(.label),
        textSecondary: Color(.secondaryLabel),
        accent: Color.blue,
        error: Color.red,
        success: Color.green,
        warning: Color.orange,
        border: Color(.separator),
        shadow: Color.black.opacity(0.1)
    )
    
    static let dark = ThemeColors(
        primary: Color.blue,
        secondary: Color.gray,
        background: Color(.systemBackground),
        surface: Color(.secondarySystemBackground),
        text: Color(.label),
        textSecondary: Color(.secondaryLabel),
        accent: Color.blue,
        error: Color.red,
        success: Color.green,
        warning: Color.orange,
        border: Color(.separator),
        shadow: Color.black.opacity(0.3)
    )
}

// MARK: - Theme

struct Theme: Equatable {
    let type: ThemeType
    let colors: ThemeColors
    let fonts: ThemeFonts
    let spacing: ThemeSpacing
    let cornerRadius: ThemeCornerRadius
    
    static let light = Theme(
        type: .light,
        colors: .light,
        fonts: .default,
        spacing: .default,
        cornerRadius: .default
    )
    
    static let dark = Theme(
        type: .dark,
        colors: .dark,
        fonts: .default,
        spacing: .default,
        cornerRadius: .default
    )
}

// MARK: - Theme Fonts

struct ThemeFonts: Equatable {
    let largeTitle: Font
    let title1: Font
    let title2: Font
    let title3: Font
    let headline: Font
    let body: Font
    let callout: Font
    let subheadline: Font
    let footnote: Font
    let caption1: Font
    let caption2: Font
    
    static let default = ThemeFonts(
        largeTitle: .largeTitle,
        title1: .title,
        title2: .title2,
        title3: .title3,
        headline: .headline,
        body: .body,
        callout: .callout,
        subheadline: .subheadline,
        footnote: .footnote,
        caption1: .caption,
        caption2: .caption2
    )
}

// MARK: - Theme Spacing

struct ThemeSpacing: Equatable {
    let xs: CGFloat
    let sm: CGFloat
    let md: CGFloat
    let lg: CGFloat
    let xl: CGFloat
    let xxl: CGFloat
    
    static let default = ThemeSpacing(
        xs: 4,
        sm: 8,
        md: 16,
        lg: 24,
        xl: 32,
        xxl: 48
    )
}

// MARK: - Theme Corner Radius

struct ThemeCornerRadius: Equatable {
    let sm: CGFloat
    let md: CGFloat
    let lg: CGFloat
    let xl: CGFloat
    
    static let default = ThemeCornerRadius(
        sm: 4,
        md: 8,
        lg: 12,
        xl: 16
    )
}

// MARK: - Theme Environment

struct ThemeEnvironmentKey: EnvironmentKey {
    static let defaultValue: Theme = .light
}

extension EnvironmentValues {
    var theme: Theme {
        get { self[ThemeEnvironmentKey.self] }
        set { self[ThemeEnvironmentKey.self] = newValue }
    }
}

// MARK: - Theme Detection

extension ThemeType {
    static func current(for colorScheme: ColorScheme) -> ThemeType {
        switch colorScheme {
        case .light: return .light
        case .dark: return .dark
        @unknown default: return .light
        }
    }
    
    func effectiveTheme(for colorScheme: ColorScheme) -> ThemeType {
        switch self {
        case .system:
            return Self.current(for: colorScheme)
        case .light, .dark:
            return self
        }
    }
}
