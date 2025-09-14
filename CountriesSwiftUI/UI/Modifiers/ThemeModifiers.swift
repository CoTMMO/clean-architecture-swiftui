//
//  ThemeModifiers.swift
//  CountriesSwiftUI
//
//  Created by User on $(date)
//  Copyright © 2024 User. All rights reserved.
//

import SwiftUI

// MARK: - Theme Reader

struct ThemeReader: EnvironmentalModifier {
    let themeManager: ThemeManager
    
    func resolve(in environment: EnvironmentValues) -> some ViewModifier {
        themeManager.currentTheme = themeManager.currentTheme
        return DummyViewModifier()
    }
    
    private struct DummyViewModifier: ViewModifier {
        func body(content: Content) -> some View {
            content.onAppear()
        }
    }
}

// MARK: - Language Reader

struct LanguageReader: EnvironmentalModifier {
    let localizationManager: LocalizationManager
    
    func resolve(in environment: EnvironmentValues) -> some ViewModifier {
        // Sync language with environment if needed
        return DummyViewModifier()
    }
    
    private struct DummyViewModifier: ViewModifier {
        func body(content: Content) -> some View {
            content.onAppear()
        }
    }
}

// MARK: - Theme View Modifiers

struct ThemedView: ViewModifier {
    @Environment(\.theme) private var theme
    
    func body(content: Content) -> some View {
        content
            .foregroundColor(theme.colors.text)
            .background(theme.colors.background)
    }
}

struct ThemedCard: ViewModifier {
    @Environment(\.theme) private var theme
    
    func body(content: Content) -> some View {
        content
            .background(theme.colors.surface)
            .cornerRadius(theme.cornerRadius.md)
            .shadow(color: theme.colors.shadow, radius: 4, x: 0, y: 2)
    }
}

struct ThemedButton: ViewModifier {
    @Environment(\.theme) private var theme
    
    func body(content: Content) -> some View {
        content
            .foregroundColor(.white)
            .padding()
            .background(theme.colors.primary)
            .cornerRadius(theme.cornerRadius.sm)
    }
}

struct ThemedTextField: ViewModifier {
    @Environment(\.theme) private var theme
    
    func body(content: Content) -> some View {
        content
            .padding()
            .background(theme.colors.surface)
            .cornerRadius(theme.cornerRadius.sm)
            .overlay(
                RoundedRectangle(cornerRadius: theme.cornerRadius.sm)
                    .stroke(theme.colors.border, lineWidth: 1)
            )
    }
}

// MARK: - View Extensions

extension View {
    func themed() -> some View {
        modifier(ThemedView())
    }
    
    func themedCard() -> some View {
        modifier(ThemedCard())
    }
    
    func themedButton() -> some View {
        modifier(ThemedButton())
    }
    
    func themedTextField() -> some View {
        modifier(ThemedTextField())
    }
    
    func themeReader(_ themeManager: ThemeManager) -> some View {
        modifier(ThemeReader(themeManager: themeManager))
    }
    
    func languageReader(_ localizationManager: LocalizationManager) -> some View {
        modifier(LanguageReader(localizationManager: localizationManager))
    }
}

// MARK: - Theme Preview Helper

#if DEBUG
struct ThemePreview<Content: View>: View {
    let content: Content
    let theme: Theme
    
    init(_ theme: Theme, @ViewBuilder content: () -> Content) {
        self.theme = theme
        self.content = content()
    }
    
    var body: some View {
        content
            .environment(\.theme, theme)
    }
}

extension View {
    func previewWithTheme(_ theme: Theme) -> some View {
        ThemePreview(theme) {
            self
        }
    }
}
#endif
