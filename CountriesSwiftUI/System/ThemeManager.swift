//
//  ThemeManager.swift
//  CountriesSwiftUI
//
//  Created by User on $(date)
//  Copyright © 2024 User. All rights reserved.
//

import SwiftUI
import Combine

// MARK: - Theme Manager

class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    
    @Published var currentTheme: Theme {
        didSet {
            saveTheme(currentTheme.type)
        }
    }
    
    @Published var selectedThemeType: ThemeType {
        didSet {
            updateTheme()
        }
    }
    
    private let userDefaults = UserDefaults.standard
    private let themeKey = "selected_theme_type"
    private var cancelBag = CancelBag()
    
    private init() {
        self.selectedThemeType = Self.loadThemeType()
        self.currentTheme = Self.theme(for: selectedThemeType)
        
        setupSystemThemeObserver()
    }
    
    // MARK: - Theme Management
    
    func setThemeType(_ themeType: ThemeType) {
        selectedThemeType = themeType
    }
    
    private func updateTheme() {
        currentTheme = Self.theme(for: selectedThemeType)
    }
    
    private func saveTheme(_ themeType: ThemeType) {
        userDefaults.set(themeType.rawValue, forKey: themeKey)
    }
    
    private static func loadThemeType() -> ThemeType {
        let userDefaults = UserDefaults.standard
        if let savedTheme = userDefaults.string(forKey: "selected_theme_type"),
           let themeType = ThemeType(rawValue: savedTheme) {
            return themeType
        }
        return .system // Default theme
    }
    
    private static func theme(for themeType: ThemeType) -> Theme {
        switch themeType {
        case .light:
            return .light
        case .dark:
            return .dark
        case .system:
            return systemTheme
        }
    }
    
    private static var systemTheme: Theme {
        let colorScheme = UITraitCollection.current.userInterfaceStyle
        switch colorScheme {
        case .dark:
            return .dark
        case .light:
            return .light
        default:
            return .light
        }
    }
    
    // MARK: - System Theme Observer
    
    private func setupSystemThemeObserver() {
        NotificationCenter.default
            .publisher(for: UITraitCollection.didChangeNotification)
            .sink { [weak self] _ in
                self?.handleSystemThemeChange()
            }
            .store(in: cancelBag)
    }
    
    private func handleSystemThemeChange() {
        if selectedThemeType == .system {
            updateTheme()
        }
    }
    
    // MARK: - Theme Environment
    
    func themeEnvironment() -> EnvironmentValues {
        var environment = EnvironmentValues()
        environment.theme = currentTheme
        return environment
    }
}

// MARK: - Theme Environment Key

extension ThemeManager {
    static let environmentKey = "theme_manager"
}

// MARK: - Theme Extensions

extension ThemeManager {
    var effectiveColorScheme: ColorScheme {
        switch selectedThemeType {
        case .light:
            return .light
        case .dark:
            return .dark
        case .system:
            return UITraitCollection.current.userInterfaceStyle == .dark ? .dark : .light
        }
    }
}

// MARK: - Preview Helper

#if DEBUG
extension ThemeManager {
    static let preview: ThemeManager = {
        let manager = ThemeManager()
        manager.selectedThemeType = .light
        manager.currentTheme = .light
        return manager
    }()
}
#endif
